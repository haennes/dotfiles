{ lib, ... }:
{
  options = {
    my.fs-watchers.enable = lib.mkEnableOption "fs-watchers";
  };
  imports = [
    # keep-sorted start sticky_comments=no block=yes
    ./devshell.nix
    ./nextcloud_sync_fs.nix
    ./typst.nix
    ./xournalpp.nix
    # keep-sorted end
  ];
}
