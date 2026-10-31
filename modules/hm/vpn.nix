{ lib, pkgs, config, osConfig, ... }:
let
  inherit (lib) mkEnableOption mkIf;
in
{
  options.my.vpn.enable = mkEnableOption "office" // {
    default = osConfig.my.oth.enable;
  };

  config = mkIf config.my.vpn.enable {
    home.packages = with pkgs; [ eduvpn-client ];
  };
}
