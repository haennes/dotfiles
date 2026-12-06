# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  config,
  specialArgs,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    # keep-sorted start sticky_comments=no block=yes
    inputs.lanzaboote.nixosModules.lanzaboote
    # keep-sorted end
  ];

  # Bootloader.
  #boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # Lanzaboote currently replaces the systemd-boot module.
  # This setting is usually set to true in configuration.nix
  # generated at installation time. So we force it to false
  # for now.
  boot.loader.systemd-boot.enable = lib.mkForce false;

  my.hardware.fwupd.enable = false;
  my.utils.rg.enable = false;
  my.nix.monitored.enable = false;

  my.desktop.monitors.builtin = "eDP-1";

  # eDP panel PSR triggers DMCUB hangs ("DMCUB error" + "flip_done timed out"),
  # freezing the display (seen 2026-12-17 and 2026-12-21). 0x10 = DC_DISABLE_PSR.
  # Panel replay isn't supported by this panel, so no need for 0x400.
  boot.kernelParams = [ "amdgpu.dcdebugmask=0x10" ];
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
  };

  boot.initrd.luks.devices."luks-25879778-fcba-4dab-9ad7-a929638b13ec".device =
    "/dev/disk/by-uuid/25879778-fcba-4dab-9ad7-a929638b13ec";
  networking.hostName = "yoga"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  services.syncthing-wrapper = {
    enable = true;
  };
  services.syncthing = {
    dataDir = "/syncthing";
    #user = "hannses";
  };

  my.fs-watchers = {
    w.typst = true;
    w.xournalpp = true;
    w.nc-sync = true;
  };
  services.wireguard-wrapper.enable = true; # currently wg0 forwarind all traffic is broken
  networking.networkmanager.unmanaged = [ "wg0" ];

  microvmHost.extInterface = "wlp1s0";
  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  services.fs-watcher = {
    enable = true;
    user = config.services.syncthing.user;
  };

  my.fs-watchers.w.devshell = true;
  services.devshell-preload = {
    roots = [ "/home/hannses/programming" ];
  };

  my.office.modelling.kicad.enable = true;
}
