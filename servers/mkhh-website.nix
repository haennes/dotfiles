# runs mkhh-website, pons proxies to it (pons local primary, deus backup)
{
  dotfilesRoot,
  config,
  inputs,
  pkgs,
  ...
}:
let
  port = config.ports.ports.curr_ports.mkhh-website;
in
{
  # only reachable via wireguard (pons proxies to it)
  networking.firewall.interfaces.wg0.allowedTCPPorts = [ port ];

  age.secrets."envffile-mkhh-website".file = (dotfilesRoot + "/secrets/envffile-mkhh-website.age");
  systemd.services.mkhh-website = {
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];

    serviceConfig =
      let
        mkhh-website = inputs.mkhh-website.packages."x86_64-linux".default;
      in
      {
        ExecStart = "${pkgs.nodejs}/bin/node ${mkhh-website}/share/server/server.mjs";
        EnvironmentFile = "${config.age.secrets."envffile-mkhh-website".path}";

        Restart = "always";
        Environment = [
          "PORT=${toString port}"
          "pm_id=1"
        ];
      };
  };
}
