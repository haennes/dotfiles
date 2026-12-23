{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
in
{
  options.my.office.programming.vcs.forgejo.enable = mkEnableOption "forgejo cli" // {
    default = config.my.office.programming.vcs.enable;
  };
  config = mkIf config.my.office.programming.vcs.forgejo.enable {
    home.packages = with pkgs; [ forgejo-cli ];
  };
}
