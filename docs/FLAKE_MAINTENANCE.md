# Maintaining the T480 flake

This guide explains where to make changes and how to apply them after installing
the **unencrypted `main` configuration**. For a fresh install, use
[T480_INSTALL.md](T480_INSTALL.md). The earlier encrypted installation uses a
different disk layout: do not switch it to `main` with `nixos-rebuild`.

## How the configuration fits together

`flake.nix` declares the inputs. `flake.lock` pins their exact versions, so a
normal rebuild does not automatically upgrade them. Flake-parts loads `modules/`
using import-tree. `modules/hosts/t480/default.nix` exposes the `t480` system;
`modules/hosts/t480/configuration.nix` selects its hardware and feature modules.
The host can override options defined by the selected modules.

Files beginning with `_` are ignored by import-tree, but are explicitly imported
by other modules. The installer generates `_disk-device.nix` and
`_hardware-configuration.nix` for the actual laptop. Keep these files when
pulling changes; review and commit them after installation. Do not copy the
repository's placeholder values over the installed machine's generated values.

## Where to make changes

| Change | File or location |
| --- | --- |
| Input versions and cache | `flake.nix` and `flake.lock` |
| Hostname and selected features | `modules/hosts/t480/configuration.nix` |
| Disk layout and subvolumes | `modules/hosts/t480/disko.nix` |
| Home directory snapshots and retention | `modules/features/snapper.nix` |
| Time zone, locale, system packages, keyboard, networking, audio | `modules/features/base.nix` |
| Firewall and system security | `modules/features/security.nix` |
| VPN and proxy client | `modules/features/vpn.nix` |
| Music library, MPD, MPC and RMPC | `modules/features/music.nix` |
| TLP, Bluetooth, firmware, zram | `modules/features/laptop.nix` |
| Niri keyboard shortcuts, layout and terminal settings | `modules/features/user.nix` |
| GTK and Qt application themes | `modules/features/user.nix` |
| Niri system integration and desktop packages | `modules/features/desktop/niri.nix` |
| Noctalia settings and battery widgets | `modules/features/shell/noctalia.nix` |
| Login screen settings | `modules/features/display/greeter.nix` |
| Shared display, text, cursor and login scaling | `modules/features/accessibility.nix` |
| Nixvim configuration, plugins and language tooling | `modules/features/editors/nixvim.nix` |
| Libreboot GRUB configuration | `modules/features/boot/libreboot.nix` |
| Installer and its tests | `scripts/live-install-t480.sh` and `tests/installer.sh` |

Home Manager settings in the feature modules manage user files. Editing a
generated file under `~/.config` directly may be overwritten by a rebuild;
change its Nix source instead. Noctalia's GUI can also be used for settings
that are not enforced by this configuration.

## Common changes

### Add a package

In `modules/features/base.nix`, add a package name to the existing
`environment.systemPackages = with pkgs; [ ... ];` list, for example:

```nix
environment.systemPackages = with pkgs; [
  curl
  git
  tree
];
```

Keep the other existing entries: this is an excerpt, not a replacement list.
Desktop-specific packages can instead go in the list in `desktop/niri.nix`.

### Firewall

The built-in NixOS firewall uses nftables for IPv4 and IPv6. TCP and UDP
port exceptions can be configured in `modules/features/security.nix`.
The lists start empty; individual NixOS service modules may also add their
own exceptions. Established connections and normal outgoing traffic remain
allowed, so browsing and ordinary network access work on public Wi-Fi as well
as at home.

After rebuilding, inspect the active rules and listening sockets:

```bash
sudo nft list ruleset
sudo ss -lntup
```

### VPN and proxy client

Throne is installed through the NixOS `programs.throne` module with TUN
support. Launch Throne from the application menu or run `Throne` in Kitty.
Import your provider's standard subscription or individual proxy profile
in the application, select a server, and enable TUN mode for system-wide
routing under Niri. The NixOS module grants the core the capabilities
needed for TUN mode. Keep subscription URLs and credentials in the
application's local configuration.

Check connectivity and DNS routing with the chosen profile on the T480.
Happ-specific encrypted subscriptions may require a compatible link from
your provider. See the [Throne documentation](https://throneproj.github.io/).

### Change sizes

Override shared options inside `flake.nixosModules.t480Configuration` in
`modules/hosts/t480/configuration.nix`, alongside `networking.hostName`:

```nix
t480.visualAccessibility = {
  outputScale = 1.5;
  cursorTheme = "Adwaita";
  cursorSize = 72;
  loginScale = 1.5;
};
```

The available options and defaults are in `accessibility.nix`. Kitty terminal
font settings live in `user.nix`. Use `Ctrl+Shift+=` and `Ctrl+Shift+-` to
increase or decrease terminal text size, or `Ctrl+Shift+Backspace` to reset it.

### Application appearance

GTK applications (including Blueman) use Adwaita Dark. GTK4 and libadwaita
applications follow the desktop dark-mode preference. Qt5 and Qt6 applications
use the Adwaita Dark widget style and GTK3 platform integration. Home Manager
manages these defaults in `user.nix`. Log out and back in after rebuilding
to pick up the Qt session settings.

### Change wallpapers

Choose the desktop wallpaper through Noctalia. The greeter starts with the
declared desktop image on its first boot. Native Noctalia appearance sync
updates the login screen from the desktop session when the wallpaper changes.

To declare a different initial wallpaper or a separate login wallpaper, place an
image in the repository and set the desired host option in
`modules/hosts/t480/configuration.nix`, adjusting the paths:

```nix
t480.desktopWallpaper = ./desktop-wallpaper.png;
t480.loginWallpaper = ./login-wallpaper.png;
```

Leave `t480.loginWallpaper` unset (or set it to `null`) to follow desktop selections.
The upstream greeter module authorizes the active local user for its constrained
appearance-only synchronization command. With a separate login wallpaper,
automatic sync and this authorization are disabled.
To trigger a sync in a desktop session, run `noctalia msg greeter-sync`.
Noctalia remembers GUI selections across rebuilds. Stage repository images with
Git before building. Declarative images are stored in the publicly readable Nix
store, and synchronized images are visible on the login screen.

### Play local music and use a USB DAC

MPD starts as a user service and listens on `127.0.0.1:6600`. Put music in
`~/Music`; the library is updated as files change. Run the following to
initially scan the library and open the terminal player:

```bash
mpc update --wait
rmpc
```

`Super+M` also opens RMPC in Kitty, which supports album covers natively.
RMPC can obtain cover art from embedded metadata or a `cover.jpg`,
`cover.png`, or `cover.webp` alongside the music files.
MPC commands such as `mpc status`, `mpc toggle`,
`mpc next` and `mpc prev` control the same player. The MPD MPRIS bridge enables
the existing desktop media controls.

Connect the USB DAC (such as the SnowSky Melody) and select it through
Noctalia's audio output controls, or list the available devices in a terminal:

```bash
wpctl status
```

Find the DAC under Audio Sinks. For example, if it has ID 42:

```bash
wpctl set-default 42
```

Use the actual ID from `wpctl status` and start at a comfortable listening
volume. MPD follows the PipeWire audio routing; this supports shared playback
with desktop applications. Exclusive bit-perfect ALSA playback would require
a separate output configuration for the actual DAC.

Check the user services if playback is unavailable:

```bash
systemctl --user status mpd mpd-mpris
mpc outputs
```

### Change shortcuts and keyboard layouts

| Shortcut | Action |
| --- | --- |
| `Super+S` | Software launcher |
| `Super+T` | Kitty terminal |
| `Super+F` | Thunar file manager |
| `Super+B` | Firefox browser |
| `Super+M` | RMPC music player |
| `Super+N` | Obsidian notes |
| `Super+L` | Lock screen |
| `Super+Shift+S` | Noctalia control center |
| `Super+Ctrl+-` | Display scale 100% |
| `Super+Ctrl+0` | Restore default display scale (125%) |
| `Super+Ctrl+=` | Display scale 150% |
| `Super+Alt+H/J/K/L` | Focus windows using Vim-style keys |
| `Super+Arrow keys` | Focus windows using arrows |
| `Super+Shift+/` | Show shortcut help |

The software launcher also responds to `Super+Space` and `Super+D`.
Launcher, lock and toggle shortcuts activate once per key press.

Edit `programs.niri.settings.binds` in `modules/features/user.nix`. Keyboard layouts and
XKB options are shared by Niri, Noctalia Greeter and the console through
`services.xserver.xkb` in `modules/features/base.nix`. The `ctrl:swapcaps`
option swaps left Ctrl and Caps Lock. Use `wev` in Niri to inspect keys.

For Fn and left Ctrl, the ThinkPad embedded controller handles the swap.
Coreboot supports the build-time option `CONFIG_H8_FN_CTRL_SWAP=y` when no
runtime setting is available. The exact method depends on the installed
Libreboot version and payload. Check `cat /sys/class/dmi/id/bios_version`
and the firmware setup before considering a custom firmware build. See
[coreboot's option](https://github.com/coreboot/coreboot/blob/main/src/ec/lenovo/h8/Kconfig)
and the [Libreboot T480 guide](https://libreboot.org/docs/install/t480.html).
If the firmware swap is enabled as well, the physical Caps Lock key sends
Ctrl in Linux, the physical Fn key acts as Caps Lock, and the original
left Ctrl key performs the Fn function.

### Change storage or boot

Treat `disko.nix`, `_disk-device.nix`, and the Libreboot module as boot-critical.
**Changing Disko configuration does not migrate or reformat existing disks on a
normal rebuild.** Do not run the live installer to apply updates: it erases the
selected disk. Plan and back up any disk migration separately, and test boot
changes with recovery media available. The current `/boot` is a separate ext4
filesystem read by Libreboot's GRUB payload; this is not an EFI setup.

### Recover user files with Snapper

The `home` Snapper configuration takes read-only snapshots of the existing
Btrfs `/home` subvolume. They include personal files and hidden application
data on that subvolume. Snapper stores them at `/home/.snapshots` on the same
SSD, with root-only access; a disk failure or reinstall that formats the disk
can destroy every copy. Nested subvolumes are excluded by Btrfs.

Snapshots are taken hourly while the laptop is running, with a catch-up run
after a missed timer. Cleanup runs hourly and keeps up to 12 hourly, 7 daily,
4 weekly and 3 monthly timeline snapshots. Manual snapshots using the number
cleanup algorithm have their own retention of up to 5 ordinary and 2 important
snapshots. Snapper can shorten retention when free space falls below 15%; this
is a cleanup target, not a guaranteed disk-space reservation.

After rebuilding, create a first snapshot and verify both timers:

```bash
findmnt /home
sudo btrfs subvolume show /home/.snapshots
sudo snapper -c home create --cleanup-algorithm number --description "Initial home snapshot"
sudo snapper -c home list
systemctl list-timers 'snapper-*'
```

Before a major change to personal files, make a manual snapshot:

```bash
sudo snapper -c home create --cleanup-algorithm number --description "Before changes"
```

To recover a file, find the snapshot number with `sudo snapper -c home list`.
For example, copy a document from snapshot 42 into a new filename (replace
the paths and number with the ones for your file):

```bash
sudo cp -a --no-clobber /home/.snapshots/42/snapshot/user/Documents/report.md ~/Documents/report.recovered.md
```

Check the recovered copy before replacing the current file. Monitor shared
disk space with `sudo btrfs filesystem usage /home`. Use NixOS generations
for system configuration rollback and Snapper for recovery of user files.

## Apply a change on the installed laptop

Work in the installed repository, preserving its generated machine-specific
files. Inspect changes before rebuilding:

```bash
cd ~/nixdots
git status --short
git diff
```

If you created a new file used by the flake, stage it with `git add <file>`;
Git-based flakes do not include untracked files. On Windows, commit and push
your reviewed changes first. On the laptop, make sure local generated files are
committed or otherwise safely preserved before pulling:

```bash
git pull --ff-only origin main
nix flake check --no-build
sudo nixos-rebuild build --flake .#t480
sudo nixos-rebuild switch --flake .#t480
```

`build` checks the system build without activating it. `switch` activates the
new generation; some desktop changes need a logout or reboot. If a command
fails, stop and inspect the error instead of continuing. First confirm that the
installed machine really uses this unencrypted layout. Do not use this sequence
to convert the old encrypted installation.

## Update dependencies deliberately

Updating `flake.lock` is separate from changing configuration. On a Linux Nix
machine, after reviewing the working tree:

```bash
nix flake update
git diff -- flake.lock
nix flake check
nix build .#nixosConfigurations.t480.config.system.build.toplevel --no-link
```

Review, commit, and push the lock-file changes before pulling and rebuilding
on the laptop. Updates may require configuration adjustments or downloads; a
successful build does not prove that the physical laptop or Libreboot will boot.
Keep `system.stateVersion` and `home.stateVersion` unchanged unless you have
read the relevant migration instructions; they are not package versions.

## Recovery and verification

NixOS retains previous system generations, subject to garbage collection. If a
new generation fails to boot, select an older one in the NixOS GRUB menu if it
is available. From a working system, `sudo nixos-rebuild switch --rollback`
can activate the previous generation. Rollback does not restore deleted files,
undo disk formatting, or necessarily undo application data migrations.

After substantial changes, check login, Wi-Fi, sound, brightness, suspend and
battery reporting on the actual laptop. For the two batteries, compare Noctalia
with `ls /sys/class/power_supply` and `sudo tlp-stat -b`. Keep a tested live USB
and backups available, especially before changing boot or storage settings.
