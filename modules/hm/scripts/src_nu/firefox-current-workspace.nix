{ pkgs, ... }:
let
  swaymsg = "${pkgs.swayfx}/bin/swaymsg";
  firefox = "${pkgs.firefox}/bin/firefox";
in
''
  # sway-only: focus an existing firefox window on the focused workspace, or
  # open a new one there. Unlike plain `firefox`, this never jumps to the
  # workspace of an existing firefox window.
  def is-firefox [node: record] {
    (($node.app_id? | default "") == "firefox") or (($node.window_properties?.class? | default "") == "firefox")
  }

  # flatten the tree into { id, ws } for every firefox window, tracking the
  # workspace each window lives on
  def find-firefox [node: record, ws: string] {
    let here = (if ($node.type? | default "") == "workspace" { $node.name } else { $ws })
    let own = (if (is-firefox $node) { [{ id: $node.id, ws: $here }] } else { [] })
    let kids = (($node.nodes? | default []) ++ ($node.floating_nodes? | default []))
    $own ++ ($kids | each {|k| find-firefox $k $here } | flatten)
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
''
