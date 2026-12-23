# Home Assistant, only reachable via wireguard (wg0).
# Integration credentials are entered in the HA web UI (no secrets in this repo).
# User accounts are created from the agenix secret ha-users.age via the HA API.
{
  lib,
  pkgs,
  config,
  ...
}:
let
  hass = pkgs.home-assistant;
  py = hass.passthru.python3Packages;
  port = 8123; # hardcoded on purpose, not part of secrets/ports.nix

  py-uconnect = py.buildPythonPackage rec {
    pname = "py-uconnect";
    version = "1.0.3";
    pyproject = true;
    src = py.fetchPypi {
      pname = "py_uconnect";
      inherit version;
      hash = "sha256-+aOPxzNCvXdR2LQBqeZcahRVfK5XS/dNKnaPi5qmZas=";
    };
    build-system = [ py.setuptools ];
    dependencies = [ py.aiohttp ];
    doCheck = false;
  };

  py-stellantis-ssdp = py.buildPythonPackage rec {
    pname = "py-stellantis-ssdp";
    version = "0.3.5";
    pyproject = true;
    src = py.fetchPypi {
      pname = "py_stellantis_ssdp";
      inherit version;
      hash = "sha256-/GtQuSo/xu9LxE0tNLQ0DAHfTWfmnNNPnT59KaelP4U=";
    };
    build-system = [ py.setuptools ];
    dependencies = [
      py.aiohttp
      py.cryptography
    ];
    doCheck = false;
  };

  stellantis-vehicles = py.pkgs.buildHomeAssistantComponent rec {
    owner = "andreadegiovine";
    domain = "stellantis_vehicles";
    version = "da6f1e869356ea56a6f75b179518b549b436da20";
    src = pkgs.fetchFromGitHub {
      owner = "andreadegiovine";
      repo = "homeassistant-stellantis-vehicles";
      rev = version;
      hash = "sha256-syH3ecE/8ZPnRBCter35FyqoLSerA03lYHal72P74mA=";
    };
    dependencies = [
      py-uconnect
      py-stellantis-ssdp
      py.pycryptodome
      py.paho-mqtt
      py.cryptography
      py.pillow
      py.requests
    ];
  };

  # Local polling of the sonnenBatterie (IP + API token), no cloud, no extra Python deps.
  sonnenbatterie-integration = py.pkgs.buildHomeAssistantComponent rec {
    owner = "mrpointblue";
    domain = "sonnenbatterie";
    version = "0555df5694960e9e39b6cc46c9846b544e32aa0e";
    src = pkgs.fetchFromGitHub {
      owner = "mrpointblue";
      repo = "sonnenBatterie-Integration";
      rev = version;
      hash = "sha256-PpD1/zwRDL3dNjTiMZpWAvre1DlXzUctx88ylhiksNs=";
    };
  };

  # Users to create. Each one needs its own agenix secret secrets/ha-user-<username>.age
  # containing only the password. Exactly one user is the owner (created via onboarding).
  haUsers = [
    {
      name = "Hannes";
      username = "hannses";
      owner = true;
    }
  ];
  haSecretName = u: "ha-user-${u.username}";

  # Creates the owner (onboarding API) and any missing users (WebSocket API).
  createUsersScript = pkgs.writeText "ha-create-users.py" ''
    import asyncio
    import json
    import sys

    import aiohttp

    BASE = "http://127.0.0.1:${toString port}"
    CLIENT_ID = BASE + "/"

    with open(sys.argv[1]) as f:
        USERS = json.load(f)
    for u in USERS:
        with open(u.pop("password_file")) as f:
            u["password"] = f.read().strip()
    OWNER = next(u for u in USERS if u.get("owner"))
    OTHERS = [u for u in USERS if not u.get("owner")]


    async def wait_up(s):
        for _ in range(120):
            try:
                async with s.get(f"{BASE}/api/onboarding") as r:
                    if r.status == 200:
                        return await r.json()
                    if r.status == 404:
                        return None  # onboarding already finished
            except aiohttp.ClientError:
                pass
            await asyncio.sleep(5)
        raise SystemExit("home assistant did not come up")


    def user_onboarded(body):
        if body is None:
            return True
        if isinstance(body, dict):
            return "user" in body.get("done", [])
        return any(step.get("step") == "user" and step.get("done") for step in body)


    async def get_token(s, data):
        async with s.post(f"{BASE}/auth/token", data=data) as r:
            r.raise_for_status()
            return (await r.json())["access_token"]


    async def onboard_owner(s):
        payload = {
            "client_id": CLIENT_ID,
            "name": OWNER["name"],
            "username": OWNER["username"],
            "password": OWNER["password"],
            "language": "en",
        }
        async with s.post(f"{BASE}/api/onboarding/users", json=payload) as r:
            r.raise_for_status()
            code = (await r.json())["auth_code"]
        return await get_token(
            s, {"grant_type": "authorization_code", "code": code, "client_id": CLIENT_ID}
        )


    async def login_owner(s):
        flow = {"client_id": CLIENT_ID, "handler": ["homeassistant", None], "redirect_uri": CLIENT_ID}
        async with s.post(f"{BASE}/auth/login_flow", json=flow) as r:
            r.raise_for_status()
            flow_id = (await r.json())["flow_id"]
        cred = {"client_id": CLIENT_ID, "username": OWNER["username"], "password": OWNER["password"]}
        async with s.post(f"{BASE}/auth/login_flow/{flow_id}", json=cred) as r:
            r.raise_for_status()
            res = await r.json()
        if "result" not in res:
            raise SystemExit("login as owner failed, check the owner entry in ha-users.age")
        return await get_token(
            s, {"grant_type": "authorization_code", "code": res["result"], "client_id": CLIENT_ID}
        )


    async def create_missing(s, token):
        url = BASE.replace("http", "ws", 1) + "/api/websocket"
        async with s.ws_connect(url) as ws:
            await ws.receive_json()  # auth_required
            await ws.send_json({"type": "auth", "access_token": token})
            if (await ws.receive_json())["type"] != "auth_ok":
                raise SystemExit("websocket auth failed")

            await ws.send_json({"id": 1, "type": "config/auth/list"})
            existing = {u["name"] for u in (await ws.receive_json())["result"]}

            msg_id = 2
            for u in OTHERS:
                if u["name"] in existing:
                    continue
                await ws.send_json({
                    "id": msg_id,
                    "type": "config/auth/create",
                    "name": u["name"],
                    "group_ids": ["system-users"],
                })
                res = await ws.receive_json()
                if not res.get("success"):
                    raise SystemExit(f"creating {u['name']} failed: {res}")
                user_id = res["result"]["user"]["id"]
                msg_id += 1
                await ws.send_json({
                    "id": msg_id,
                    "type": "config/auth_provider/homeassistant/create",
                    "user_id": user_id,
                    "username": u["username"],
                    "password": u["password"],
                })
                res = await ws.receive_json()
                if not res.get("success"):
                    raise SystemExit(f"setting credentials for {u['name']} failed: {res}")
                msg_id += 1


    async def main():
        async with aiohttp.ClientSession() as s:
            body = await wait_up(s)
            token = await (login_owner(s) if user_onboarded(body) else onboard_owner(s))
            if OTHERS:
                await create_missing(s, token)


    asyncio.run(main())
  '';
  createUsersPython = py.python.withPackages (ps: [ ps.aiohttp ]);
  # Creates the sonnenBatterie config entry via HA's config flow API, using the
  # IP and API token from agenix. HA itself aborts if the IP is already configured.
  sonnenSetupScript = pkgs.writeText "ha-setup-sonnenbatterie.py" ''
    import asyncio
    import json
    import sys

    import aiohttp

    BASE = "http://127.0.0.1:${toString port}"
    CLIENT_ID = BASE + "/"

    with open(sys.argv[1]) as f:
        CFG = json.load(f)


    def read_secret(path):
        with open(path) as f:
            return f.read().strip()


    async def wait_up(s):
        for _ in range(120):
            try:
                async with s.get(f"{BASE}/api/onboarding") as r:
                    if r.status in (200, 404):
                        return
            except aiohttp.ClientError:
                pass
            await asyncio.sleep(5)
        raise SystemExit("home assistant did not come up")


    async def login_owner(s):
        owner = CFG["owner"]
        flow = {"client_id": CLIENT_ID, "handler": ["homeassistant", None], "redirect_uri": CLIENT_ID}
        async with s.post(f"{BASE}/auth/login_flow", json=flow) as r:
            r.raise_for_status()
            flow_id = (await r.json())["flow_id"]
        cred = {
            "client_id": CLIENT_ID,
            "username": owner["username"],
            "password": read_secret(owner["password_file"]),
        }
        async with s.post(f"{BASE}/auth/login_flow/{flow_id}", json=cred) as r:
            r.raise_for_status()
            res = await r.json()
        if "result" not in res:
            raise SystemExit("login as owner failed")
        async with s.post(
            f"{BASE}/auth/token",
            data={"grant_type": "authorization_code", "code": res["result"], "client_id": CLIENT_ID},
        ) as r:
            r.raise_for_status()
            return (await r.json())["access_token"]


    async def main():
        async with aiohttp.ClientSession() as s:
            await wait_up(s)
            token = await login_owner(s)
            headers = {"Authorization": f"Bearer {token}"}
            form = {
                "ip_address": CFG["ip"],
                "token": read_secret(CFG["token_file"]),
                "scan_interval": 5,
                "custom_prefix": "sonnen",
            }
            async with s.post(
                f"{BASE}/api/config/config_entries/flow",
                json={"handler": "sonnenbatterie", "show_advanced_options": False},
                headers=headers,
            ) as r:
                r.raise_for_status()
                flow = await r.json()
            if flow.get("type") != "form":
                print("sonnenbatterie flow:", flow)
                return
            async with s.post(
                f"{BASE}/api/config/config_entries/flow/{flow['flow_id']}",
                json=form,
                headers=headers,
            ) as r:
                r.raise_for_status()
                result = await r.json()
            print("sonnenbatterie:", result.get("type"), result.get("reason", ""))


    asyncio.run(main())
  '';
  sonnenSetupJson = pkgs.writeText "ha-setup-sonnenbatterie.json" (
    builtins.toJSON {
      owner = {
        inherit (owner) username;
        password_file = config.age.secrets.${haSecretName owner}.path;
      };
      ip = sonnenIp;
      token_file = config.age.secrets.sonnenbatterie-token.path;
    }
  );
  owner = lib.findFirst (u: u.owner) (throw "haUsers needs one owner") haUsers;
  # Not a secret. Hostname from the existing check_consumption script; use the LAN IP if this doesn't resolve on deus.
  sonnenIp = "SB-162708.fritz.box";

  # Only paths to the password files go into the store, never the passwords.
  usersJson = pkgs.writeText "ha-users.json" (
    builtins.toJSON (
      map (u: {
        inherit (u) name username owner;
        password_file = config.age.secrets.${haSecretName u}.path;
      }) haUsers
    )
  );
in
{
  services.home-assistant = {
    enable = true;
    package = hass;
    configWritable = false;

    extraComponents = [ "default_config" ];

    customComponents = [
      stellantis-vehicles
      sonnenbatterie-integration
    ];

    config = {
      homeassistant.name = "Home";
      # HA listens on localhost only, nginx (below) is the only way in.
      http = {
        server_host = "127.0.0.1";
        use_x_forwarded_for = true;
        trusted_proxies = [
          "127.0.0.1"
          "::1"
        ];
      };
    };
  };

  # Reverse proxy in front of HA (port 80, wg0 only). HA websockets need proxyWebsockets.
  services.nginx = {
    enable = true;
    virtualHosts."ha.local.hannses.de" = {
      # VPN only: everything outside the wg0 network (and localhost) gets 403.
      extraConfig = ''
        allow 127.0.0.1;
        allow ${lib.my.subnetCIDR config.ips.ips.ips.default.deus.wg0};
        deny all;
      '';
      locations."/" = {
        proxyPass = "http://127.0.0.1:${toString port}";
        proxyWebsockets = true;
        extraConfig = ''
          # No X-Forwarded-* headers: HA rejects them (400) because it does not
          # trust this proxy. The VPN check above uses nginx's own client address.
          proxy_set_header Host $host;
        '';
      };
    };
  };

  # VPN only: HA itself is no longer reachable on 8123 from any interface.
  networking.firewall.interfaces.wg0.allowedTCPPorts = [ 80 ];

  # One agenix secret per user (see secrets/secrets.nix), holding only the password.
  age.secrets =
    lib.listToAttrs (
      map (u: lib.nameValuePair (haSecretName u) { file = ../../secrets + "/${haSecretName u}.age"; }) haUsers
    )
    // {
      # sonnenBatterie API token (IP is not secret, see sonnenIp below)
      sonnenbatterie-token.file = ../../secrets + "/sonnenbatterie-token.age";
    };

  systemd.services.ha-create-users = {
    description = "Create Home Assistant owner and users from agenix";
    after = [ "home-assistant.service" ];
    requires = [ "home-assistant.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      TimeoutStartSec = "5min";
      ExecStart = "${createUsersPython}/bin/python ${createUsersScript} ${usersJson}";
    };
  };

  systemd.services.ha-setup-sonnenbatterie = {
    description = "Configure the sonnenBatterie integration in Home Assistant from agenix";
    after = [ "ha-create-users.service" ];
    requires = [ "ha-create-users.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      TimeoutStartSec = "5min";
      ExecStart = "${createUsersPython}/bin/python ${sonnenSetupScript} ${sonnenSetupJson}";
    };
  };
}
