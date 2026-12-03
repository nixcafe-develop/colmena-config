{ lib, ... }:
{
  # Generate with `nixos-generate-config --show-hardware-config > hardware.nix`
  # imports = [ ./hardware.nix ];

  # Placeholder root filesystem and bootloader. Remove once ./hardware.nix is imported.
  fileSystems."/" = lib.mkDefault {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };
  boot.loader.grub.device = lib.mkDefault "nodev";

  cattery = {
    user.name = "root";
    room.server.enable = true;

    # services.vscode-server.enable = true;

    system.boot.kernel.useIpForward = true;
  };

  # networking.firewall.enable = false;

  system.stateVersion = "25.11";
}
