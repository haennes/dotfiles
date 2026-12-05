{
  pkgs,
  lib,
  config,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
in
{
  options.my.office.media.obs.enable = mkEnableOption "OBS Studio screen recorder / streamer" // {
    default = config.my.office.media.enable;
  };
  config = mkIf config.my.office.media.obs.enable {
    home.packages = with pkgs; [ obs-studio ];
  };
}
