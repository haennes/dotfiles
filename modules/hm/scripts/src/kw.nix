{ lib, pkgs, ... }:
''
  ${lib.getExe' pkgs.coreutils "date"} +%V
''
