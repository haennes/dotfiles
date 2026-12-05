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
  options.my.office.programming.embedded.adb.enable =
    mkEnableOption "Android Debug Bridge / android-tools"
    // {
      default = config.my.office.programming.embedded.enable;
    };
  config = mkIf config.my.office.programming.embedded.adb.enable {
    home.packages = with pkgs; [ android-tools ];
  };
}
