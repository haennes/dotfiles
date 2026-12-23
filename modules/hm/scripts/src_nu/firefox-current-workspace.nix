{ pkgs, ... }:
let
  swaymsg = "${pkgs.swayfx}/bin/swaymsg";
  firefox = "${pkgs.firefox}/bin/firefox";
in
''
  # sway-only: open a new firefox window on the focused workspace, loading the
  # given URLs/files (xdg-open passes them as arguments). Without arguments it
  # just opens a blank window.
  def main [...targets: string] {
    # shell-quote each target for `swaymsg exec` (sh -c): wrap in '...' and
    # turn every ' into '\'' . Built from \u{27} so no literal '' appears here.
    let q = "\u{27}"
    let quoted = (
      $targets
      | each {|t| $"($q)($t | str replace -a $q $"($q)\\($q)($q)")($q)" }
      | str join " "
    )
    let args = (if ($quoted | is-empty) { "" } else { " " + $quoted })
    ^${swaymsg} exec $"${firefox} --new-window($args)"
  }
''
