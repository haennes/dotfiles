{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
in
{
  options.my.office.music.editing.enable = mkEnableOption "music editing software" // {
    default = config.my.office.music.enable;
  };
  config = mkIf config.my.office.music.editing.enable {
    home.packages = with pkgs; [
      audacity
    ];
  };
}
