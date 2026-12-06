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

  config =
    let
      cfg = config.services.devshell-preload;
      # host system: must match where the watcher runs (the NixOS machine), not the remote builder.
      sys =
        if pkgs.stdenv.hostPlatform ? system then pkgs.stdenv.hostPlatform.system else "x86_64-linux";

      mkNuList = items:
        "[ ${lib.concatMapStringsSep ", " (p: "'${toString p}'") items} ]";
      ignoreLiteral = mkNuList cfg.ignore;

      nuScript =
        pkgs.writeText "devshell-preload.nu" ''
          export def is-ignored [dir: string] {
            let d = ($dir | path expand)
            $env.ignore_list
              | any {|ig|
                  if (($d | str starts-with $"($ig)/") or ($d == $ig)) { true } else { false }
                }
          }

          export def build-profile [$proj_dir: string, system: string] {
            let d = ($proj_dir | path expand)
            if (is-ignored $d) { return }
            if not ($"($d)/flake.nix" | path exists) { return }
            mkdir $"($env.HOME)/.cache/devshell-projects"
            let name = ($d | str replace --all '/' '_')
            ^nix build $"($d)#devShells.($system).default" \
              --extra-experimental-features 'nix-command flakes' \
              --profile $"($env.HOME)/.cache/devshell-projects/($name)"
          }

          export def run-scan [] {
            $env.ignore_list = ${ignoreLiteral}
            let system = "${sys}"
            for root in ${mkNuList cfg.roots} {
              if not ($root | path exists) { continue }
              glob $"($root)/**/flake.nix" -D
                | each {|f| build-profile ($f | path dirname) $system }
            }
          }

          # reads the full path of the changed file from the watcher's exported
          # `dir_file` env var; resolves to the project directory.
          export def build-project [] {
            $env.ignore_list = ${ignoreLiteral}
            let system = "${sys}"
            let target = $env.dir_file
            if ($target == null) { return }
            if (("$target" | path type) == "file") {
              build-profile ($target | path dirname) $system
            } else {
              build-profile $target $system
            }
          }
        '';

      nuCmd = cmd: "${pkgs.nushell}/bin/nu -c 'use ${nuScript} *; ${cmd}'";
    in
  mkIf config.my.fs-watchers.w.devshell 
    {
      services.fs-watcher = {
        enable = true;
        user = config.services.syncthing.user or "hannses";
        directories =
          let
            watchersFor = root: [
              {
                recursive = true;
                match.include = "^flake\\.\\(nix|lock\\)$";
                command = nuCmd "build-project";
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
          nushell
          findutils
          coreutils
        ];
        serviceConfig = {
          Type = "oneshot";
          User = config.services.syncthing.user or "hannses";
          ExecStart = nuCmd "run-scan";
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
}
