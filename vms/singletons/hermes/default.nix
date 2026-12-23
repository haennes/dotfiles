{ dotfilesRoot, ... }:
{

  imports = [ (dotfilesRoot + "/modules/sys") ];

  is_server = true;
  is_client = false;
  is_microvm = true;

  networking.hostName = "hermes";
  networking.firewall = {
    allowedUDPPorts = [ 51821 ];
    allowedTCPPorts = [
      22
      80
      443
    ];
  };

  services.wireguard-wrapper.enable = true;

}
