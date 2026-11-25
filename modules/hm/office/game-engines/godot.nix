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
  options.my.office.gameEngines.godot.enable = mkEnableOption "godot" // {
    default = config.my.office.gameEngines.enable;
  };
  config = mkIf config.my.office.gameEngines.godot.enable {
    home.packages = with pkgs; [
      godot
    ];
  };
}
