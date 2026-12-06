{
  config,
  pkgs,
  lib,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf mkOption types;
in
{
  options = {
    my.fs-watchers.w.devshell = (mkEnableOption "devshell preload") // {
      default = config.my.fs-watchers.enable;
    };
    services.devshell-preload = {
      roots = mkOption {
        type = types.listOf types.str;
        description = ''
          Absolute paths to scan recursively for `flake.nix` files. Every
          non-ignored devShell is pre-built into a gc-rooted profile so reloads are cheap.
        '';
        example = [ "/home/hannses/programming" "/home/hannses/work" ];
      };
      ignore = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = ''
          Absolute paths of project directories (the dir containing `flake.nix`)
          whose devShells should be skipped. Matched as a prefix of the discovered
          flake directory.
        '';
        example = [ "/home/hannses/programming/legacy-project" ];
      };
    };
  };

  config = mkIf config.my.fs-watchers.w.devshell {
    let
      cfg = config.services.devshell-preload;
      # host system: must match where the watcher runs (the NixOS machine), not the remote builder.
      sys =
        if pkgs.stdenv.hostPlatform ? system then pkgs.stdenv.hostPlatform.system else "x86_64-linux";

      mkNuList = items:
        "[ ${lib.concatMapStringsSep ", " (p: "'${toString p}'") items} ]";

      nuScript =
        let
          rootsLiteral = mkNuList cfg.roots;
          ignoreLiteral = mkNuList cfg.ignore;
        in
        pkgs.writeText "devshell-preload.nu" ''
          # --- shared helpers -------------------------------------------------

          def is-ignored [dir: string] {
            let d = ($dir | path expand)
            $env.ignore_list
              | any {|ig| if (str starts-with --string "$d/" --substring "$ig") { true } else { $d == $ig } }
          }

          def build-profile [$proj_dir: string, system: string] {
            let d = ($proj_dir | path expand)
            if (is-ignored $d) { return }
            if not ("$d/flake.nix" | path exists) { return }
            mkdir -p $"($env.HOME)/.cache/devshell-projects"
            let name = ($d | str replace --all '/' '_')
            ^nix build $"($d)#devShells.($system).default" \
              --extra-experimental-features 'nix-command flakes' \
              --profile $"($env.HOME)/.cache/devshell-projects/($name)"
          }

          # --- entrypoints ----------------------------------------------------

          def run-scan [] {
            $env.ignore_list = $ignoreLiteral
            let system = "$sys"
            for root in ${lib.concatStringsSep "," cfg.roots} {
              if not (path exists $root) { continue }
              glob $"($root)/**/flake.nix" --depth 0
                | where ($it | path type) == "file"
                | each {|f| build-profile ($f | path dirname) $system }
            }
          }

          def build-project [target: string] {
            $env.ignore_list = $ignoreLiteral
            let system = "$sys"
            # target may be a file (flake.nix / flake.lock) or the project directory itself
            let proj_dir =
              if ("$target" | path type) == "file" { $target | path dirname }
              else { $target }
            build-profile $proj_dir $system
          }
        '';
    in
    {
      services.fs-watcher = {
        enable = true;
        user = config.services.syncthing.user or "hannses";
        directories =
          let
            watchersFor = root: [
              {
                recursive = true;
                match.include = "^flake\\.(nix|lock)$";
                command = "${pkgs.nu}/bin/nu -c 'use ${nuScript}; build-project $3'";
              }
            ];
          in
          lib.listToAttrs (map (root: {
            name = root;
            value = watchersFor root;
          }) cfg.roots);
      };

      systemd.services.devshell-preload-populate = mkIf (cfg.ignore != [ ] || cfg.roots != [ ]) {
        description = "Pre-build project devShells into gc-rooted profiles";
        wantedBy = [ "multi-user.target" ];
        after = [ "local-fs.target" "network-online.target" ];
        wants = [ "network-online.target" ];
        path = with pkgs; [
          nix
          nu
          findutils
          coreutils
        ];
        serviceConfig = {
          Type = "oneshot";
          User = config.services.syncthing.user or "hannses";
          ExecStart = "${pkgs.nu}/bin/nu -c 'use ${nuScript}; run-scan'";
        };
      };

      systemd.timers.devshell-preload-populate = mkIf (cfg.roots != [ ]) {
        description = "Periodically re-scan devShell roots and refresh gc-rooted profiles";
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnBootSec = "10min";
          OnUnitActiveSec = "1h";
        };
      };
    };
  };
}
