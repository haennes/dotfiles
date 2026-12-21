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
  options.my.office.modelling.orca-slicer.enable = mkEnableOption "orca-slicer" // {
    default = config.my.office.modelling.enable;
  };
  config = mkIf config.my.office.modelling.orca-slicer.enable {
    environment.systemPackages = with pkgs; [
      orca-slicer
    ];
  };
}
