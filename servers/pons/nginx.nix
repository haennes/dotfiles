{
  lib,
  config,
  inputs,
  pkgs,
  ...
}:
let
  ports = config.ports.ports.ports;
  ips = config.ips.ips.ips.default;
  create_redirect =
    { sources, target }:
    lib.my.recursiveMerge (
      map (source: {
        services.nginx.virtualHosts.${source} = {
          http2 = false;
          enableACME = true;
          forceSSL = true;
          globalRedirect = target;
        };
        security.acme.certs.${source}.inheritDefaults = true;
      }) sources
    );
  create_simple_proxy_with_domain =
    {
      fqdn,
      target_ip,
      custom_settings ? { },
      custom_locations ? { },
      target_port ? null,
      https ? false,
      local ? false,
      set_header ? false,
    }:
    let
      target_port_str = (if target_port == null then "" else ":${builtins.toString target_port}");
      https_str = (if https then "s" else "");
      _custom_settings = {
        extraConfig = lib.optionalString set_header "proxy_set_header Host ${target_ip};";
      }
      // custom_settings;
    in
    (
      {
        services.nginx.virtualHosts."${fqdn}" = {
          enableACME = !local;
          forceSSL = !local;
          listenAddresses = lib.mkIf local [ ips.pons.wg0 ];
          http2 = false;
          locations = {
            "/" = {
              proxyPass = "http${https_str}://${target_ip}${target_port_str}";
              proxyWebsockets = true; # needed if you need to use WebSocket
              extraConfig = lib.optionalString set_header "proxy_set_header Host ${target_ip};";
            }
            // (
              if set_header then
                {
                  recommendedProxySettings = false;
                }
              else
                { }
            );
          }
          // custom_locations;
        }
        // _custom_settings;
      }
      // (
        if (!local) then
          {
            security.acme.certs.${fqdn}.inheritDefaults = true;
          }
        else
          { }
      )
    );
  # upstream ${name} over backends + vhosts for all fqdns + ha{n}.${ha_domain} per backend (1-indexed)
  # location: extra attrs merged into every "/" location (proxyPass is set by this function)
  create_ha =
    {
      name,
      fqdns,
      backends, # [ { ip, port, backup ? false } ]
      ha_domain ? builtins.head fqdns,
      location ? { },
    }:
    let
      proxy =
        fqdn: target:
        create_simple_proxy_with_domain {
          inherit fqdn;
          target_ip = target;
          custom_locations."/" = {
            proxyPass = "http://${target}";
            proxyWebsockets = true;
          }
          // location;
        };
      addr = b: "${b.ip}:${toString b.port}";
    in
    lib.my.recursiveMerge (
      [
        {
          services.nginx.upstreams.${name}.servers = lib.listToAttrs (
            map (
              b:
              lib.nameValuePair (addr b) (
                if b.backup or false then
                  { backup = true; }
                else
                  {
                    fail_timeout = "3s";
                    max_fails = 1;
                  }
              )
            ) backends
          );
        }
      ]
      ++ map (fqdn: proxy fqdn name) fqdns
      ++ lib.imap1 (i: b: proxy "ha${toString i}.${ha_domain}" (addr b)) backends
    );
in
{
  imports = [ ../mkhh-website.nix ];

  networking.firewall = {
    allowedTCPPorts = [
      80
      443
      ports.vertumnus.sshd
    ];
  };
}
// lib.my.recursiveMerge [
  {
    services.nginx = {
      enable = true;
      recommendedProxySettings = true;
      recommendedTlsSettings = true;
      streamConfig =
        let
          port = toString ports.vertumnus.sshd;
        in
        ''
          upstream ssh-gitea {
              server ${ips.vertumnus.wg0}:${port};
          }

          server {
              listen ${port};
              proxy_pass ssh-gitea;
          }
        '';
      upstreams = {
        tabula = {
          servers = {
            "${ips.tabula_1.wg0}:${toString ports.tabula_1.web}" = { };
            #"${ips.tabula_2.wg0}:${toString ports.tabula_2.web}" = { };
            "${ips.tabula_3.wg0}:${toString ports.tabula_3.web}" = { };
          };
        };
      };

      virtualHosts."fsim-ev.de" = {
        forceSSL = true;
        enableACME = true;
        serverAliases = ["www.fsim-ev.de"];
        locations."/".root = inputs.fsimwebsite.packages.x86_64-linux.default;
        locations."/lernmaterial".return = "301 https://cloud.fsim-ev.de";
      };
    };
  }
  (create_simple_proxy_with_domain {
    fqdn = "hannses.de";
    target_ip = "tabula";
    #target_ip = "${ips.tabula_3.wg0}
    #target_port = ports.tabula_3.web;
  })
  (create_simple_proxy_with_domain {
    fqdn = "borbitter.eu";
    target_ip = "tabula";
    #target_ip = "${ips.tabula_3.wg0}
    #target_port = ports.tabula_3.web;
  })
  (create_simple_proxy_with_domain {
    fqdn = "git.hannses.de";
    target_ip = ips.vertumnus.wg0;
    target_port = ports.vertumnus.gitea.web;
    custom_settings = {
      extraConfig = "client_max_body_size 20G;"; # lfs
    };
  })
  (create_ha {
    name = "esw";
    fqdns = [
      "esw.hannses.de"
      "esw.borbitter.eu"
    ];
    backends = [
      {
        ip = ips.proserpina_1.wg0;
        port = ports.proserpina_1.esw;
        backup = true;
      }
      {
        ip = ips.proserpina_2.wg0;
        port = ports.proserpina_2.esw;
      }
    ];
  })
  (create_ha {
    name = "gesw";
    fqdns = [
      "gesw.hannses.de"
      "gesw.borbitter.eu"
    ];
    backends = [
      {
        ip = ips.proserpina_1.wg0;
        port = ports.proserpina_1.gesw;
        backup = true;
      }
      {
        ip = ips.proserpina_2.wg0;
        port = ports.proserpina_2.gesw;
      }
    ];
  })

  # (create_simple_proxy_with_domain {
  #   fqdn = "cloud.hannses.de";
  #   target_ip = ips.dea.wg0;
  #   #https = true;
  #   custom_settings = {
  #     extraConfig = "client_max_body_size ${config.nextcloud_max_size};";
  #   };
  # })

  (create_simple_proxy_with_domain {
    fqdn = "hyrda.local.hannses.de";
    target_ip = ips.dea.wg0;
    target_port = ports.dea.hydra;
    local = true;
    #https = true;
  })
  (create_simple_proxy_with_domain {
    fqdn = "nix-serve.local.hannses.de";
    target_ip = ips.dea.wg0;
    target_port = ports.dea.nix-serve;
    local = true;
    #https = true;
  })
  (create_simple_proxy_with_domain {
    fqdn = "options.hannses.de";
    target_ip = ips.dea.wg0;
    target_port = ports.dea."nuescht-options";
  })
  # (create_simple_proxy_with_domain {
  #   fqdn = "tt.hannses.de";
  #   target_ip = "svigling.bplaced.net";
  #   set_header = true;
  # })
  (create_redirect {
    sources = [
      "mkholzhausen.de"
      "www.mkholzhausen.de"
      "www.mkhh-ev.de"
    ];
    target = "mkhh-ev.de";
  })
  (create_ha {
    name = "mkhh";
    fqdns = [ "mkhh-ev.de" ];
    ha_domain = "mkhh.hannses.de";
    backends = [
      {
        ip = "127.0.0.1";
        port = ports.pons.mkhh-website;
      }
      {
        ip = ips.deus.wg0;
        port = ports.deus.mkhh-website;
        backup = true;
      }
    ];
    # keep Host = localhost as before, the upstream name would leak into it otherwise
    location = {
      recommendedProxySettings = false;
      extraConfig = "proxy_set_header Host localhost;";
    };
  })
]
