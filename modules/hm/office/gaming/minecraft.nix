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
  options.my.office.gaming.minecraft.enable = mkEnableOption "minecraft" // {
    default = config.my.office.gaming.enable;
  };
  config = mkIf config.my.office.gaming.minecraft.enable {
    programs.prismlauncher = {
      enable = true;
    };
    home.packages = with pkgs; [
        atlauncher # minecraft launcher with mod support
        portablemc # minecraft launcher cmd
    ];
  };
}
