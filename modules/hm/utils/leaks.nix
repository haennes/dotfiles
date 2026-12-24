{
  config,
  inputs,
  lib,
  ...
}:
{
  # services.leaks-hooks: a systemd user oneshot that installs the pre-push hook
  # into the listed repos, pointing it at the leaks flake's store path
  imports = [ inputs.leaks.homeManagerModules.default ];

  config = lib.mkIf config.my.utils.enable {
    services.leaks-hooks = {
      enable = true;
      repos = [ "/home/hannses/.dotfiles" ];
    };
  };
}
