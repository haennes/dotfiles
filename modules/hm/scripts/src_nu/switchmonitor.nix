{ ... }:
''
  def main [dir?: string] {
    let dir = (if $dir == null { "next" } else { $dir })
    let mons = (hyprctl monitors -j | from json)
    let monitors = ($mons | get name)
    let count = ($monitors | length)
    let focused = ($mons | where focused == true)
    let current = (if ($focused | is-empty) { "" } else { $focused | get 0.name })
    let idx = (
      0..($count - 1)
      | each {|i| if ($monitors | get $i) == $current { $i } else { -1 } }
      | math max
    )
    let target = (if $dir == "prev" {
      if $idx <= 0 { $count - 1 } else { $idx - 1 }
    } else {
      if $idx < 0 or $idx >= ($count - 1) { 0 } else { $idx + 1 }
    })
    hyprctl dispatch focusmonitor ($monitors | get $target)
  }
''
