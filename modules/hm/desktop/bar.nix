{
  pkgs,
  globals,
  theme,
  inputs,
  lib,
  config,
  osConfig,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.my.desktop.bar;
in
{
  options.my.desktop.bar = {
    enable = mkEnableOption "desktop bar" // {
      default = config.my.desktop.hyprland.enable;
    };
    rot.enable = mkEnableOption "rot.nix waybar update widget" // {
      default = cfg.enable && osConfig.my.monitoring.rot.enableClient;
    };
  };

  # waybar.nix: waybar as a nix-wrapper-modules wrapper (package + user service).
  imports = [ inputs.waybar-nix.homeModules.waybar ];

  config = mkIf cfg.enable {
    wrappers.waybar = {
      enable = true;

      theme = {
        inherit (theme) font background foreground;
        colorFirst = theme.color_first;
        colorSecond = theme.color_second;
      };
      terminal = globals.term;

      widgets.left = [
        "custom/logo"
        "custom/workspace-name"
        "hyprland/workspaces"
        "custom/taskwarrior"
      ];
      widgets.center = [ "clock" ];
      widgets.right =
        lib.optional config.my.desktop.sway.enable "sway/mode"
        ++ lib.optional cfg.rot.enable "custom/rot"
        ++ [
          "network"
          "custom/wgs"
          "bluetooth"
          "custom/notification"
          "pulseaudio"
          "pulseaudio#microphone"
          "cpu"
          "memory"
          "disk"
          "battery"
          "tray"
        ];

      widgets.presets = {
        "custom/logo".settings.on-click = lib.getExe pkgs.foot;
        "custom/workspace-name" = {
          sway = config.wayland.windowManager.sway.package;
          hyprland = config.wayland.windowManager.hyprland.package;
        };
        network.command = "${globals.execute_term} ${lib.getExe' pkgs.networkmanager "nmtui"}";
        # key is left null on purpose: check-updates then falls back to its own
        # default (/var/lib/rotcheck-client/key), which services.rotcheckClient
        # installs owned by the desktop user, so waybar can read it.
        "custom/rot" = {
          flake = "~/.dotfiles";
          user = "rotcheck";
          interval = 3600;
        };
      };
    };
  };
}
