# NixOS Flake Configuration

Reproducible NixOS configurations for a home server, a desktop workstation, a self-hosted CI runner, and a stable service guest, managed with Nix Flakes. Home Manager configures the user environments on the server, desktop and service guest.

## Repository Structure

```
hosts/
  aigis/          # Home server
  belial/         # Gaming/productivity desktop
  ci-runner/      # Self-hosted GitHub Actions runner
  zorro/          # Stable Proxmox LXC: Matrix, wiki and reading library
  common/         # Shared users, secrets, overlays and optional infrastructure
home/
  maksym/         # Per-host Home Manager entry points
  features/       # Reusable feature modules (cli, zsh, kitty, desktop)
  common/         # Shared Home Manager settings
overlays/         # Nixpkgs overlays (custom Caddy build, stable channel access)
pkgs/             # Custom package definitions
secrets/          # SOPS-encrypted secrets (age)
tests/            # NixOS VM tests
docs/             # Documentation
.github/          # CI workflow and Aigis change-detection scripts
```

## Hosts

Aigis and belial use `nixos-unstable`; zorro and ci-runner use the existing `nixpkgs-stable` input, also exposed as the stable package overlay on aigis and belial. Each host's `system.stateVersion` is a compatibility setting, not its current NixOS release.

### aigis - Home Server

Home server with ZFS storage, self-hosted services running as native NixOS services and Podman containers, Caddy reverse proxy, WireGuard VPN, Samba file sharing, and Restic backups. Health monitored by Gatus with ntfy alerting.

### belial - Desktop Workstation

Gaming and productivity desktop with an AMD GPU, Hyprland compositor, Steam, and OBS Studio.

### ci-runner - GitHub Actions Runner

Dedicated x86_64-linux NixOS VM with separate ephemeral GitHub Actions runners for this repository and Unrolld. Disko defines its GPT/ext4 disk layout, with GRUB configured for BIOS and UEFI boot. Each runner gets a fresh workspace per job while retaining the Nix store as a build cache. KVM support enables the nested Aigis VM test. The Unrolld runner provides devenv to load the repository's development environment for formatting, builds and tests, plus access to the local Docker daemon for image builds.

This host has its own configuration and SOPS file (`secrets/ci-runner.yaml`) rather than importing `hosts/common` or Home Manager. Both runners use `github_runner_token`, decrypted using the host's SSH key; the PAT must permit runner registration for both repositories. Only the Unrolld service receives Docker socket access. Weekly garbage collection removes Nix store paths older than 14 days.

### zorro - Stable Service Guest

New unprivileged Proxmox LXC with native Synapse, PostgreSQL 17 and Kavita, plus a digest-pinned OtterWiki Podman container. It reuses Aigis's Maksym user and CLI environment. Applications stay gated until existing state is restored. Aigis, zorro and ci-runner share the common Comin module with ntfy notifications.

## Home Manager Features

Reusable modules under `home/features/` are off by default. In `home/maksym/<host>.nix`, set `features.<name>.enable = true` to opt in.

- **Aigis, Belial and Zorro:** `cli` (shell tools and Git) and `nixTools` (Nix development tools).
- **Belial only:** `claudeCode`, `hermesDesktop` (remote client), `piCodingAgent`, `ssh` (client config), `zsh` (shell and prompt), and `desktop` (Hyprland and desktop apps). The desktop module is imported only on Belial because it needs Stylix and Vicinae.

## CI and Tests

The [CI workflow](.github/workflows/ci.yml) runs on the self-hosted runner for same-repository pull requests targeting `develop`, or by manual dispatch. Fork pull requests are excluded from these jobs.

- **lint** checks Nix formatting and encryption of the production Aigis and VM-test secrets.
- **eval** evaluates all four NixOS systems and the existing standalone Home Manager configurations, runs `nix flake check --no-build`, and compares the Aigis system and VM-test derivations with the PR base.
- **aigis-vm** builds and runs the smoke test when those Aigis derivations change. Manual dispatch always runs it.

`tests/aigis` is a smoke test that boots the aigis configuration offline in a VM, with throwaway secrets and its pinned container images. It checks local Gatus endpoints and firewall access, Caddy routes, key-only SSH, and one Restic backup. Voice servers are excluded because their models download at runtime; SMART and health-monitor failures are allowed because the VM has no physical disks or ZFS pool. It checks that services start and answer, not that they work correctly.

```bash
nix build -L .#checks.x86_64-linux.aigis-vm
```

It needs KVM and about 9 GB of RAM, and the first run downloads about 3.3 GB of container images. `nix flake check` runs it too.

## Documentation

- [Installation Guide](docs/installation.md)
- [Secrets Management](docs/secrets.md)
- [WireGuard Setup](docs/wireguard.md)
- [ZFS Configuration](docs/zfs.md)
