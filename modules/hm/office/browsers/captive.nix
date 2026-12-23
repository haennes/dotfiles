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
  options.my.office.browsers.captiveBrowser.enable = mkEnableOption "captive-browser" // {
    default = config.my.office.browsers.enable || config.my.desktop.enable;
  };
  config = mkIf config.my.office.browsers.captiveBrowser.enable {
    home.packages = [ pkgs.captive-browser ];
  };
}
