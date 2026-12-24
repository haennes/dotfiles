{
  hm-config,
  lib,
  pkgs,
  ...
}:
#TODO use ${}
let
  home = hm-config.home.homeDirectory;
  inherit (lib) getExe getExe';
  inherit (pkgs) wezterm rofi;
  pactl = getExe' pkgs.pulseaudio "pactl";
  brightnessctl = getExe pkgs.brightnessctl;
in
rec {
  execute_term = "${term} start";
  term = "${getExe wezterm}";
  dmenu = "${getExe rofi} -dmenu -i";
  app_runner = "${getExe rofi} -show drun";
  browser = "firefox";
  image = "pqiv";
  video = "mpv";
  pdf = "zathura";
  docs = "libreoffice-fresh";
  archive = "p7zip";
  filemanager = "yazi";
  dotfiles_path = "${home}/.dotfiles";
  # media-key commands, shared by every compositor / keybinding mode
  volume = {
    up = "${pactl} set-sink-volume @DEFAULT_SINK@ +5%";
    down = "${pactl} set-sink-volume @DEFAULT_SINK@ -5%";
    toggle = "${pactl} set-sink-mute @DEFAULT_SINK@ toggle";
    micToggle = "${pactl} set-source-mute @DEFAULT_SOURCE@ toggle";
  };
  brightness = {
    up = "${brightnessctl} set +5% -n 5";
    down = "${brightnessctl} set 5%- -n 5";
  };
}
