{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  wallpapers = config.home.homeDirectory + "/.wallpapers";
  awww = lib.getExe config.services.awww.package;
  # a random image from the wallpaper directory every 5 minutes (the interactive
  # picker is the `wallpaper` menu)
  rotate = pkgs.writeShellScript "awww-rotate" ''
    while true; do
      file="$(${lib.getExe pkgs.fd} . ${lib.escapeShellArg wallpapers} --type f | ${pkgs.coreutils}/bin/shuf -n 1)"
      [ -n "$file" ] && ${awww} img --transition-type fade "$file"
      ${pkgs.coreutils}/bin/sleep 300
    done
  '';
in
{
  options.my.desktop.wallpaper.enable = mkEnableOption "awww wallpaper daemon" // {
    default = config.my.desktop.enable;
  };
  config = mkIf config.my.desktop.wallpaper.enable {
    services.awww.enable = true;

    # random rotation, replaces hyprpaper's per-timeout wallpaper list
    systemd.user.services.awww-rotate = {
      Unit = {
        Description = "random wallpaper rotation";
        PartOf = [ config.wayland.systemd.target ];
        After = [ "awww.service" ];
        Requires = [ "awww.service" ];
      };
      Service = {
        ExecStart = "${rotate}";
        Restart = "on-failure";
      };
      Install.WantedBy = [ config.wayland.systemd.target ];
    };
  };
}