{ ... }:
{
  imports = [
    ./ai
    ./utils
    ./hardware
    ./identity
    ./virtualization.nix
    ./desktop
    ./office
    ./state-version.nix
    ./vpn.nix
  ];
}
