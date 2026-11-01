{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
in
{
  options.my.identity.wallet =  {
    enable = mkEnableOption "wallet manager" // {
      default = config.my.identity.enable;
    };
  };
  config = mkIf config.my.identity.wallet.enable {
    home.packages = with pkgs; [
      passes
    ];
  };
}
