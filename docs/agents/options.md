# Options and inventory

## Option surface

All NixOS feature options live in `modules/options/`. (The flake-parts `hosts`
option is separate, in `modules/tree/default.nix`.) Implementations never declare
their own options; they read `config.modules.*`.

- `modules.device`: `hasSound`, `hasBluetooth`, `hasWifi`, `hasEthernet`,
  `cpu.type` (`"intel"`/`"amd"`/null), `cpu.intel.maxPerfPct`,
  `cpu.intel.undervolt.*` (with `enable`, `p1`, `p2`), `gpu.intel.enable`,
  `gpu.nvidia.enable`, `gpu.nvidia.maxClockMHz`, `gpu.nvidia.prime.*`.
- `modules.system`: `loader.enable`, `doas.enable`, `fonts.enable`, `zram.enable`.
- `modules.system.services`: `power-profiles-daemon` (with `enable` and
  `profile`), `thermald.enable`, `rustdesk.enable`, `ncalayer.enable`.
- `modules.profiles`: `graphical.enable`, `workstation.enable`, `laptop.enable`, `gaming.enable`.
- `modules.system.programs`: `plasma`, `niri`, `greeter`, `noctalia`, `tmux`,
  `neovim`, `opencode`, `librewolf`, `localsend`, `kdenlive`,
  `libreoffice`, `flatpak`, `virtualisation`, `adb`, `printing`, `steam`,
  `prismlauncher`, `bottles`, `qbittorrent`, `drift`, `pwsp`, `nixcord`,
  `obs-studio`, `telegram` — all with `.enable`.
  `greeter.defaultSessions` maps usernames to session names; it is filled from
  `hosts.<name>.users.<user>.defaultSession`.

`modules.profiles.gaming` sets `steam`, `prismlauncher`, `bottles`, and `qbittorrent`
on `modules.system.programs.*` via `mkDefault`.
Flatpak remains a direct `modules.system.programs.flatpak` toggle in a host's
`features`.

## Profile contents

- `graphical`: fish and zsh shells, niri, greeter, noctalia, tmux, and xdg portals.
- `workstation`: neovim, opencode, localsend, libreoffice, kdenlive, printing,
  virtualisation, adb, and doas.
- `laptop`: power-profiles-daemon (power-saver), zram, plus
  `cpu.intel.maxPerfPct = 80`, `cpu.intel.undervolt.enable = true`, and
  `gpu.nvidia.maxClockMHz = 1400` device defaults.
- `gaming`: defaults `steam`, `prismlauncher`, `bottles`, and `qbittorrent`
  under `modules.system.programs.*` on when the profile is enabled.

## Module inventory

Always imported from `core/common/system`:

- `home-manager.nix` — home-manager integration and common arguments.
- `nix/default.nix` — flakes, store optimisation, Cachix substituters, no
  automatic GC, `allowUnfree`.
- `nix/lix.nix` — Lix 2.96 as the Nix implementation.
- `nix/overlays.nix` — `myTerminal`, `myYazi`, `myTmux` wrapper overlays.
- `os/boot.nix` — xanmod kernel, Plymouth, quiet boot, tmp cleanup.
- `os/debloat.nix` — disables ModemManager, nscd, timesyncd, speechd, core dumps,
  selected sockets/timers, and most docs.
- `os/doas.nix` — disables sudo, enables passwordless doas for wheel.
- `os/fonts.nix` — JetBrains Mono Nerd Font; default font packages when
  `modules.system.fonts.enable` is true.
- `os/loader.nix` — Limine when `modules.system.loader.enable` is true.
- `os/locale.nix` — `Asia/Almaty`, `en_US.UTF-8`, British
  measurement/numeric/paper/time.
- `os/networking/default.nix` — iwd when `hasWifi`; dhcpcd when `hasEthernet`
  (denying `wlan*` when both are on); no NetworkManager.
- `os/networking/dns.nix` — dnscrypt-proxy on `127.0.0.1`; resolved/resolvconf
  off.
- `os/networking/firewall.nix` — nftables and the firewall.
- `services/` — power-profiles-daemon and thermald only; the power/clock caps
  live under `hardware/` next to the device they belong to.
- `programs/` — individual desktop programs and compositors.

Profiles:

- `graphical/` — desktop environment basics and portals.
- `workstation/` — everyday desktop programs, doas, virt, adb, printing.
- `laptop/` — power-profiles-daemon (power-saver), zram,
  `cpu.intel.maxPerfPct`, `cpu.intel.undervolt.enable`, and
  `gpu.nvidia.maxClockMHz` defaults.
- `gaming/` — gaming software via programs.* defaults.

Hardware (`modules/hardware/`, all gated by the matching `modules.device.*` option):

- `adb.nix`, `audio.nix`, `bluetooth.nix`, `virtualisation.nix`, `zram.nix`.
- `cpu/intel/` — `default.nix` (microcode), `max-perf.nix`
  (`cpu.intel.maxPerfPct`), `undervolt.nix` (`cpu.intel.undervolt`).
- `cpu/amd/default.nix` — microcode.
- `gpu/intel/default.nix` — i915/VA-API stack.
- `gpu/nvidia/` — `default.nix` (driver, modeset, PRIME) and `clocks.nix`
  (`gpu.nvidia.maxClockMHz`).

System programs (`core/common/system/programs/`):

- `<name>.nix` — one file per selectable program: `flatpak`, `greeter`,
  `kdenlive`, `libreoffice`, `localsend`, `niri`, `opencode`, `plasma`,
  `printing`, `steam`, `tmux`, plus `noctalia/` and `neovim/`.
- `neovim/` and `noctalia/` are directories because they carry settings, assets,
  or flake-level package outputs.

Services (`core/common/system/services/`):

- `power-profiles-daemon.nix`, `thermald.nix` — gated by
  `modules.system.services.*`.
