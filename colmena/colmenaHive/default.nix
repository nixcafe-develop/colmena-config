{ inputs }:
let
  deployments = import ./deployments.nix;
  conf = inputs.self.nixosConfigurations;
in
# https://github.com/zhaofengli/colmena/issues/60#issuecomment-1510496861
inputs.colmena.lib.makeHive (
  {
    meta = {
      description = "NixOS fleet";
      nixpkgs = import inputs.nixpkgs { system = "x86_64-linux"; };
      # Pass a bare nixpkgs per node for its architecture. purr already injects
      # nixpkgs.config and nixpkgs.overlays in value._module.args.modules, so
      # passing value.pkgs here would apply overlays twice.
      nodeNixpkgs = builtins.mapAttrs (
        _: value:
        import inputs.nixpkgs {
          inherit (value._module.specialArgs) system;
        }
      ) conf;
      nodeSpecialArgs = builtins.mapAttrs (_: value: value._module.specialArgs) conf;
    };
  }
  // builtins.mapAttrs (name: value: {
    imports = value._module.args.modules;
    deployment = deployments.${name}.deployment or { };
  }) conf
)
