{ lib, config, ... }:
let
  inherit (lib) mkEnableOption;
in
{
  options.my.office.cli.shell.enable = mkEnableOption "shell utils and more" // {
    default = config.my.office.cli.enable;
  };
  imports = [
    ./aliases.nix
    ./ssh.nix
    ./prompt.nix
    ./history.nix
    ./completion.nix
    ./smartcd.nix
    ./fzftui.nix
  ];

  config = lib.mkIf config.my.office.cli.shell.enable {
    home.shell = {
      enableBashIntegration = config.programs.bash.enable;
      enableFishIntegration = config.programs.fish.enable;
      enableShellIntegration = config.programs.nushell.enable;
      enableZshIntegration = config.programs.zsh.enable;
    };
  };
}
