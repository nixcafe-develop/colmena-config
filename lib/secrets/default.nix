{ inputs, ... }:
{
  # Set to true and point `my-secrets` in flake.nix at your secrets repo to enable.
  enable = false;
  secretsPath = "${inputs.my-secrets}";
}
