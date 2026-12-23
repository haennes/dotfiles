{ dotfilesRoot, specialArgs, lib, ... }:
let
  hostnames = [
    # keep-sorted start sticky_comments=no block=yes
    "fons"
    "hesperos_1"
    "historia"
    "janus_1"
    "minerva"
    "pales_1"
    "proserpina_1"
    "tabula_1"
    "terminus"
    "vertumnus"
    # "mkhh"
    # keep-sorted end
  ];
  inherit (lib) mkMerge listToAttrs map;
in
{
  imports = (
    map (
      hostname:
      { ... }:
      {
        age.secrets."sshkeys/${hostname}/age_key" = {
          path = "/persistant/microvms/${hostname}/age_key";
          file = (dotfilesRoot + "/secrets/sshkeys/${hostname}/age_key.age");
          symlink = false;
        };
        age.secrets."sshkeys/${hostname}/ssh_host_ed25519_key" = {
          path = "/persistant/microvms/${hostname}/ssh/ssh_host_ed25519_key";
          file = (dotfilesRoot + "/secrets/sshkeys/${hostname}/ssh_host_ed25519_key.age");
          symlink = false;
        };
        age.secrets."sshkeys/${hostname}/ssh_host_rsa_key" = {
          path = "/persistant/microvms/${hostname}/ssh/ssh_host_rsa_key";
          file = (dotfilesRoot + "/secrets/sshkeys/${hostname}/ssh_host_rsa_key.age");
          symlink = false;
        };
      }
    ) hostnames
  );
  microvm.vms = {
    tabula_1 = {
      inherit specialArgs;
      config = (dotfilesRoot + "/vms/instances/tabula_1.nix");
      pkgs = null;
    };

    minerva = {
      inherit specialArgs;
      config = (dotfilesRoot + "/vms/singletons/minerva");
      pkgs = null;
    };

    vertumnus = {
      inherit specialArgs;
      config = (dotfilesRoot + "/vms/singletons/vertumnus");
      pkgs = null;
    };
    proserpina_1 = {
      inherit specialArgs;
      config = (dotfilesRoot + "/vms/instances/proserpina_1.nix");
      pkgs = null;
    };
    historia = {
      inherit specialArgs;
      config = (dotfilesRoot + "/vms/singletons/historia");
      pkgs = null;
    };

    # mkhh = {
    #   inherit specialArgs;
    #   config = (dotfilesRoot + "/vms/singletons/mkhh");
    #   pkgs = null;
    # };

    fons = {
      inherit specialArgs;
      config = (dotfilesRoot + "/vms/singletons/fons");
      pkgs = null;
    };
    pales_1 = {
      inherit specialArgs;
      config = (dotfilesRoot + "/vms/instances/pales_1.nix");
      pkgs = null;
    };
    terminus = {
      inherit specialArgs;
      config = (dotfilesRoot + "/vms/singletons/terminus");
    };
    janus_1 = {
      inherit specialArgs;
      config = (dotfilesRoot + "/vms/instances/janus_1.nix");
    };
    hesperos_1 = {
      inherit specialArgs;
      config = (dotfilesRoot + "/vms/instances/hesperos_1.nix");
      pkgs = null;
    };
  };

  #microvm.vms = lib.my.mkVMS {
  #  names = [
  #    "tabula"
  #    "fons"
  #    "historia"
  #    "minerva"
  #    "vertumnus"
  #    "concordia"
  #    "proserpina"
  #  ];
  #  inherit specialArgs;
  #};
}
