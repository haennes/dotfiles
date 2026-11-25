{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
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
    programs.claude-code.enable = true;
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
      context = builtins.concatStringsSep "\n" (
        lib.flatten [
          "never access nix store paths directly or search through the nix store. either use piping or use nix build"
          "when running a command always save the *entire* stderr + stdout logs and all other outputs to the local dir ./.logs, reference them for future use, do not read them with bash tools (see below)"
          "make sure ./.logs is git excluded -> not .gitignore but in the exclude file: .git/info/exclude"
          "whishes: if you have any whishes like: i whish i had a tool to do xyz use taskwarrior command to create a task for that"
          "lessons learned: if you have a lesson learned (i.e. by me making adjustments) check if ~/.dotfiles/modules/hm/ai/tui.nix already has that and otherwise do the edit"
          ""
          "- never use the bash tool unless strictly necessary."
          "- never use ls or find use glob tool instead"
          "- never use rg or grep or sed or find, use your file tools or the glob instead, when piping commands read from .logs (see above)"
          "- never use git directly unless strictly necessary"
          "- Commands that always pass (no confirmation needed):"
          (lib.mapAttrsToList (n: _: "  - ${n}")
            (lib.filterAttrs(_: v: v == "allow")
            config.programs.opencode.settings.permission.bash))
        ]
      );
    };
  };
}
