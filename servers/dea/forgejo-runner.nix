# Forgejo Runner (native nixpkgs module, not gitea-actions-runner) for the
# nixvuln workflows: `ci` on pull requests and `/whitelist` comments.
#
# Jobs run on the host (label `self-hosted:host`), so they see the
# Nix-generated nixvuln config at /etc/nixvuln/config.toml, the host's nix
# daemon and the scanner tools referenced from that config.
#
# Setup (once):
#   1. Forgejo → Site administration → Actions → Runners → "Create new runner".
#      It shows a UUID and a token.
#   2. Put the UUID below (not secret).
#   3. Encrypt the token (just the token, nothing else) as
#      secrets/forgejo-runner/vertumnus/token.age.
{ dotfilesRoot, config, pkgs, ... }:
{
  # Runs on dea (nix daemon, writable store); Forgejo itself is on the vertumnus
  # microVM, reached over its public URL.
  age.secrets."forgejo-runner/vertumnus/token".file =
    (dotfilesRoot + "/secrets/forgejo-runner/vertumnus/token.age");

  services.forgejo-runner.instances.vertumnus = {
    enable = true;
    settings = {
      runner = {
        labels = [ "self-hosted:host" ];
        # One job at a time: a scan evaluates nixpkgs.
        capacity = 1;
      };
      server.connections.default = {
        url = "https://git.hannses.de/";
        uuid = "ef7b144e-3344-4c36-9eb7-0a250c9db77b";
      };
    };
    secrets.server.connections.default.token_url =
      config.age.secrets."forgejo-runner/vertumnus/token".path;
    # Defaults (bash, coreutils, curl, gawk, gnused, nodejs, wget) plus what the
    # nixvuln workflows need on the host. gitMinimal is always included.
    hostPackages =
      (with pkgs; [
        bash
        coreutils
        curl
        gawk
        gnused
        nodejs
        wget
        gnupg
        # `nixvuln ci` / `nixvuln whitelist-request` in the repos' workflows.
        config.services.nixvuln.package
      ])
      # the same scanner tools as the scheduled service (sbomnix, vulnix, grype, nix)
      ++ config.services.nixvuln.scannerPackages;
  };
}
