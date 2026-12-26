# nixdots — ThinkPad T480

Personal NixOS configuration for a Libreboot T480. The desktop uses Niri,
Noctalia and Kitty, with dark themes, keyboard navigation and 125% default display scaling.
It uses Noctalia Greeter with greetd for login and Home Manager for user settings.

## Where do I make changes?

| I want to… | File | Setting or section |
| --- | --- | --- |
| Install software for my user | [`user.nix`](modules/features/user.nix) | `home.packages` |
| Install a desktop application | [`desktop/niri.nix`](modules/features/desktop/niri.nix) | `environment.systemPackages`, `programs` |
| Install a system-wide CLI tool | [`base.nix`](modules/features/base.nix) | `environment.systemPackages` |
| Change default apps (browser, PDF, images, etc.) | [`desktop/niri.nix`](modules/features/desktop/niri.nix) | `xdg.mime.defaultApplications` |
| Configure Kitty, Ranger or Zathura | [`user.nix`](modules/features/user.nix) | `programs.kitty`, `programs.ranger`, `programs.zathura` |
| Configure the optional fallback bar | [`user.nix`](modules/features/user.nix) | `programs.waybar` |
| Change my account or user groups | [`user.nix`](modules/features/user.nix) | `users.users`, `home-manager.users` |
| Add or change a keyboard shortcut | [`user.nix`](modules/features/user.nix) | `programs.niri.settings.binds` |
| Change keyboard layout or swap Ctrl/Caps Lock | [`base.nix`](modules/features/base.nix) | `services.xserver.xkb` |
| Change dark themes for GTK and Qt | [`user.nix`](modules/features/user.nix) | `gtk`, `qt` |
| Change scaling, cursor or focus ring | [`accessibility.nix`](modules/features/accessibility.nix) | `t480.visualAccessibility` defaults |
| Customize the bar, widgets or shell | [`shell/noctalia.nix`](modules/features/shell/noctalia.nix) | Noctalia settings |
| Customize the login screen | [`display/greeter.nix`](modules/features/display/greeter.nix) | Noctalia Greeter settings |
| Change the wallpaper | [Wallpaper settings](docs/FLAKE_MAINTENANCE.md#change-wallpapers) | Noctalia GUI, `t480.desktopWallpaper`, `t480.loginWallpaper` |
| Configure sound or a USB DAC | [`base.nix`](modules/features/base.nix) | `services.pipewire` |
| Configure MPD, MPC or RMPC | [`music.nix`](modules/features/music.nix) | `services.mpd`, `programs.rmpc` |
| Configure networking, timezone or locale | [`base.nix`](modules/features/base.nix) | `networking`, `time`, `i18n` |
| Configure firewall and security | [`security.nix`](modules/features/security.nix) | nftables, firewall |
| Configure the VPN client | [`vpn.nix`](modules/features/vpn.nix) | `programs.throne` |
| Configure snapshots and retention | [`snapper.nix`](modules/features/snapper.nix) | `services.snapper` |
| Configure battery, Bluetooth or power | [`laptop.nix`](modules/features/laptop.nix) | TLP, thermald, hardware, zram |
| Configure Neovim, plugins or LSP | [`editors/nixvim.nix`](modules/features/editors/nixvim.nix) | `programs.nixvim`, `plugins`, `lsp`, `keymaps` |
| Enable a feature or a host-specific service | [`t480/configuration.nix`](modules/hosts/t480/configuration.nix) | `imports`, NixOS options |
| Change disk layout | [`t480/disko.nix`](modules/hosts/t480/disko.nix) | Disko partitions and Btrfs subvolumes |
| Change boot configuration | [`boot/libreboot.nix`](modules/features/boot/libreboot.nix) | GRUB |
| Update dependencies | [`flake.nix`](flake.nix), [`flake.lock`](flake.lock) | Input versions, `nix flake update` |
| Add a validation check | [`checks.nix`](modules/flake/checks.nix) | `checks` |

### Example — install software for my user

To install `jq`, open [`modules/features/user.nix`](modules/features/user.nix)
and add `jq` to the existing `home.packages` list inside `home-manager.users.${username}`.

```nix
home.packages = with pkgs; [
  git
  htop
  jq
];
```

Keep the existing packages when editing the list. Desktop applications such as
Firefox and Obsidian already live in `desktop/niri.nix`. Applications with a
dedicated module (Kitty, Nixvim, Throne) are configured in their respective sections.

### How the flake fits together

- [`flake.nix`](flake.nix) loads `modules/` through flake-parts and import-tree.
- [`modules/features/`](modules/features/) contains reusable feature modules.
- [`modules/hosts/t480/default.nix`](modules/hosts/t480/default.nix) exposes the `t480` system, and `configuration.nix` selects the features it uses.
- To add a feature, create a module under `modules/features/`, expose it as `flake.nixosModules.<name>` and import `self.nixosModules.<name>` in the host configuration.
- Home Manager manages the user's packages and configuration files. Edit the Nix source for persistent changes to generated files under `~/.config`.

### Declarative configuration

- Prefer native NixOS and Home Manager options for packages, services, and settings.
- Noctalia 5.4.1 and Noctalia Greeter 1.7.0 use cached packages from the `nixpkgs-noctalia` pin, with their matching upstream Nix modules.
- Niri-flake generates and validates KDL from `programs.niri.settings` using the existing Nixpkgs Niri package. Noctalia and its greeter generate TOML from Nix settings.
- Native greeter appearance synchronization shares the desktop wallpaper. The optional Waybar fallback uses CSS; MPD and GRUB use their native configuration syntax where the pinned modules require it.
- Systemd tmpfiles creates the music directory. The live installer and validation checks use shell scripts for their operational tasks.
- User data, VPN credentials, device identities, and application preferences changed through their GUIs can remain local. Noctalia's local GUI overrides can take precedence over its declarative defaults.

## Installed applications

- Web and notes — Firefox, Chromium, Obsidian.
- Files and downloads — Thunar, Ranger (Kitty image previews), Transmission.
- Reading and media — Zathura (PDF), imv (images), MPV (video), RMPC (music).
- Terminal and development — Kitty, Neovim with Nixvim.
- Networking — Throne VPN.

## Apply changes on the T480

Commit and push changes from the editing machine. On the laptop, review the
working tree and preserve its generated hardware and disk files before pulling.

```bash
cd ~/nixdots
git status --short
git pull --ff-only origin main
nix flake check --no-build
sudo nixos-rebuild switch --flake .#t480
```

For shortcut changes, run `nix build .#checks.x86_64-linux.niri-config`.
For login settings, run `nix build .#checks.x86_64-linux.greeter-config`.
For a full validation, run `nix flake check`. For changes to boot, storage or
other core system settings, build first with `sudo nixos-rebuild build --flake .#t480`.
Stop if any command fails. Stage any new flake source files before building.
Keep both `stateVersion` values at 26.05.

To roll back the active system generation, use `sudo nixos-rebuild switch --rollback`.
For recovery of personal files, use `sudo snapper -c home list` and the
[snapshot recovery instructions](docs/FLAKE_MAINTENANCE.md#recover-user-files-with-snapper).

## Everyday shortcuts

| Shortcut | Action |
| --- | --- |
| `Super+S` | Software launcher |
| `Super+T` | Kitty terminal |
| `Super+F` | Thunar file manager |
| `Super+B` | Firefox |
| `Super+M` | RMPC music player |
| `Super+N` | Obsidian |
| `Super+L` | Lock screen |
| `Super+Shift+S` | Control center |
| `Super+Ctrl+-` / `Super+Ctrl+0` / `Super+Ctrl+=` | Display scale 100% / default 125% / 150% |
| `Super+Alt+H/J/K/L` or `Super+Arrow keys` | Focus windows |
| `Super+1` … `9` | Switch workspace |
| `Super+Shift+F` | Fullscreen |
| `Super+Shift+/` | Show shortcut help |
| `Alt+Shift` | Switch US/RU keyboard layout |

Kitty font size changes with `Ctrl+Shift+=` and `Ctrl+Shift+-`.
`Ctrl+Shift+Backspace` resets it. Use `wev` to inspect key symbols when adding shortcuts.

### Neovim

Plugins, language servers, Tree-sitter parsers, formatters and linters are managed
by [Nixvim](https://nix-community.github.io/nixvim/26.05/). Edit
[`editors/nixvim.nix`](modules/features/editors/nixvim.nix) and rebuild to change them.
Space is the leader key.

| Shortcut | Action |
| --- | --- |
| `Space e` | File explorer |
| `Space Space` or `Space f f` | Find files |
| `Space s g` | Search text |
| `Space f b` | Find open buffers |
| `Space g g` | LazyGit |
| `Space c f` | Format current file |
| `Space c r` | Rename symbol |
| `Space c a` | Code actions |
| `Space x x` | Diagnostics |
| `gd` / `gr` / `K` | Definition / references / documentation |

Run `nvim` after rebuilding. Press Space and wait briefly to see available
shortcuts in Which-key. Run `:checkhealth` to inspect the editor setup.

## Roadmap

### Configured

- [x] Libreboot boot, unencrypted Btrfs installation and NixOS generations.
- [x] Consistent accessibility settings, dark GTK/Qt themes and display-scale shortcuts.
- [x] Everyday applications, lightweight viewers, Kitty and Ranger image previews.
- [x] Local music playback with MPD/RMPC and PipeWire.
- [x] Hourly home snapshots with Snapper.
- [x] nftables firewall and Throne VPN with TUN support.
- [x] Mnemonic Niri shortcuts and configuration checks.
- [x] Declarative Neovim with Nixvim, Nix/Lua LSP and keyboard-friendly tooling.
- [x] Native Nix configuration for Niri and Noctalia Greeter with built-in wallpaper synchronization.

### Next / pending verification

- [ ] Check the latest configuration, shortcuts and scaling on the T480.
- [ ] Verify Noctalia Greeter login, logout, wallpaper sync and keyboard navigation on the laptop.
- [ ] Verify Neovim startup, shortcuts, LSP and formatting on the laptop.
- [ ] Test Snapper recovery, USB DAC playback and VPN connectivity on the laptop.
- [ ] Continue security hardening (listening services, AppArmor and automatic screen lock).
- [ ] Establish a regular, reviewed flake input update routine.

### Later

- [ ] Rebuild and flash Libreboot (`26.01rev1` currently installed), with a backup of the existing ROM first.
  - Swap Fn and left Ctrl (`CONFIG_H8_FN_CTRL_SWAP=y`).
  - Check key events first: physical Fn and left Ctrl currently appear to act as duplicate keys on the T480.
  - Lower the boot framebuffer resolution for readability (try 800×600 or 1024×576).
- [ ] Revisit disk encryption and plan the migration.
- [ ] Add independent backups when separate storage is available.

Update this README when a feature moves, a shortcut changes or a roadmap item is completed.

## Installation and maintenance

The `main` branch targets the unencrypted T480 installation (ext4 `/boot`,
Btrfs `@`, `@home`, `@nix`). The earlier encrypted layout is on `encrypted`.
Use the matching branch for your installed disk layout.

- [Fresh T480 installation](docs/T480_INSTALL.md) — live USB, Disko and Libreboot.
- [Maintenance guide](docs/FLAKE_MAINTENANCE.md) — updates, wallpaper, music, security and recovery.

The [live installer](scripts/live-install-t480.sh) formats the selected disk.
For normal system updates, use the rebuild commands above. Keep the laptop's
generated `_disk-device.nix` and `_hardware-configuration.nix` files in
`modules/hosts/t480/` safe when pulling changes. Their underscore prefix keeps
them outside import-tree's automatic module discovery.
