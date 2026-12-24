rec {
  description = "System Config";

  nixConfig = {
    # abort-on-warn = true;
    extra-experimental-features = [
      # keep-sorted start sticky_comments=no block=yes
      # "flake-self-attrs"
      # "pipe-operators"
      # keep-sorted end
    ];
    # allow-import-from-derivation = false; #FIXME remove this, these are ifds

    extra-substituters = [
      # keep-sorted start sticky_comments=no block=yes
      "https://microvm.cachix.org"
      "https://nix-community.cachix.org/"
      "https://numtide.cachix.org/"
      # keep-sorted end
    ];
    extra-trusted-public-keys = [
      # keep-sorted start sticky_comments=no block=yes
      "microvm.cachix.org-1:oXnBc6hRE3eX5rSYdRyMYXnfzcCxC7yKPTbZXALsqys="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "numtide.cachix.org-1:2ps1kLBUWjxIneOy1Ik6cQjb41X0iXVXeHigGmycPPE="
      # keep-sorted end
    ];
  };
  inputs = {
    self.submodules = true; #FIXME this is an upstream bug
    nixpkgs-stable.url = "nixpkgs/nixos-26.05";
    nixpkgs-master.url = "github:nixos/nixpkgs";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    noogle-cli = {
      url = "github:juliamertz/noogle-cli";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        rust-overlay.follows = "rust-overlay";
      };
    };
    mcp-servers-nix = {
      url = "github:natsukium/mcp-servers-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mcp-nixos = {
      # url = "git+file:///home/hannses/programming/mcp-nixos";
      # url = "github:haennes/mcp-nixos?ref=feat-custom-flakes";
      url = "github:utensils/mcp-nixos";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-joint-venture = {
      url = "github:nix-joint-venture/nix-joint-venture?ref=recenct_files_zath_xour";
      # url = "/home/hannses/programming/nix/joint-venture";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    bindfs.url = "github:haennes/bindfs.nix";
    nix-alien.url = "github:thiagokokada/nix-alien";
    #nixpkgs.url = "git+file:///home/hannses/programming/nix/nixpkgs?ref=master_dotfiles";
    futils.url = "github:gytis-ivaskevicius/flake-utils-plus";
    watcher = {
      url = "github:haennes/watcher.nix";
      # url = "git+file:///home/hannses/programming/nix/watcher.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dns = {
      url = "github:nix-community/dns.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager-option-search = {
      url = "github:mipmip/home-manager-option-search";
      #url =
      #"git+file:///home/hannses/programming/nix/home-manager-option-search";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      # url = "github:nix-community/home-manager?ref=module-bato";
      url = "github:haennes/home-manager?ref=module-bato";
      # url = "git+file:///home/hannses/programming/nix/home-manager?ref=module-bato";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hyprcursor-phinger = {
      url = "github:jappie3/hyprcursor-phinger";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    helix = {
      url = "github:gj1118/helix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lazygit = {
      url = "github:haennes/lazygit?ref=custom-coauthor";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };
    dmenu-nix = {
      # TODO switch to the default branch once borbitter/dmenu.nix#3 is merged
      # private repository: fetched over ssh
      url = "git+ssh://forgejo@git.hannses.de/borbitter/dmenu.nix.git?ref=feat/dmenu-nix-menus";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nix-wrapper-modules.inputs.nixpkgs.follows = "nixpkgs";
      inputs.spec-kitty.follows = ""; # dev shell only
    };
    lazygit-nix = {
      url = "git+https://git.hannses.de/borbitter/lazygit.nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
      inputs.haumea.follows = "haumea";
    };

    nix-update-inputs = {
      url = "github:haennes/nix-update-input/cycle";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-inspect.url = "github:bluskript/nix-inspect";
    # provides homeManagerModules.default (pre-push hook installer, runs from this flake's store path)
    leaks = {
      url = "github:haennes/leaks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    haumea.url = "github:nix-community/haumea/v0.2.2";
    haumea.inputs.nixpkgs.follows = "nixpkgs";
    #split-monitor-workspaces = {
    #  url = "github:bivsk/split-monitor-workspaces/bivsk";
    #  inputs.hyprland.follows = "hyprland";
    #};

    microvm = {
      url = "github:astro/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-dns = {
      url = "github:Janik-Haag/nixos-dns";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    schema-jq = {
      url = "git+https://gist.github.com/pkoppstein/a5abb4ebef3b0f72a6ed.git";
      flake = false;
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-yazi-plugins = {
      #url = "github:Mcrtin/nix-yazi-plugins?ref=open-with-cmd+bookmarks";
      url = "github:lordkekz/nix-yazi-plugins";
      # url = "github:lordkekz/nix-yazi-plugins?ref=pull/71/head";
      # url = "github:haennes/nix-yazi-plugins?ref=use-upstream-pkgs";
      # url = "git+file:///home/hannses/programming/nix/nix-yazi-plugins?ref=package-whoosh";
      # url = "git+file:///home/hannses/programming/nix/nix-yazi-plugins?ref=fix-new-params";
      # url = "git+file:///home/hannses/programming/nix/nix-yazi-plugins?ref=fix-new-params-update";
      # url = "git+file:///home/hannses/programming/nix/nix-yazi-plugins";
      # url = "git+file:///home/hannses/programming/nix/nix-yazi-plugins?ref=main-greyxp1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-vbranch = {
      url = "github:haennes/git-vbranch";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-opencode-plugin = {
      url = "github:haennes/git-opencode-plugin";
      # url = "git+file:///home/hannses/programming/git-opencode-plugin";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    agenix = {
      url = "github:ryantm/agenix";
      #optional:
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wireguard-wrapper = {
      # url = "git+file:///home/hannses/programming/nix/wireguard-wrapper";
      url = "github:haennes/wireguard-wrapper.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wg-friendly-peer-names = {
      # url = "git+file:///home/hannses/programming/wg-friendly-peer-names";
      url = "github:haennes/wg-friendly-peer-names";
      # url = "git+file:///home/hannses/programming/wg-friendly-peer-names";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    syncthing-wrapper = {
      url = "github:haennes/syncthing-wrapper.nix";
      # url = "git+file:///home/hannses/programming/nix/syncthing-wrapper.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    IPorts = {
      url = "github:haennes/IPorts.nix";
      #url = "git+file:///home/hannses/programming/nix/IPorts";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    waybar-taskwarrior = {
      #url = "git+https://code.ole.blue/ole/waybar-taskwarrior.rs";
      # url = "github:haennes/waybar-taskwarrior.rs";
      url = "github:haennes/waybar-taskwarrior.rs/formatting-rewrite";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    waybar-nix = {
      url = "git+ssh://forgejo@git.hannses.de/borbitter/waybar.nix.git";
      # url = "git+file:///home/hannses/programming/nix/waybar.nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.waybar-taskwarrior.follows = "waybar-taskwarrior";
      inputs.rot.follows = "rot";
    };

    signal-whisper = {
      # url = "git+file:///home/hannses/programming/nix/signal-whisper";
      url = "github:haennes/signal-whisper";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-topology.url = "github:oddlama/nix-topology";
    esw-machines = {
      # url = "git+file:///home/hannses/programming/esw-machines";
      url = "github:haennes/esw-machines";
      # inputs.nixpkgs.follows = "nixpkgs";
    };
    esw-gemeinschaft = {
      url = "github:haennes/esw-gemeinschaftsraum/update";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    simple-nixos-mailserver = {
      url = "gitlab:simple-nixos-mailserver/nixos-mailserver/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote";

      # Optional but recommended to limit the size of your system closure.
      inputs = {
        nixpkgs.follows = "nixpkgs";
        rust-overlay.follows = "rust-overlay";
      };
    };

    nh = {
      # url = "github:unixpariah/nh";
      url = "github:haennes/nh";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    menu-calc = {
      url = "github:haennes/menu-calc";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pinentry-keepassxc = {
      # url = "github:amnore/pinentry-keepassxc";
      url = "github:haennes/pinentry-keepassxc";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        rust-overlay.follows = "rust-overlay";
      };

    };
    nix-search-tv = {
      # url = "github:3timeslazy/nix-search-tv";
      url = "github:haennes/nix-search-tv?ref=nixpkgs-sh-module";
      # url = "git+file:///home/hannses/programming/nix/nix-search-tv?ref=nixpkgs-sh-module";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        noogle-cli.follows = "noogle-cli";
      };
    };
    nix-minecraft = {
      url = "github:Infinidoge/nix-minecraft";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    fs-bookmarks = {
      url = "github:haennes/fs-bookmarks.nix";
      # url = "git+file:///home/hannses/programming/nix/fs-bookmars.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    typ2anki = {
      type = "git";
      url = "https://code.ole.blue/typ2anki/typ2anki.git";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.rust-overlay.follows = "rust-overlay";
      # inputs.flake-utils.follows = "flake-utils";
      # inputs.crane.follows = "crane";
      # inputs.treefmt-nix.follows = "treefmt-nix";
      submodules = true;
    };
    nuscht-search = {
      url = "github:NuschtOS/search";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vicinae-extensions = {
      url = "github:vicinaehq/extensions?rev=40d4729e4a831c8ecca369377815e9ca2c866872";
      # url = "git+file:///home/hannses/programming/vicinae-extensions";
    };

    strichliste-rs = {
      url = "git+https://code.ole.blue/strichliste-rs/strichliste-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sway-layout = {
      url = "github:haennes/sway-layout";
      # url = "git+file:///home/hannses/programming/sway/sway-layout";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix.url = "github:numtide/treefmt-nix";

    mkhh-website = {
      url = "git+https://git.hannses.de/borbitter/mkhh-website";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    savepoint = {
      url = "git+https://github.com/NamtaoProductions/savepoint/";
      # inputs.nixpkgs.follows = "nixpkgs";
    };
    rot = {
      url = "git+https://git.hannses.de/borbitter/rot.nix.git";
      # url = "git+file:///home/hannses/programming/nix/rot.nix";
      inputs.nixpkgs.follows = "nixpkgs";
      # inputs.flake-utils.follows = "flake-utils";
      inputs.deploy-rs.follows = "deploy-rs";
    };

    sasm = {
      url = "github:Dman95/SASM";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixda = {
      url = "git+https://git.hannses.de/borbitter/nixda.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      # keep-sorted start sticky_comments=no block=yes
      IPorts,
      deploy-rs,
      futils,
      git-opencode-plugin,
      home-manager,
      home-manager-option-search,
      mcp-nixos,
      menu-calc,
      nh,
      nix-minecraft,
      nix-topology,
      nix-update-inputs,
      nix-yazi-plugins,
      nixos-hardware,
      nur,
      nuscht-search,
      pinentry-keepassxc,
      rust-overlay,
      schema-jq,
      signal-whisper,
      sway-layout,
      syncthing-wrapper,
      treefmt-nix,
      watcher,
      wg-friendly-peer-names,
      wireguard-wrapper,
      rot,
      # keep-sorted end
      ...
    }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [
        # keep-sorted start sticky_comments=no block=yes
        "aarch64-linux"
        "x86_64-linux"
        # keep-sorted end
      ];
      lib = nixpkgs.lib.extend (
        self: super: {
          my = import ./lib {
            lib = self;
          };
        }
      );
      all_modules = [
        # keep-sorted start sticky_comments=no block=yes
        #nur.nixosModules.nur
        ./modules/all
        ./modules/sys/default.nix
        ./opts/default.nix
        ./secrets/ips.nix
        ./secrets/macs.nix
        ./secrets/ports.nix
        IPorts.nixosModules.default # adds ips, macs and ports
        nix-topology.nixosModules.default
        syncthing-wrapper.nixosModules.syncthing-wrapper
        watcher.nixosModules.default
        wg-friendly-peer-names.nixosModules.default
        wireguard-wrapper.nixosModules.wireguard-wrapper
        rot.nixosModules.default
        rot.nixosModules.rotcheckClient
        ./cve/cve-2026-98432.nix
        # keep-sorted end
      ];
      client_modules = [
        home-manager.nixosModules.home-manager
        #home-manager-option-search.nixosModules.default
        (import ./modules/home_manager)
        # keep-sorted start sticky_comments=no block=yes
        ./modules/gnome
        ./modules/gnome/specialisation.nix
        ./modules/headfull
        # keep-sorted end
      ];
      server_modules = [ ];
      # ./modules/microvm_guest.nix is not included as it includes these modules when using declarative configuration
      # inputs.microvm.nixosModules.microvm is not included as it automatically gets when using declarative configuration

      server = hostname: {
        config.is_server = true;
        config.is_client = false;
        imports = [ ./servers/${hostname} ] ++ server_modules;
      };
      client = hostname: {
        config.is_client = true;
        imports = [ ./systems/${hostname} ] ++ client_modules;
      };
      laptop = hostname: (client hostname) // { config.is_laptop = true; };

      microvm_host = {
        config.is_microvm_host = true;
      };
      microvm = hostname: {
        config.is_microvm = true;
        imports = [
          (server hostname)
          inputs.microvm.nixosModules.microvm
        ];
      };
      sshkeys = import ./secrets/sshkeys.nix;

      topology_pkgs = import nixpkgs {
        system = "x86_64-linux";
        overlays = [ nix-topology.overlays.default ];
      };

    in
    futils.lib.mkFlake {
      inherit self inputs;
      supportedSystems = [
        # keep-sorted start sticky_comments=no block=yes
        "aarch64-linux"
        "x86_64-linux"
        # keep-sorted end
      ];

      # TODO
      # packages = system: {
      #   wgfile-router = nixpkgs.legacyPackages.${system}.writers.writeText ''
      #   '';
      # };

      sharedOverlays = [
        # keep-sorted start sticky_comments=no block=yes
        git-opencode-plugin.overlays.default
        inputs.nix-alien.overlays.default
        mcp-nixos.overlays.default
        nh.overlays.default
        nix-update-inputs.overlays.default
        nix-yazi-plugins.overlays.default
        nur.overlays.default
        rust-overlay.overlays.default
        signal-whisper.overlays.default
        sway-layout.overlays.default
        inputs.lazygit.overlays.default
        # keep-sorted end

      ];
      nix = {
        generateRegistryFromInputs = true;
        generateNixPathFromInputs = true;
        linkInputs = true;
      };

      channels = {
        unstable = {
          # lets us explicitly declare that something is unfree
          input = nixpkgs;
          #config.allowUnfree = true;
          config = {
            allowUnfreePredicate =
              pkg:
              builtins.elem (lib.getName pkg) [
                "bambu-studio"
                "claude-code"
                "obsidian"
                "lutris"
                "steam"
                "steam-original"
                "steam-unwrapped"
                "steam-run"
                "corefonts-1" # ksp
                "corefonts" # ksp
                "vista-fonts" # ksp
                "clion"
                "minecraft-server"
                "canon-cups-ufr2"
                "segger-jlink"
              ];
            segger-jlink.acceptLicense = true;
          };
          overlaysBuilder = channels: [
            (final: prev: { inherit (channels.nixpkgs-stable) freecad; })
          ];
        };
        insecure = {
          input = nixpkgs;
          config.permittedInsecurePackages = [
            "electron-25.9.0"
            "segger-jlink-qt4-952"
          ];
        };
        deployrs = {
          input = nixpkgs;
          overlaysBuilder = channels: [
            deploy-rs.overlays.default
            (self: super: {
              deploy-rs = {
                inherit (channels.nixpkgs.pkgs) deploy-rs;
                lib = super.deploy-rs.lib;
              };
            })
          ];
        };
        pi = {
          input = nixpkgs;
        };

      };

      hostDefaults = rec {
        system = "x86_64-linux";
        modules = all_modules;
        channelName = "unstable";
        specialArgs = {
          inherit
            inputs
            sshkeys
            lib
            all_modules
            client_modules
            server_modules
            system
            nixConfig
            ;
          inherit (self) topology;
        };
        extraArgs = { inherit sshkeys system; };
      };

      deploy = {
        activationTimeout = 600;
        confirmTimeout = 120;
        nodes =
          let
            genNodeSimple = lib.my.genNodeSimple inputs;
          in
          (lib.my.mkDeploy {
            inherit inputs;
            inherit (inputs) self;
            exclude = [
              # keep-sorted start sticky_comments=no block=yes
              "pons"
              "welt"
              # keep-sorted end
            ];
          })
          // (genNodeSimple self "welt")
          // (genNodeSimple self "pons")
          // (genNodeSimple self "xaver");
      };

      rot = {
        nodes = lib.mapAttrs' (n: v: lib.nameValuePair n {hostname = n;}) self.nixosConfigurations;
      };
      formatter = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          formattingConfig =
            { ... }:
            {
              projectRootFile = ".root";
              programs = {
                nixfmt.enable = true;
                keep-sorted.enable = true;
              };
            };
          treeFmtEval = inputs.treefmt-nix.lib.evalModule pkgs formattingConfig;

        in
        treeFmtEval.config.build.wrapper
      );

      topology.x86_64-linux = import nix-topology {
        pkgs = topology_pkgs; # Only this package set must include nix-topology.overlays.default
        modules = [
          # Your own file to define global topology. Works in principle like a nixos module but uses different options.
          #./topology.nix
          # Inline module to inform topology of your existing NixOS hosts.
          { nixosConfigurations = self.nixosConfigurations; }
        ];
      };
      hosts = {
        deus = {
          modules = [
            (server "deus")
            microvm_host
          ];
        };
        dea = {
          modules = [
            (server "dea")
            microvm_host
          ];
        };
        # welt = {
        #   modules = [ (server "welt") inputs.nixos-dns.nixosModules.dns ];
        # };
        pons = {
          modules = [
            (server "pons")
            inputs.nixos-dns.nixosModules.dns
          ];
        };
        #porta = { modules = [ (server "porta") ]; };
        #syncschlawiner = { modules = [ (server "syncschlawiner") ]; };
        #syncschlawiner_mkhh = { modules = [ (server "syncschlawiner_mkhh") ]; };
        #tabula = { modules = [ (server "tabula") ]; };
        #tabula = { modules = [ (microvm "tabula") ]; };
        #tabula_mkhh = { modules = [ (server "tabula_mkhh") ]; };
        #hermes = { modules = [ (server "hermes") ]; };
        #fons = { modules = [ (microvm "fons") ]; };
        #grapheum = { modules = [ (server "grapheum") ]; };
        yoga = {
          modules = [
            (laptop "yoga")
            microvm_host
          ];
        };
        fabulinus = {
          system = "aarch64-linux";
          modules = [
            (server "fabulinus")
            nixos-hardware.nixosModules.raspberry-pi-4
          ];
        };

        thinkpad = {
          modules = [ (laptop "thinkpad") ];
        };
        xaver = {
          modules = [ (laptop "xaver") ];
        };
        thinknew = {
          modules = [
            (laptop "thinknew")
            microvm_host
          ];
        };
      };
      hydraJobs = {
        system-builds =
          let
            makeConfigurations =
              configurations:
              builtins.listToAttrs (
                map (configuration: {
                  name = configuration;
                  value = self.nixosConfigurations.${configuration}.config.system.build.toplevel;
                }) configurations
              );
          in
          makeConfigurations [ "dea" ];
      };
      s = self;
    };
}
