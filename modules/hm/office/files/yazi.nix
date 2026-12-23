{
  inputs,
  lib,
  config,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
in
{
  options.my.office.files.yazi.enable = mkEnableOption "yazi" // {
    default = config.my.office.files.enable;
  };
  imports = [
    (inputs.nix-yazi-plugins.legacyPackages.x86_64-linux.homeManagerModules.default)
  ];
  config = mkIf config.my.office.files.yazi.enable {
    programs.yazi = {
      enable = true;
      enableZshIntegration = true;
      enableNushellIntegration = config.programs.nushell.enable;
      shellWrapperName = "yy";
      settings = {
        show-hidden = false;
        sort-dir-first = false;
        sort-sensitive = false;
        sort-by = "natural"; # Sort naturally, e.g. 1.md < 2.md < 10.md
      };
    };

    programs.yazi.yaziPlugins = {
      enable = true;
      plugins = {
        bypass.enable = true;

        smart-enter = {
          enable = true;
          open_multi = true;
        };
        git.enable = true;
        glow.enable = true;
        mime.enable = true; # extension-based mime detection; fixes .xopp not opening

        chmod.enable = true;
        full-border.enable = true;
        hide-preview.enable = true;
        starship.enable = true;
        jump-to-char = {
          enable = true;
          keys.toggle.on = [ "F" ];
        };
        whoosh = {
          #bookmarks configured in bookmarks.nix
          hotkeys = {
            jump_by_key.on = [ "g" ];
            jump_by_fzf.on = [ "ö" ];
          };
          enable = true;
        };
        open-with-cmd.enable = true;
        #max-preview.enable = true;
        smart-filter.enable = true;
        relative-motions = {
          enable = true;
          show_numbers = "relative_absolute";
          show_motion = true;
        };
        #fg.enable = true;
      };
    };
  };
}
