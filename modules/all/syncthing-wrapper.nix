{
  dotfilesRoot,
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
let
  inherit (lib)
    mapAttrs
    attrNames
    head
    splitString
    tail
    optional
    concatStringsSep
    ;
  splitStringOnce =
    sep: str:
    let
      sp = (splitString sep str);
      first = head sp;
      second = (concatStringsSep sep (tail sp));
    in
    [ first ] ++ optional (second != "") second;
  #TODO move to own lib
  ids = import (dotfilesRoot + "/secrets/not_so_secret/syncthing.key.nix");
  ids_attrs = mapAttrs (_: v: { id = v; }) ids;
  #sharedFolderFn = { folder_name, DirUsers, DirGroups }:
  #  "${config.services.syncthing.dataDir}/${folder_name}";
  #family_if_client = (if (config.is_client) then {
  #  DirGroups = [ "family" ];
  #  ensureDirExists = "setfacl";
  #} else
  #  { });
  devices = rec {
    all_pcs = { inherit (ids_attrs) mainpc yoga; };
    all_pcs_minimal = all_pcs // {
      inherit (ids_attrs) thinkpad xaver;
    };
    all_handys = {
      inherit (ids_attrs)
        handyHannes
        handyMum
        handyDad
        tablet
        ;
    };
    servers = { inherit (ids_attrs) dea deus; };
    all_servers = servers // {
      inherit (ids_attrs)
        tabula
        tabula_1
        tabula_3
        proserpina_1
        proserpina_2
        fons
        fabulinus
        ;
    };

    #uni = { inherit stefan_handy sebastian_s_mac sebastian_r_laptop; };
  }
  // ids_attrs;
in
{
  imports = [ ./syncthing_wrapper_secrets.nix ];
  services.syncthing-wrapper = {
    secrets = {
      keyFunction = hostname: config.age.secrets."syncthing_key_${hostname}".path;
      certFunction =
        hostname:
        lib.mkIf (config.services.syncthing.enable) config.age.secrets."syncthing_cert_${hostname}".path;
    };
    defaultEnsure = lib.mkIf config.is_client {
      DirExists = true;
      group = {
        group = true;
        recursive = false;
      };
      owner = {
        owner = true;
        recursive = false;
      };
    };
    defaultVersioning.simple.params.keep = 10;
    servers = attrNames devices.all_servers;
    pseudoGroups."family" = [
      # keep-sorted start sticky_comments=no block=yes
      "dad"
      "hannses"
      "mum"
      # keep-sorted end
    ];
    legacyIDMap = {
      # keep-sorted start sticky_comments=no block=yes
      "dad__Galerie" = "ThomasGalerie";
      "dad__Kamera" = "ThomasKamera";
      "esw-machine__esw-machines" = "esw-machines";
      "hannses__3d_printing" = "3d_printing";
      "hannses__AegisBak" = "AegisBak";
      "hannses__AnkiBackup" = "AnkiBackup";
      "hannses__AntennaBak" = "AntennaBak";
      "hannses__Documents" = "Documents";
      "hannses__DownloadHandy" = "DownloadHandyH";
      "hannses__Downloads" = "Downloads";
      "hannses__Galerie" = "HannesGalerie";
      "hannses__Kamera" = "HannesKamera";
      "hannses__Music" = "Music";
      "hannses__Notes" = "Notes";
      "hannses__SignalBackup" = "SignalBackup";
      "hannses__Templates" = "Templates";
      "hannses__Videos" = "Videos";
      "hannses__freshrss" = "freshrss";
      "hannses__game_servers" = "game_servers";
      "hannses__programming" = "programming";
      "hannses__website" = "website";
      "mum__Galerie" = "AlexandraGalerie";
      "mum__Kamera" = "AlexandraKamera";
      "mum__WA" = "AlexandraWA";
      # keep-sorted end
    };
    paths = {
      users = {
        userDirFolderMap = {
          hannses.AnkiBackup = "/home/hannses/.local/share/Anki2/User 1/backups";
        };
        defaultUserDir = "/home";
      };
    };
    idToOptionalUserName =
      folderId:
      let
        v = head (splitStringOnce "__" folderId);
        cfg = config.services.syncthing-wrapper;
      in
      if v == (cfg.idToTargetName folderId) then null else v;
    folders =
      with devices;
      with devices.all_handys;
      with devices.all_servers;
      with devices.all_pcs;
      {
        "hannses__freshrss".devices = {
          inherit fons;
        }
        // servers;
        "Family" = {
          devices = all_pcs // servers // { inherit thinkpad thinknew; };
          pseudoGroups = [ "family" ];
        };
        "Passwords" = {
          devices =
            all_pcs_minimal
            // all_handys
            // servers
            // {
              inherit thinkpad thinknew;
            };
          versioning.simple.params.keep = 100;
          pseudoGroups = [ "family" ];
        };

        "hannses__AnkiBackup".devices = all_pcs_minimal // servers;
        "hannses__3d_printing".devices = all_pcs_minimal // servers;
        "hannses__Documents".devices = all_pcs_minimal // servers;
        "hannses__Notes".devices = all_pcs_minimal // servers;
        "hannses__Downloads".devices = all_pcs_minimal // servers;
        "hannses__Music".devices = all_pcs // servers;
        "Pictures" = {
          devices = servers;
          pseudoGroups = [ "family" ];
        };
        "hannses__Templates".devices = all_pcs_minimal // servers;
        "hannses__Videos".devices = all_pcs // servers;
        "hannses__game_servers".devices = all_pcs // servers;
        "hannses__programming".devices = all_pcs // servers;
        "hannses__AegisBak".devices = {
          inherit handyHannes;
        }
        // all_pcs_minimal
        // servers;
        "hannses__AntennaBak".devices = {
          inherit handyHannes;
        }
        // all_pcs_minimal
        // servers;
        "hannses__SignalBackup" = {
          devices = {
            inherit handyHannes;
          }
          // servers;
          versioning.trashcan.params = {
            cleanoutDays = 5;
          }; # disable versioning to not overwhelm server storage
        };
        "hannses__DownloadHandy".devices = {
          inherit handyHannes;
        }
        // all_pcs_minimal
        // servers;
        "hannses__Kamera".devices = {
          inherit handyHannes;
        }
        // all_pcs
        // servers;
        "hannses__Galerie".devices = {
          inherit handyHannes;
        }
        // all_pcs
        // servers;
        "mum__WA".devices = {
          inherit handyMum yoga thinknew;
        }
        // servers;
        "mum__Kamera".devices = {
          inherit handyMum thinknew;
        }
        // servers;
        "mum__Galerie".devices = {
          inherit handyMum thinknew;
        }
        // servers;
        "dad__Kamera".devices = {
          inherit thinknew;
        }
        // servers;
        "dad__Galerie".devices = {
          inherit thinknew;
        }
        // servers;
        "hannses__website".devices = {
          inherit tabula tabula_1 tabula_3;
        }
        // all_pcs_minimal;
        "esw-machine__esw-machines".devices = {
          inherit fabulinus proserpina_1 proserpina_2 deus;
        }
        // servers;
        # gesw sqlite db, only safe as long as one gesw instance writes at a time (pons: backup upstream)
        "esw-machine__eswg".devices = {
          inherit proserpina_1 proserpina_2;
        }
        // servers;
        "scan" = {
          pseudoGroups = [ "family" ];
          devices = {
            inherit janus_1 thinknew;
          }
          // all_pcs_minimal
          // servers;
        };
      };
  };

  services.syncthing = {
    settings = {
      options = {
        urAccepted = -1; # do not send reports
        relaysEnabled = true;
      };
    };
    guiAddress = "127.0.0.1:${toString config.ports.ports.curr_ports.syncthing.gui}";
  };
}
