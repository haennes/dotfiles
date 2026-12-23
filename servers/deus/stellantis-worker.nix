# Stellantis OAuth login worker (andreadegiovine/homeassistant-stellantis-vehicles-worker-v2).
# Drives a headless Chromium via Playwright and returns the OAuth code over HTTP.
# Only reachable on loopback: Home Assistant on this host calls http://127.0.0.1:3000.
# No secrets here: credentials are sent per request by Home Assistant.
{
  lib,
  pkgs,
  ...
}:
let
  rev = "63c4fab139074087697b56aa310647c58dc51ad7";
  port = 3000;

  # Chromium from nixpkgs, used instead of Playwright's downloaded browser.
  chromium = lib.getExe pkgs.chromium;

  # Source from GitHub at the commit the Dockerfile was built from. main.py is patched
  # inside the derivation only; the local clone is never modified.
  workerSrc = pkgs.fetchFromGitHub {
    owner = "andreadegiovine";
    repo = "homeassistant-stellantis-vehicles-worker-v2";
    inherit rev;
    hash = "sha256-BVWUy0vB3k429T6An9fs2mnxboSlC9XXmtSoNEvWz68=";
  };

  worker = pkgs.stdenvNoCC.mkDerivation {
    pname = "stellantis-worker";
    version = lib.substring 0 7 rev;
    src = workerSrc;
    dontBuild = true;
    postPatch = ''
      substituteInPlace main.py \
        --replace-fail 'headless=True,' 'headless=True, executable_path="${chromium}",'
    '';
    installPhase = ''
      runHook preInstall
      install -Dm444 main.py $out/share/stellantis-worker/main.py
      runHook postInstall
    '';
  };

  py = pkgs.python3Packages;

  # requirements.txt pins playwright==1.42.0. nixpkgs ships a newer driver, so the 1.42.0
  # wheel is fetched and its bundled node driver is patched for NixOS.
  playwright = py.buildPythonPackage rec {
    pname = "playwright";
    version = "1.42.0";
    format = "wheel";
    src = py.fetchPypi {
      inherit pname version format;
      dist = "py3";
      python = "py3";
      abi = "none";
      platform = "manylinux1_x86_64";
      hash = "sha256-MT8lUady9XyczKAXxN1GYfIncWb54dhLv1ouMW8PiSw=";
    };
    nativeBuildInputs = [ pkgs.autoPatchelfHook ];
    buildInputs = [ pkgs.stdenv.cc.cc.lib ];
    dependencies = [
      py.greenlet
      py.pyee
    ];
    # The 1.42.0 metadata pins exact greenlet/pyee versions; nixpkgs carries newer ones.
    pythonRelaxDeps = [
      "greenlet"
      "pyee"
    ];
    doCheck = false;
    pythonImportsCheck = [ "playwright.sync_api" ];
  };

  pythonEnv = pkgs.python3.withPackages (_: [
    py.fastapi
    py.uvicorn
    playwright
  ]);
in
{
  systemd.services.stellantis-worker = {
    description = "Stellantis OAuth login worker (loopback only)";
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    environment = {
      HOME = "/var/lib/stellantis-worker";
      PYTHONUNBUFFERED = "1";
    };
    serviceConfig = {
      ExecStart = lib.concatStringsSep " " [
        "${pythonEnv}/bin/uvicorn"
        "--app-dir ${worker}/share/stellantis-worker"
        "main:app"
        "--host 127.0.0.1"
        "--port ${toString port}"
      ];
      DynamicUser = true;
      StateDirectory = "stellantis-worker";
      WorkingDirectory = "/var/lib/stellantis-worker";
      UMask = "0077";
      Restart = "on-failure";
      RestartSec = 5;

      # Hardening. Chromium runs with --no-sandbox (see main.py), so no sandbox syscalls are needed.
      # MemoryDenyWriteExecute is intentionally not set: V8 and Chromium JIT need W+X memory.
      NoNewPrivileges = true;
      CapabilityBoundingSet = "";
      AmbientCapabilities = "";
      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectKernelLogs = true;
      ProtectControlGroups = true;
      ProtectClock = true;
      ProtectHostname = true;
      RestrictSUIDSGID = true;
      RestrictRealtime = true;
      LockPersonality = true;
      SystemCallArchitectures = "native";
      RestrictAddressFamilies = [
        "AF_UNIX"
        "AF_INET"
        "AF_INET6"
        "AF_NETLINK"
      ];
    };
  };
}
