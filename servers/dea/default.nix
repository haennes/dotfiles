# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ specialArgs, lib, inputs, ... }:
let
  hostname = "tabula_1";
in
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    # keep-sorted start sticky_comments=no block=yes
    #./kasm.nix
    #./services/backup.nix
    ./signal-whisper.nix
    ./hydra.nix
    ./ipfs.nix
    ./nextcloud.nix
    ./forgejo-runner.nix
    ./nixvuln.nix
    ./optionsearch.nix
    ./taskchampion.nix
    ./vms.nix
    ./zfs.nix
    inputs.nixda.nixosModules.default
    inputs.signal-whisper.nixosModules.default
    # keep-sorted end
  ];

  # Bootloader.
  boot.loader.grub = {
    enable = true;
    device = "/dev/sdc";
    useOSProber = true;
  };
  services.nix-serve.enable = true; # is configured in modules/all/nix-serve

  services.getty.autologinUser = "root";

  #services.syncthing_wrapper = { enable = true; };
  #services.syncthing = {
  #  dataDir = "/data/syncthing";
  #  user = "hannses";
  #};

  microvmHost.extInterface = "enp0s31f6";
  networking.useNetworkd = true;

  #networking.networkmanager.unmanaged = [ "wg0" ];
  #networking.networkmanager.enable = true;
  services.wireguard-wrapper.enable = true;

  networking.hostName = "dea"; # Define your hostname.

  my.fs-watchers = {
    w.typst = true;
    w.xournalpp = true;
  };

}
