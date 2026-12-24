# Ports menu (a dmenu.nix wrapper module; formerly ports_fzf): pick a local service or
# a forwarded service of an ssh host, then open it in the browser (by domain or by
# port) or copy the port (clipboard kind).
#   import ./ports.nix { pkgs; lib; sysConfig; } -> wrapper module
{
  pkgs,
  lib,
  sysConfig,
}:
{ config, ... }:
let
  inherit (lib) mapAttrs concatLines mapAttrsToList;
  inherit (lib.my) flattenAttrs;
  c = config.kinds.ops.clipboard;
  firefox = lib.getExe pkgs.firefox;
  curr_ports = sysConfig.ports.ports.curr_ports;

  # "dotted.service.name/port" lines, as before
  toLines = v: concatLines (mapAttrsToList (n: p: "${n}/${toString p}") v);
  localFile = pkgs.writeText "ports-local" (
    toLines (flattenAttrs (removeAttrs curr_ports [ "ssh" ]))
  );
  sshFiles = mapAttrs (
    h: v: pkgs.writeText "ports-ssh-${h}" (toLines (flattenAttrs v))
  ) curr_ports.ssh;

  rows = file: {
    source.cmd = "open --raw ${file} | lines | where {|l| $l != \"\" }";
  };
  # actions on the picked "name/port" line ($sel); domainSuffix is nu source
  actions = domainSuffix: {
    prompt = "action";
    entries =
      let
        parse = ''
          let parts = ($sel | split row "/")
          let port = ($parts | last)
          let domain = (($parts | first | split row "." | reverse | str join ".") + ${domainSuffix})
        '';
      in
      [
        {
          label = "open browser domain";
          run = parse + ''^${firefox} $"http://($domain).ports.localhost"'';
        }
        {
          label = "open browser port";
          run = parse + ''^${firefox} $"http://localhost:($port)"'';
        }
        {
          label = "copy port";
          run = parse + c.copy "$port";
        }
      ];
  };
in
{
  binName = "ports";
  kinds.uses = [ "clipboard" ];
  menu = {
    prompt = "ports";
    entries = [
      {
        label = "local";
        menu = {
          prompt = "local";
          bind = "sel";
          entries = [ ((rows localFile) // { menu = actions "\"\""; }) ];
        };
      }
      {
        label = "ssh";
        menu = {
          prompt = "ssh";
          bind = "host";
          entries = mapAttrsToList (host: file: {
            label = host;
            menu = {
              prompt = host;
              bind = "sel";
              entries = [ ((rows file) // { menu = actions ''$".($host).ssh"''; }) ];
            };
          }) sshFiles;
        };
      }
    ];
  };
}
