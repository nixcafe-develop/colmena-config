{
  # NixOS-WSL requires a non-root defaultUser, so this host uses the default
  # user from lib/host/default.nix ("nixos").
  cattery = {
    room.desktop.wsl.enable = true;

    services.vscode-server.enable = true;
    system = {
      peripherals.enable = false;
      # Optional: binfmt emulation for cross-building other architectures
      boot.binfmt.enable = true;
    };
  };

  # https://search.nixos.org/options?query=system.stateVersion&show=system.stateVersion
  system.stateVersion = "25.11";
}
