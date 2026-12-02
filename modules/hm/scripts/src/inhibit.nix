{
  globals,
  lib,
  pkgs,
  ...
}:
let
  notify = "${pkgs.libnotify}/bin/notify-send";
in
''
  DMENU="${globals.dmenu}"
  UNIT="manual-inhibit"

  menu="${
    lib.concatStringsSep "\\n" [
      "idle"
      "sleep"
      "handle-lid-switch"
      "handle-suspend-key"
      "handle-power-key"
      "shutdown"
    ]
  }"

  if systemctl --user is-active --quiet "$UNIT"; then
      current=$(systemctl --user show -P Description "$UNIT" | sed 's/^inhibit //')
      menu="release ($current)\n$menu"
  fi

  # shift+enter marks multiple entries, enter confirms
  choice=$(echo -e "$menu" | $DMENU -multi-select -p inhibit) || exit

  if echo "$choice" | grep -q '^release'; then
      systemctl --user stop "$UNIT"
      ${notify} "inhibit" "released"
      exit
  fi

  what=$(echo "$choice" | paste -sd:)

  # replace any running inhibitor with the new selection
  # a failed unit stays loaded and blocks reusing the name
  systemctl --user stop "$UNIT" 2>/dev/null
  systemctl --user reset-failed "$UNIT" 2>/dev/null
  systemd-run --user --collect --unit="$UNIT" --description="inhibit $what" \
      ${pkgs.systemd}/bin/systemd-inhibit --what="$what" --who="selector" --why="manual inhibit" --mode=block \
      ${pkgs.coreutils}/bin/sleep infinity \
      && ${notify} "inhibit" "$what"
''
