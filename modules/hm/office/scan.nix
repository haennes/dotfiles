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
  options.my.office.scan.enable = mkEnableOption "scan" // {
    default = config.my.office.enable;
  };
  config = mkIf config.my.office.diff.enable {
    home.packages = with pkgs; [ gscan2pdf ];
  };
}
