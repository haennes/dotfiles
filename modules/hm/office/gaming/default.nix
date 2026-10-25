{ lib, config, ... }:
let
  inherit (lib) mkEnableOption;
in
{
  options.my.office.gaming.enable = mkEnableOption "gaming" // {
    default = config.my.office.enable;
  };
  imports = [
    ./minecraft.nix
  ];
}
