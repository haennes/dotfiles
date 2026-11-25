{ lib, config, ... }:
let
  inherit (lib) mkEnableOption;
in
{
  options.my.office.gameEngines.enable = mkEnableOption "game engines" // {
    default = config.my.office.enable;
  };
  imports = [
    ./godot.nix
  ];
}
