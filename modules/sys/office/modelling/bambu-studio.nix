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
  options.my.office.modelling.bambu-studio.enable = mkEnableOption "bambu-studio" // {
    default = config.my.office.modelling.enable;
  };
  config = mkIf config.my.office.modelling.bambu-studio.enable {
    environment.systemPackages = with pkgs; [
      bambu-studio
    ];
  };
}
