{
  inputs,
  pkgs,
  system,
  ...
}:
let
  gitHooks = inputs.self.checks.${system}.git-hooks;
in
pkgs.mkShell {
  packages = [
    inputs.colmena.packages.${system}.colmena
  ]
  ++ gitHooks.enabledPackages;

  inherit (gitHooks) shellHook;
}
