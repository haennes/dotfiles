# Menus from the dmenu.nix library (inputs.dmenu-nix), replacing the former dmenu
# scripts. Every entry is the path of an executable, like the other `scripts.*`,
# so `${scripts.<name>}` call sites stay the same.
{
  inputs,
  pkgs,
  lib,
  config,
  hm-config,
  joint-non_standalone,
  scripts,
  ...
}:
let
  inherit (lib) getExe getExe';
  dm = inputs.dmenu-nix;

  # interchangeable tool kinds, chosen once for every menu
  kinds = dm.lib.kinds {
    terminal = "wezterm";
    filePicker = {
      impl = "yazi";
      mode = "fullscreen";
    };
    clipboard = "wl-clipboard";
    notifier = {
      impl = "notify-send";
      daemon = "dunst";
    };
    compositor = if hm-config.wayland.windowManager.sway.enable then "sway" else "hyprland";
  };
  base = {
    inherit pkgs;
    backendType = "rofi";
    # look like globals.dmenu: use the home-manager rofi config, not a generated one
    backend.flags."-config" = lib.mkForce "${hm-config.xdg.configHome}/rofi/config.rasi";
  };
  wrap =
    module: extra:
    dm.wrappers.dmenu.wrap [
      base
      kinds
      module
      extra
    ];
  menu =
    name: extra:
    dm.wrappers.menu.${name}.wrap [
      base
      kinds
      extra
    ];
  exe = pkg: getExe pkg;

  menus = {
    clipboard = menu "clipboard" { };
    mount = menu "mount" { };
    kill = menu "kill" { };
    wifi = menu "wifi" {
      settings.hotspot = {
        pskFile = config.age.secrets."wifihotspot.age".path;
        interface = "wlp0s20f3";
      };
    };
    bluetooth = menu "bluetooth" { };
    volume = menu "volume" { };
    monitorsetup = menu "monitorsetup" { };
    inhibit = menu "inhibit" { };
    brightness = menu "brightness" { };
    donotdisturb = menu "donotdisturb" { };
    nightlight = menu "nightlight" { };
    waybar = menu "waybar" { };
    keyboard_layout = menu "keyboard-layout" { };
    screenshot = menu "screenshot" { };
    screenshot-fast = menu "screenshot-fast" { };
    wallpaper = menu "wallpaper" {
      settings.setter = "^${getExe hm-config.services.awww.package} img --transition-type fade $file";
    };
    calc = menu "calc" { };
    wgdmenu = menu "wgdmenu" { };
    ports = wrap (import ./menus/ports.nix {
      inherit pkgs lib;
      sysConfig = config;
    }) { };
  };

  app = label: run: { inherit label run; };
  exec = pkg: "^${exe pkg}";
  confirmed = label: run: {
    inherit label run;
    confirm = true;
  };
  firefoxProfiles = lib.attrNames hm-config.programs.firefox.profiles;

  selector = menu "selector" {
    runtimePkgs = [ pkgs.systemd ];
    settings.apps = [
      (app "apps" "^${getExe pkgs.rofi} -show drun")
      (app "emacs" "^${getExe' pkgs.emacs "emacsclient"} -c -a emacs")
    ]
    ++ map (p: app "firefox ${p}" "^${getExe pkgs.firefox} -P ${p}") firefoxProfiles
    ++ [
      (app "tor browser" (exec pkgs.tor-browser))
      (app "alacritty" (exec pkgs.alacritty))
      (app "kitty" (exec pkgs.kitty))
      (app "wallpaper" (exec menus.wallpaper))
      (app "signal" "^${getExe pkgs.signal-desktop} --enable-features=UseOzonePlatform --ozone-platform=wayland")
      (app "dbui" "^${scripts.dbui_dmenu}")
      (app "keepassxc" (exec pkgs.keepassxc))
      (app "office" "^${getExe' pkgs.libreoffice "libreoffice"}")
      (app "xournalpp" "^${joint-non_standalone.last_xournalpp}")
      (app "zathura" "^${joint-non_standalone.last_zathura}/bin/last_zathura")
      (app "camera" (exec pkgs.webcamoid))
      (app "file manager" "^${scripts.file_manager}")
      (app "wifi" (exec menus.wifi))
      (app "wifi gui" "^${getExe pkgs.alacritty} -e ${getExe' pkgs.networkmanager "nmtui"}")
      (app "bluetooth" (exec menus.bluetooth))
      (app "bluetooth gui" "^${getExe pkgs.alacritty} -e ${getExe pkgs.bluetuith}")
      {
        label = "clipboard";
        compose = dm.wrapperModules.menu.clipboard;
      }
      (app "disturb" (exec menus.donotdisturb))
      (app "silent" "^${getExe' pkgs.dunst "dunstctl"} set-paused true")
      (app "calc" (exec menus.calc))
      (app "screenshot" (exec menus.screenshot))
      (app "sccpa" (exec menus.screenshot-fast))
      (app "ports" (exec menus.ports))
      (app "brightness" (exec menus.brightness))
      (app "volume" (exec menus.volume))
      (app "volume gui" (exec pkgs.pavucontrol))
      {
        label = "mount";
        compose = dm.wrapperModules.menu.mount;
      }
      (app "monitor disable all ext" "^${getExe hm-config.my.desktop.monitors.disable_ext_monitors}")
      (app "monitor setup" (exec menus.monitorsetup))
      (app "monitor setup gui" (exec pkgs.wdisplays))
      (app "nightlight" (exec menus.nightlight))
      (app "lock" (exec pkgs.hyprlock))
      (app "sleep" "^systemctl suspend; ^${getExe pkgs.hyprlock}")
      (confirmed "shutdown" "^systemctl poweroff")
      (confirmed "reboot" "^systemctl reboot")
      (app "color-picker" "^${getExe pkgs.wl-color-picker} clipboard")
      (app "inhibit" (exec menus.inhibit))
      {
        label = "kill";
        compose = dm.wrapperModules.menu.kill;
      }
      (app "keyboard layout" (exec menus.keyboard_layout))
      (app "rescue sh alacritty" "^${getExe pkgs.alacritty} -e /bin/sh")
      (app "rescue sh kitty" "^${getExe pkgs.kitty} /bin/sh")
      (app "ftb" "^${scripts.ftb}")
      (app "waybar" (exec menus.waybar))
      (app "wg" (exec menus.wgdmenu))
    ];
  };
in
lib.mapAttrs (_: exe) (menus // { inherit selector; })
