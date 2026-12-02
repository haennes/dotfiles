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
  options.my.office.scan.enable = mkEnableOption "scan" // {
    default = config.my.office.enable;
  };
  config = mkIf config.my.office.scan.enable {
    home.packages = with pkgs; [
      # test suite is broken/flaky on all branches (analyse IndexError, tesseract
      # assertions, sane segfault), 2026-11
      (scantpaper.overridePythonAttrs { doCheck = false; })
    ];
  };
}
