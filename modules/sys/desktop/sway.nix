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
  options.my.desktop.sway.enable = mkEnableOption "swayfx" // {
    default = config.is_client;
  };
  config = mkIf config.my.desktop.sway.enable {
    programs.sway = {
      enable = true;
      package = pkgs.swayfx;
    };
    security.polkit.enable = true;
    # ly runs sessions through the nixos xsession-wrapper, which starts
    # nixos-fake-graphical-session.target for non-systemd-aware desktops before
    # the compositor is up (-> graphical-session units start without WAYLAND_DISPLAY).
    # home-manager's sway.systemd starts sway-session.target itself, so mark sway as aware.
    environment.extraInit = ''
      case ":$XDG_CURRENT_DESKTOP:" in
        *:X-NIXOS-SYSTEMD-AWARE:*) ;;
        *:sway:*) export XDG_CURRENT_DESKTOP="$XDG_CURRENT_DESKTOP:X-NIXOS-SYSTEMD-AWARE" ;;
      esac
    '';
  };
}
