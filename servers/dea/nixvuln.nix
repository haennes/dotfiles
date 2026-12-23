{ dotfilesRoot, config, lib, pkgs, ...}: {
  age.secrets = {
    "nixvuln/home/bottoken".file = (dotfilesRoot + "/secrets/nixvuln/home/bottoken.age");
    "nixvuln/home/gpgkey".file = (dotfilesRoot + "/secrets/nixvuln/home/gpgkey.age");
  };
  # dea restricts the nix daemon (allowed-users, set by nix-serve). The scans
  # evaluate and realise flakes through it: the module allows its own service
  # user (allowNixDaemon); the Forgejo runner's jobs need theirs too.
  nix.settings.allowed-users = [ "forgejo-runner-vertumnus" ];
   services.nixvuln = {
            enable = true;
            # scanner tools on the service PATH come from the module's default
            # `scannerPackages` (sbomnix, vulnix, grype, nix).
            allowNixDaemon = true;
            schedule = "daily";
            tokenFiles = {
              home = config.age.secrets."nixvuln/home/bottoken".path;   # from your secret manager
            };
            signingKeyFiles = {
              home = config.age.secrets."nixvuln/home/gpgkey".path;
            };
            settings = {
              scanner = {
                # vulnxscan ships in sbomnix (it runs vulnix, grype and OSV itself).
                vulnxscan_bin = lib.getExe' pkgs.sbomnix "vulnxscan";
                sbomnix_bin = lib.getExe' pkgs.sbomnix "sbomnix";
                require_cpe_dictionary = true;
                include_buildtime = false;
                extra_args = [ ];
              };
              tracker = {
                base_url = "https://tracker.security.nixos.org";
                timeout_seconds = 60;
                max_concurrency = 4;
                user_agent = "nixvuln/0.2";
              };
              defaults.paths_view = "tree";
              instances = {
                home = {
                  base_url = "https://git.hannses.de";
                  signing_key_fingerprint = "C9424BB3835EBCAE6DDD6D48FC47C0F405D7345F";
                };
              };
              # A deliberately tiny scan target (~10 store paths, 34 MiB) so the
              # scan stays cheap.
              repos = [
                {
                  instance = "home";
                  owner = "borbitter";
                  name = "nixvuln-demo";
                  targets = [
                    { name = "demo"; ref = ".#"; }
                  ];
                }
              ];
            };
          };
}
