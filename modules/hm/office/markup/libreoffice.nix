{
  pkgs,
  config,
  lib,
  inputs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
in
{
  options.my.office.markup.libreoffice.enable = mkEnableOption "libreoffice" // {
    default = config.my.office.markup.enable;
  };
  config = mkIf config.my.office.markup.libreoffice.enable {
    programs.libreoffice = {
      enable = true;
    };
  };
}
