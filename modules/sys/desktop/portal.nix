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
  options.my.desktop.portal.enable = mkEnableOption "desktop portal" // {
    default = config.my.desktop.enable;
  };
  config = mkIf config.my.desktop.portal.enable {
    xdg.portal = {
      enable = true;
      config = {common = {default = "wlr";};};
      extraPortals = with pkgs; [
        xdg-desktop-portal-wlr
        xdg-desktop-portal-gtk
      ];
      # wlr.enable = true;
      # wlr.settings.screencast = {
      #   output_name = "DP-2";
      #   chooser_type = "simple";
      #   chooser_cmd = "${pkgs.slurp}/bin/slurp -f %o -or";
      # };
    };
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };
  };
}
