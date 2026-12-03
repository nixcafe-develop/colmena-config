# Colmena configuration template

Flake template for NixOS, nix-darwin, Home Manager, and [Colmena](https://github.com/zhaofengli/colmena) deployment. Uses [purr](https://github.com/nixcafe/purr) for directory discovery and [cattery-modules](https://github.com/nixcafe/cattery-modules) for system and user modules.

Extends [nix-config](https://github.com/nixcafe-develop/nix-config) with a `colmenaHive` output built from `nixosConfigurations` and `colmena` in the default dev shell. Part of [develop-templates](https://github.com/nixcafe/develop-templates).

## Getting started

Initialize from the flake template:

```bash
nix flake init -t "github:nixcafe/develop-templates#colmena-config" --refresh
```

Or add the registry alias once (already set on hosts using `cattery-modules`):

```bash
nix registry add beans "github:nixcafe/develop-templates"
nix flake init -t beans#colmena-config
```

Or create a repository on GitHub:

```bash
gh repo create my-colmena-config --template nixcafe-develop/colmena-config --clone
```

Enter the shell and inspect outputs:

```bash
direnv allow
# or: nix develop
nix flake show
```

## Before deploying

1. Edit `lib/host/default.nix` with your username, name, email, timezone, default login shell, and SSH authorized keys. Starship settings live in `lib/host/config/starship.toml`.
2. Generate `hardware.nix` with `nixos-generate-config --show-hardware-config > systems/<arch-format>/<name>/hardware.nix` and import `./hardware.nix` from the host's `default.nix`. Both `hostname-nixos` and `hostname-server` ship with `lib.mkDefault` placeholders for `fileSystems."/"` (and `boot.loader.grub.device` on `hostname-server`) so the flake evaluates cleanly before real hardware config is added.
3. Configure SSH targets in `colmena/colmenaHive/deployments.nix`.
4. Secrets are disabled by default in `lib/secrets/default.nix`. Point `my-secrets` in `flake.nix` at your own repository and set `enable = true` when ready.

## Colmena deployment

`colmena/colmenaHive/default.nix` maps every host in `nixosConfigurations` into a Colmena node and merges per-host `deployment` settings from `colmena/colmenaHive/deployments.nix`:

```nix
{
  hostname-server = {
    deployment = {
      targetHost = "hostname-server";
      targetPort = 22;
      targetUser = "root";
    };
  };
}
```

Deploy a single host or the full fleet from the dev shell:

```bash
colmena build --on hostname-server
colmena apply --on hostname-server
colmena apply
```

## Included hosts and homes

Systems under `systems/`:

- `x86_64-linux/hostname-nixos`: NixOS desktop with KDE Plasma and dev room.
- `x86_64-linux/hostname-server`: NixOS server with root user and IP forwarding.
- `x86_64-linux/hostname-wsl`: NixOS-WSL host using the default `nixos` user (NixOS-WSL requires a non-root `defaultUser`).
- `aarch64-darwin/hostname-mbp`: macOS host using nix-darwin.
- `x86_64-linux/{graphical,minimal,minimal-no-zfs}`: ISO installer image recipes declared with `images = [ "iso-installer" ]` in `meta.nix`. Image-only hosts appear under `images` and are omitted from `nixosConfigurations` and `colmenaHive` unless `deployable = true` is set in `meta.nix`.

Homes under `homes/<arch-format>/<user>@<host>/` are exposed as standalone `homeConfigurations` and linked into the matching host automatically.

## Adding hosts, homes, and images

Add a NixOS host by creating `systems/<arch-format>/<name>/default.nix`:

```nix
{
  imports = [ ./hardware.nix ];
  cattery.room.server.enable = true;
  system.stateVersion = "25.11";
}
```

For a nix-darwin host, create `systems/aarch64-darwin/<name>/default.nix` without `hardware.nix` and use an integer `system.stateVersion` (such as `5`). `purr` sets `networking.hostName` from the directory name. Every NixOS host in `nixosConfigurations` is automatically exposed in `colmenaHive`. Add a matching block in `colmena/colmenaHive/deployments.nix` to set SSH target options.

Add a home by creating `homes/<arch-format>/<user>@<host>/default.nix`:

```nix
{
  cattery.room.desktop.dev.enable = true;
}
```

Add an image recipe by setting `images = [ "iso-installer" ]` in `systems/<arch-format>/<name>/meta.nix` and build it with `nix build .#images.<name>.iso-installer`.

## Layout

```text
.
├── flake.nix
├── checks/git-hooks/default.nix    # nixfmt, deadnix, statix hooks
├── colmena/colmenaHive/
│   ├── default.nix                 # maps nixosConfigurations to Colmena nodes
│   └── deployments.nix             # per-host deployment targets
├── shells/default/default.nix      # dev shell with colmena and git hooks
├── systems/
│   ├── aarch64-darwin/hostname-mbp/
│   └── x86_64-linux/
│       ├── graphical/
│       ├── hostname-nixos/
│       ├── hostname-server/
│       ├── hostname-wsl/
│       ├── minimal/
│       └── minimal-no-zfs/
├── homes/
│   ├── aarch64-darwin/nixos@hostname-mbp/
│   └── x86_64-linux/
│       ├── nixos@graphical/
│       ├── nixos@hostname-nixos/
│       ├── nixos@hostname-wsl/
│       ├── nixos@minimal/
│       ├── nixos@minimal-no-zfs/
│       └── root@hostname-server/
├── modules/
│   ├── darwin/{brew,user}/
│   ├── home/{home,secrets,user}/
│   ├── nixos/user/
│   └── shared/secrets/
├── lib/
│   ├── host/
│   ├── module/
│   └── secrets/
└── statix.toml
```

## Commands

```bash
nix develop
nix flake show
nix flake check
nix fmt
pre-commit run --all-files
nix build .#images.graphical.iso-installer
colmena build --on hostname-server
colmena apply --on hostname-server
```
