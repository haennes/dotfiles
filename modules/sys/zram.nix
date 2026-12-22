{ lib, config, ... }:
let
  inherit (lib) mkEnableOption mkIf;
in
{
  # Compressed swap in RAM: memory spikes (e.g. parallel cargo builds) get
  # compressed and throttled instead of OOM-killed. Takes precedence over any
  # disk swap (higher priority).
  options.my.zram.enable = mkEnableOption "compressed swap in RAM (zram)" // {
    default = true;
  };
  config = mkIf config.my.zram.enable {
    zramSwap = {
      enable = true;
      algorithm = "zstd";
      memoryPercent = 50;
    };
  };
}
