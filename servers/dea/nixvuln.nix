{config, lib, pkgs, ...}: {
  age.secrets = {
    "nixvuln/home/bottoken".file = ../../secrets/nixvuln/home/bottoken.age;
    "nixvuln/home/gpgkey".file = ../../secrets/nixvuln/home/gpgkey.age;
  };
  # sbomnix calls `nix` (path-info, nix-store); vulnxscan also runs vulnix and
  # grype. The module only puts git and gnupg on the service PATH.
  systemd.services.nixvuln.path = [
    pkgs.sbomnix
    pkgs.vulnix
    pkgs.grype
    config.nix.package
  ];
   services.nixvuln = {
            enable = true;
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
