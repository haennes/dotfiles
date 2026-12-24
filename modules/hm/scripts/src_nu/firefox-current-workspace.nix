{ pkgs, ... }:
let
  swaymsg = "${pkgs.swayfx}/bin/swaymsg";
  firefox = "${pkgs.firefox}/bin/firefox";
in
''
  # sway-only.
  # - with URLs/files (xdg-open): always open a new firefox window with them on
  #   the focused workspace.
  # - without arguments (mod+b): focus an existing firefox window on the focused
  #   workspace, or open a new blank one there. Never jumps to another workspace.

  def is-firefox [node: record] {
    (($node.app_id? | default "") == "firefox") or (($node.window_properties?.class? | default "") == "firefox")
  }

  # flatten the tree into { id, ws } for every firefox window
  def find-firefox [node: record, ws: string] {
    let here = (if ($node.type? | default "") == "workspace" { $node.name } else { $ws })
    let own = (if (is-firefox $node) { [{ id: $node.id, ws: $here }] } else { [] })
    let kids = (($node.nodes? | default []) ++ ($node.floating_nodes? | default []))
    $own ++ ($kids | each {|k| find-firefox $k $here } | flatten)
  }

  def main [...targets: string] {
    if ($targets | is-not-empty) {
      # shell-quote each target for `swaymsg exec` (sh -c): wrap each in single
      # quotes and replace every single quote with the sh escape sequence for one.
      # Built from \u{27} so the Nix indented string never sees two quotes in a row.
      let q = "\u{27}"
      let quoted = (
        $targets
        | each {|t| $"($q)($t | str replace -a $q $"($q)\\($q)($q)")($q)" }
        | str join " "
      )
      ^${swaymsg} exec $"${firefox} --new-window ($quoted)"
      return
    }

    let current = (^${swaymsg} -t get_workspaces | from json | where focused == true | get 0.name)
    let tree = (^${swaymsg} -t get_tree | from json)
    let matches = (find-firefox $tree "" | where ws == $current)

    if ($matches | is-empty) {
      ^${swaymsg} exec "${firefox} --new-window"
    } else {
      let id = ($matches | get 0.id)
      ^${swaymsg} $"[con_id=($id)] focus"
    }
  }
''
