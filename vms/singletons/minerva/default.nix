{ dotfilesRoot, config, all_modules, ... }:
let
  ips = config.ips.ips.ips.default;
  dataDir = "/var/lib/anki-sync-server";
in
{

  microvm.shares = [
    {
      source = "/ankisync";
      mountPoint = "/var/lib";
      tag = "ankisync-${config.networking.hostName}";
      proto = "virtiofs";
    }
  ];

  age.secrets."ankisync/pwhannses.age".file = (dotfilesRoot + "/secrets/ankisync/pwhannses.age");

  imports = all_modules;
  is_server = true;
  is_client = false;
  is_microvm = true;

  services.wireguard-wrapper.enable = true;

  networking.firewall.interfaces.wg0.allowedTCPPorts = [ config.ports.ports.curr_ports.ankisync ];
  networking.firewall.interfaces.wg2.allowedTCPPorts = [ config.ports.ports.curr_ports.ankisync ];
  networking.hostName = "minerva";

  system.activationScripts.ensure-dirs-exist.text = ''
    mkdir -p ${dataDir}
  '';
  services.anki-sync-server = {
    enable = true;
    address = ips.minerva.wg2;
    port = config.ports.ports.curr_ports.ankisync;

    users = [
      {
        username = "hannses";
        passwordFile = config.age.secrets."ankisync/pwhannses.age".path;
      }
    ];
  };
}
