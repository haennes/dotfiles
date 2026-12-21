#!/usr/bin/env nu
# builds <flake>#<attr> on deus instead of locally (result stays on deus)
def main [attr: string] {
    let op = (nix flake archive .?submodules=1 --to ssh-ng://m_deus --json | from json | $in.path)
    print $"($op)"
    let cmd = $"nix build --accept-flake-config --no-link --print-out-paths ($op)#($attr)"
    let remote_cmd = $"bash -c \"nix-shell -p git --run '($cmd)'\""
    ^ssh m_deus_noports -o $"RemoteCommand=($remote_cmd)"
}
