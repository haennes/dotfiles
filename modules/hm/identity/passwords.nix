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
  options.my.identity.passwords =  {
    enable = mkEnableOption "passwords manager" // {
      default = config.my.identity.enable;
    };
    autostart = {
      enable = mkEnableOption "password manager" // {
        default = true;
      };
    };
  };
  config = mkIf config.my.identity.passwords.enable {
    programs.keepassxc = {
      enable = true;
      # read-only once declared; KeeShare is left out on purpose (would put its private key in the store)
      settings = {
        General.ConfigVersion = 2;
        Browser.Enabled = true;
        # secret service provider, used by gpg-agent's pinentry (see identity/gpg.nix)
        FdoSecrets = {
          Enabled = true;
          ConfirmAccessItem = true;
          ShowNotification = true;
        };
        GUI = {
          ApplicationTheme = "dark";
          HidePasswords = true;
          TrayIconAppearance = "monochrome-light";
        };
        PasswordGenerator = {
          Length = 30;
          SpecialChars = true;
        };
        SSHAgent.Enabled = true;
        Security = {
          LockDatabaseIdle = false;
          LockDatabaseScreenLock = false;
        };
      };
    };

    programs.firefox.profiles.default.extensions.packages =
    let
      addons = pkgs.nur.repos.rycee.firefox-addons;
    in
    mkIf config.programs.firefox.enable [ addons.keepassxc-browser ];

    my.desktop = mkIf config.my.identity.passwords.autostart.enable {
      autostart.autostart."special:passwords" = {
        tabbed = [ "${pkgs.keepassxc}/bin/keepassxc" ];
      };
      wm.common.specialWorkspaces = {
        passwords = "z";
      };
    };
  };
}
