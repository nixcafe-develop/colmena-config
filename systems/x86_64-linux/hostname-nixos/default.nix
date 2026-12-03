{ lib, ... }:
{
  # Generate with `nixos-generate-config --show-hardware-config > hardware.nix`
  # imports = [ ./hardware.nix ];

  # Placeholder root filesystem. Remove once ./hardware.nix is imported.
  fileSystems."/" = lib.mkDefault {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  cattery = {
    room.desktop.dev.enable = true;

    # Enable KDE Plasma desktop
    desktop.plasma.enable = true;
  };

  # https://search.nixos.org/options?query=system.stateVersion&show=system.stateVersion
  system.stateVersion = "25.11";
}
