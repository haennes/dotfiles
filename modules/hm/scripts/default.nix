{
  inputs,
  pkgs,
  lib,
  config,
  ...
}@all_inputs:
let
  theme = config.home-manager.extraSpecialArgs.theme;
  globals = config.home-manager.extraSpecialArgs.globals;
  scripts = config.home-manager.extraSpecialArgs.scripts;
  scripts_input = all_inputs // {
    inherit globals theme scripts;
  };
  importNixScript = name: value: pkgs.pkgs.writeShellScript name value;
  importNixScriptNu = name: value: pkgs.writers.writeNu name value;
  importShellScript = name: {
    "${name}" = pkgs.pkgs.writeShellScript "${name}" "${lib.readFile ./src/${name}.sh}";
  };
  hlib = inputs.haumea.lib;
in
(lib.mapAttrs (name: value: importNixScript name value) (
  hlib.load {
    src = ./src;
    loader = hlib.loaders.default;
    inputs = scripts_input;
  }
)) // (
lib.mapAttrs (name: value: importNixScriptNu name value) (
  hlib.load {
    src = ./src_nu;
    loader = hlib.loaders.default;
    inputs = scripts_input;
  }
))
# menus from the dmenu.nix library (replacing the former dmenu scripts)
// import ./menus.nix scripts_input
