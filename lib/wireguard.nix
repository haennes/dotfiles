{ dotfilesRoot, ... }:
{
  ageWireguardPrivDef =
    {
      hostname,
      interface ? "wg0",
      ...
    }:
    {

      secrets.${"wireguard_${hostname}_${interface}_private"} = {
        file = dotfilesRoot + "/secrets/wireguard/${hostname}/${interface}/priv.age";
        owner = "root";
        group = "root";
      };
    };
  obtainWireguardPub =
    {
      hostname,
      interface ? "wg0",
      base_folder ? "secrets/wireguard",
      ...
    }:
    {
      key = (import (dotfilesRoot + "/${base_folder}/${hostname}/${interface}/pub.nix")).key;
    };

}
