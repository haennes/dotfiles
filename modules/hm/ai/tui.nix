{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  allowedBashCommands = lib.attrNames (
    lib.filterAttrs (_: v: v == "allow") config.programs.opencode.settings.permission.bash
  );
  context = builtins.concatStringsSep "\n" (
    lib.flatten [
      "never access nix store paths directly or search through the nix store. either use piping or use nix build"
      "never run nix eval locally in ~/.dotfiles. always evaluate remotely: `nu eval_remote.nu <attr>` (e.g. nixosConfigurations.yoga.config.system.build.toplevel.drvPath). build remotely too: `nu build_remote.nu <attr>`"
      "use the public flake interface (flake attrs, e.g. nixosConfigurations.yoga._module.specialArgs.inputs.<input>...), never parse flake.lock internals"
      "when running a command always save the *entire* stderr + stdout logs and all other outputs to the local dir ./.logs, reference them for future use, do not read them with bash tools (see below)"
      "make sure ./.logs is git excluded -> not .gitignore but in the exclude file: .git/info/exclude"
      "whishes: if you have any whishes like: i whish i had a tool to do xyz use taskwarrior command to create a task for that: `task add project:infra +aigen \"<wish>\"`"
      "lessons learned: if you have a lesson learned (i.e. by me making adjustments) check if ~/.dotfiles/modules/hm/ai/tui.nix already has that and otherwise do the edit"
      "decisions: whenever i need to decide something, ask via the interactive question/decision menu tool (multiple-choice options with a recommended default), not as a question in plain text"
      "commits: always use conventional commit messages `<type>(<scope>): <summary>` (types: feat, fix, chore, docs, refactor, test, perf, ci, build, style); the scope is roughly the path of what changed, e.g. `fix(vms/vertumnus/nixda): ...` or `feat(hm/ai): ...`"
      ""
      "- never use the bash tool unless strictly necessary."
      "- never use ls or find use glob tool instead"
      "- never use rg or grep or sed or find, use your file tools or the glob instead, when piping commands read from .logs (see above)"
      "- never use git directly unless strictly necessary"
      "- in bash commands never use shell variables or `cd`; write out full absolute paths so the command can be approved once"
      "- run heavy builds / nixos vm tests on the remote builder (like ~/.dotfiles/rebuild_remote.nu: `nix flake archive --to ssh-ng://m_deus`, then `ssh m_deus_noports` + nix build), not locally"
      "- long remote builds must survive a dropped ssh session: start them detached (`ssh m_deus_noports 'setsid nohup sh -c \"nix build ... -L --no-link > /tmp/<name>.log 2>&1; echo \\$? > /tmp/<name>.exit\" < /dev/null > /dev/null 2>&1 &'`), poll for the remote exit file, then copy the log to ./.logs. if a build exits 0 with an empty log the result was already in the store (e.g. finished after the ssh drop): get its log with `nix log <installable>` on the remote"
      "- `nix` is a shell function in the agent shell that drops arguments after `nix develop -c <cmd>`; use `command nix develop -c ...` instead"
      "- Commands that always pass (no confirmation needed):"
      (map (n: "  - ${n}") allowedBashCommands)
    ]
  );
in
{
  imports = [
    # keep-sorted start sticky_comments=no block=yes
    inputs.git-opencode-plugin.homeManagerModules.opencode-git-tools
    # keep-sorted end
  ];
  options.my.ai.tui.enable = mkEnableOption "ai agent tui" // {
    default = config.my.ai.enable;
  };
  config = mkIf config.my.ai.tui.enable {
    programs.claude-code = {
      enable = true;
      enableMcpIntegration = true;
      settings = {
        theme = "dark";
        enabledPlugins = {
          "rust-analyzer-lsp@claude-plugins-official" = true;
        };
        # mirrors programs.opencode.settings.permission; unlisted tools ask by default
        permissions = {
          defaultMode = "default";
          disableAutoMode = "disable";
          allow = [
            "Edit"
            "Write"
            "Read"
            "Grep"
            "Glob"
            "LSP"
            "Skill"
          ]
          ++ map (n: "Bash(${n})") allowedBashCommands;
          deny = [
            "WebFetch"
            "WebSearch"
            "Read(//nix/store/**)"
          ];
        };
      };
      inherit context;
    };
    programs.opencode-git-tools.enable = true; # broken
    programs.opencode = {
      enable = true;
      package = inputs.nixpkgs-master.legacyPackages.x86_64-linux.opencode;
      enableMcpIntegration = true;
      settings = {
        permission = {
          "*" = "ask";
          "bash" = {
            "*" = "ask";
            "git add *" = "allow";
            "nix build *" = "allow";
            "nix flake check *" = "allow";
            "nix flake metadata *" = "allow";
            "nix log *" = "allow";
            "grep *" = "allow";
            "mkdir -p .logs" = "allow";
            "mkdir -p ./.logs" = "allow";
            "mkdir .logs" = "allow";
            "mkdir ./.logs" = "allow";
            "spec-kittty *" = "allow";
          };
          "edit" = "allow";
          "write" = "allow";
          "read" = "allow";
          "grep" = "allow";
          "glob" = "allow";
          "lsp" = "allow";
          "apply_patch" = "allow";
          "skill" = "allow";
          "todowrite" = "allow";
          "question" = "allow";
          "webfetch" = "deny";
          "websearch" = "deny";
        };
      };
      inherit context;
    };
  };
}
