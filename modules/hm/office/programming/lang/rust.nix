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
  options.my.office.programming.lang.rust.enable = mkEnableOption "rust" // {
    default = config.my.office.programming.lang.enable;
  };
  config = mkIf config.my.office.programming.lang.rust.enable {
    home.packages = with pkgs; [
      rust-analyzer
      # TODO move system wide here
      # rust-bin.nightly.latest.default
      # # cargo-generate
    ];
    programs.cargo = {
      enable = true;
      # cargo itself comes from the system toolchain
      package = null;
      cargoHome = "${config.xdg.dataHome}/cargo";
      # shared build dir instead of per-project ./target
      settings.build.target-dir = "${config.xdg.cacheHome}/cargo/target";
    };
  };
}
