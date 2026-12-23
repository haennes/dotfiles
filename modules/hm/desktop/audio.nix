{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  playerctl = "${pkgs.playerctl}/bin/playerctl";
  systemd-inhibit = "${pkgs.systemd}/bin/systemd-inhibit";
  sleep = "${pkgs.coreutils}/bin/sleep";
  # hold a sleep-only lock while any MPRIS player reports Playing
  # idle is not inhibited, so screen lock and blanking still run
  media-inhibit = pkgs.writeShellScript "media-inhibit" ''
    inhibitor=

    release() {
      if [ -n "$inhibitor" ]; then
        kill "$inhibitor" 2>/dev/null
        wait "$inhibitor" 2>/dev/null
        inhibitor=
      fi
    }
    trap release EXIT
    trap 'exit 0' INT TERM

    playing() {
      ${playerctl} -a status 2>/dev/null | grep -qx Playing
    }

    while :; do
      if playing; then
        if [ -z "$inhibitor" ] || ! kill -0 "$inhibitor" 2>/dev/null; then
          ${systemd-inhibit} --what=sleep --who=media-inhibit --why="media playing" --mode=block \
            ${sleep} infinity &
          inhibitor=$!
        fi
      else
        release
      fi
      ${sleep} 5 &
      wait $!
    done
  '';
in
{
  options.my.desktop.audio.enable = mkEnableOption "desktop audio" // {
    default = config.my.desktop.enable;
  };
  config = mkIf config.my.desktop.audio.enable {
    home.packages = with pkgs; [
      playerctl
      pavucontrol
    ];

    systemd.user.services.media-inhibit = {
      Unit = {
        Description = "inhibit sleep while media is playing";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        ExecStart = "${media-inhibit}";
        Restart = "on-failure";
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };
}
