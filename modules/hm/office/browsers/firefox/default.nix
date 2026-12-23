{
  lib,
  pkgs,
  inputs,
  config,
  scripts,
  ...
}@hm_inputs:
let
  inherit (lib) optional mkEnableOption mkIf;
  addons = pkgs.nur.repos.rycee.firefox-addons;
  settings = import ./settings.nix hm_inputs;
  search = {
    force = true;
    default = "ecosia";
    inherit (config.my.office.browsers.search) engines;
  };
in
{
  options.my.office.browsers.firefox =  {
    enable = mkEnableOption "firefox" // {
      default = config.my.office.browsers.enable;
    };
    autostart = {
      enable = mkEnableOption "firefox autostart" // {
        default = true;
      };
    };
  };
  config = mkIf config.my.office.browsers.firefox.enable {
    programs.firefox = {
      enable = true;
      profiles = rec {
        default = {
          isDefault = true;
          extensions.packages = with addons; [
            # keep-sorted start sticky_comments=no block=yes
            clearurls
            darkreader
            floccus
            ipfs-companion
            no-pdf-download
            passbolt
            tridactyl
            ublock-origin
            zotero-connector
            # keep-sorted end
          ];
          settings = settings.default;
          inherit search;
        };
        oth = default // {
          isDefault = false;
          id = 1;
        };
      };
    };
    # opens links on the current workspace; see scripts/src_nu/firefox-current-workspace.nix
    xdg.desktopEntries.firefox-current-workspace = {
      name = "Firefox (current workspace)";
      exec = "${scripts.firefox-current-workspace} %U";
      mimeType = [
        "text/html"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
      ];
      noDisplay = true;
    };
    my.office.browsers.specialWorkspace.autostart.autostart = (
      mkIf config.my.office.browsers.firefox.autostart.enable [ config.programs.firefox.package ]
    );
  };
}
