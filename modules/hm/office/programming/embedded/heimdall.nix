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
  options.my.office.programming.embedded.heimdall.enable =
    mkEnableOption "Heimdall Samsung firmware flashing tool"
    // {
      default = config.my.office.programming.embedded.enable;
    };
  config = mkIf config.my.office.programming.embedded.heimdall.enable {
    home.packages = with pkgs; [ heimdall ];
  };
}
