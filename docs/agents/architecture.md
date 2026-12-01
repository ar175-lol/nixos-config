# Architecture

## Evaluation flow

```text
flake.nix                              hand-maintained; outputs = import ./outputs.nix inputs
└── outputs.nix                        flake-parts.mkFlake
    ├── imports modules/.../neovim/_package.nix
    ├── imports modules/.../noctalia/_package.nix
    ├── imports ./hosts                    root-level wiring for every host
    │   └── hosts/default.nix              imports hosts/*/host.nix
    └── import-tree ./modules/tree
        └── modules/tree/default.nix        declares the `hosts` option and builds hosts
```

`modules/tree/default.nix` is the center of the architecture. It declares a
flake-parts option named `hosts` (not a NixOS option) and turns every enabled
entry into `flake.nixosConfigurations.<name>`:

```nix
root = self.outPath;
modulePath = root + "/modules";

commonTrees = [
  (modulePath + "/options")
  (modulePath + "/core/common")
  (modulePath + "/core/profiles")
  (modulePath + "/hardware")
];

mkHost = host:
  inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = {inherit inputs self;};

    modules = lib.flatten [
      inputs.agenix.nixosModules.default
      (map (tree: inputs.import-tree tree) commonTrees)
      host.extraModules
      host.features

      {
        networking.hostName = host.hostName;
        system.stateVersion = host.stateVersion;
      }

      (builtins.attrValues (
        lib.mapAttrs' (name: spec: lib.nameValuePair name (userModule name spec)) host.users
      ))
    ];
  };
```

Consequences:

- Every host gets `options`, `core/common`, `core/profiles`, and `hardware`.
  These trees are imported for every machine, so adding a program or option does
  not require editing a host or an import list.
- `host.extraModules` and `host.features` are per-host.
- `hostName` and `stateVersion` are set inline; everything else comes from modules.
- `specialArgs = {inherit inputs self;}` makes `inputs` and the flake itself
  available in every NixOS module.
- `lib.filterAttrs (_: host: host.enable)` means `hosts.<name>.enable = false`
  produces no `nixosConfiguration` at all.

`flake.nix` declares the flake inputs and delegates to `outputs.nix`, the real
entry point. Neither file defines hosts; hosts live under `hosts/` and are built
by `modules/tree`.

## Directory layout

```text
flake.nix                 hand-maintained inputs; delegates to outputs.nix
outputs.nix               flake-parts entry point; systems, formatter, explicit _package imports
flake.lock

hosts/
  default.nix             manually imports each host's host.nix
  apollo/host.nix         host declaration for the workstation
  apollo/modules/default.nix   imports apollo-specific modules
  apollo/modules/fs.nix        btrfs/EFI layout for apollo
  apollo/modules/printers.nix  per-host printer setup
  apollo/modules/secrets.nix   agenix secrets and hashedPasswordFile for apollo
  iso/host.nix            host declaration for the installer
  iso/live.nix            ISO-only config (Calamares, network overrides); via extraModules

secrets/
  agenix-rules.nix        public keys allowed to decrypt each secret
  *.age                   agenix-encrypted secrets (safe to commit)

homes/
  <user>/home.nix         Home Manager entry point for one account
  <user>/programs/        that account's program configuration
  <user>/themes/          that account's visual configuration

modules/
  tree/
    default.nix           flake-parts `hosts` option and mkHost
  options/
    default.nix           imports the main option files
    device.nix            modules.device.*   hardware capabilities
    profiles.nix          modules.profiles.* software bundles
    programs.nix          modules.system.programs.*
    services.nix          modules.system.services.*
    system.nix            modules.system.* (loader, doas, fonts, zram, ...)
  core/
    common/               always imported for every host
      system/             common OS configuration
        home-manager.nix  home-manager integration and common arguments
        nix/              nix settings, Lix, and wrapper overlays
        os/               boot, loader, doas, debloat, fonts, locale, networking
        services/         power-profiles-daemon, thermald, cpu-frequency, gpu-clocks,
                          undervolt
        programs/name.nix           program implementation
        programs/name/              implementation plus assets/shared files
        programs/name/_foo.nix      shared Nix code/data; skipped by import-tree
    profiles/             always imported; their config is gated by profile options
  hardware/               always imported; config gated by device/system/program options
```

## What import-tree imports

import-tree recursively imports every `.nix` file under a tree, except paths
containing a `_`-prefixed file or directory. Non-Nix files (TOML, PNG, etc.) are
ignored. This is why:

- `_settings.nix`, `_policies.nix`, and `_package.nix` are not auto-imported.
- `neovim/_settings.nix` is imported explicitly by the module that needs it.
- `neovim/_package.nix` and `noctalia/_package.nix` are explicitly imported by
  `outputs.nix` because they are flake-level modules, not NixOS modules.
- `noctalia/config.toml` and `noctalia/assets/` are safely beside the module.

`default.nix` is the convention for the main file of a directory. import-tree
imports every `.nix` file in a tree regardless of its name, so the filename itself
has no special meaning to import-tree. Any `.nix` file in a tree is imported.

## Import topology

Keep imports downward and local. Cross-tree wiring is centralized:

- `outputs.nix` imports `./hosts` and the `modules` trees.
- `hosts/default.nix` imports each `hosts/<name>/host.nix`.
- A host file imports only files or directories in its own directory (`./modules`,
  `./live.nix`). It does not reach into `modules/` or `homes/`.
- Files inside a module tree are auto-imported by import-tree; they do not import
  siblings with relative paths.
- Root-relative references use `self.outPath + "/..."`. flake-parts provides
  `self`; `mkHost` forwards it to NixOS, and
  `core/common/system/home-manager.nix` forwards it to Home Manager. There is no
  custom `flakeRoot` argument.

## Host model

`hosts.<name>` is a flake-parts submodule with these fields:

| Field | Meaning |
|---|---|
| `enable` | Build this host at all. Filtered in `mkHost`. |
| `hostName` | Becomes `networking.hostName`. |
| `stateVersion` | Becomes `system.stateVersion`. Do not change casually. |
| `users` | Attrset keyed by account name. Each entry creates both a system account and a Home Manager generation. `homeModules` defaults to `homes/<name>/home.nix` when that file exists. |
| `features` | A `deferredModule` inserted into the system. Use it for enable flags and direct NixOS config for this host. |
| `extraModules` | A list of modules imported only by this host. Used for host-specific modules (e.g. `apollo/modules`, ISO live installer). |

Example (the real `apollo` host, shortened):

```nix
{
  inputs,
  ...
}: {
  hosts.apollo = {
    enable = true;
    hostName = "apollo";
    stateVersion = "26.05";

    users = {
      ar175 = {
        description = "ar175";
        shell = "zsh";
        extraGroups = ["wheel" "video" "audio" "input" "adbusers"];
      };
      mom = {
        description = "mom";
        shell = "fish";
        extraGroups = ["video" "audio" "input"];
      };
    };

    features = {
      modules = {
        device = {
          hasSound = true;
          hasBluetooth = true;
          hasWifi = true;
          cpu.type = "intel";
          gpu = {
            intel.enable = true;
            nvidia = {
              enable = true;
              prime = {
                enable = true;
                intelBusId = "PCI:0:2:0";
                nvidiaBusId = "PCI:1:0:0";
              };
            };
          };
        };

        system = {
          programs = {
            plasma.enable = true;
            flatpak.enable = true;
            steam.enable = false;
          };
          loader.enable = true;
          fonts.enable = true;
        };

        profiles = {
          graphical.enable = true;
          workstation.enable = true;
          laptop.enable = true;
          gaming.enable = true;
        };
      };
    };

    extraModules = [./modules];
  };
}
```

`features` is a module value, so its content is regular NixOS config. The current
hosts write under `modules.*` because all custom options are rooted at `modules`.
It can also set stock NixOS options directly, and it can be written as a function
(`{lib, pkgs, ...}: { ... }`) if it needs module arguments.

### Users

`userModule` in `modules/tree/default.nix` expands each user as follows:

```nix
userModule = name: spec: {pkgs, ...}: {
  users.users.${name} = {
    isNormalUser = true;
    useDefaultShell = true;
    inherit (spec) description extraGroups hashedPassword;
    home = spec.homeDirectory;
    shell = pkgs.${spec.shell};
  };

  home-manager.users.${name} = {osConfig, ...}: {
    imports = spec.homeModules;
    home.username = spec.username;
    home.homeDirectory = spec.homeDirectory;
    home.stateVersion = osConfig.system.stateVersion;
  };
};
```

Defaults: `username = name`, `homeDirectory = "/home/${name}"`, `description = ""`,
`shell = "bash"`, `extraGroups = []`, `hashedPassword = null`, and `homeModules`
defaults to `homes/<name>/home.nix` when that file exists.
`shell` is a package attribute name, so `"zsh"` becomes `pkgs.zsh`.

On `apollo`, password hashes are not stored in the host file.
`hosts/apollo/modules/secrets.nix` declares the agenix secrets and points
`users.users.<name>.hashedPasswordFile` at their decrypted paths. The
`hashedPassword` field remains available for hosts that do not use agenix.

The Home Manager entry point is found by convention. Set `homeModules` explicitly
only to override it. Keep Home Manager configuration under `homes/<name>/`; NixOS
modules must not inject it through `home-manager.sharedModules`.
Feature modules do not reference specific accounts; groups such as `libvirtd` or `scanner` are granted per user in the host's `users.<n>.extraGroups`. Remaining user-specific assumptions are listed in [Pitfalls](pitfalls.md).

## The three axes

1. `modules.device.*` — hardware capability: sound, Bluetooth, Wi-Fi, Ethernet,
   CPU vendor, GPUs. Implementations are in `modules/hardware/`; networking stays
   in `core/common/system/os/networking/`.
2. `modules.profiles.*` — high-level archetypes: `graphical`, `workstation`, `laptop`,
   `gaming`. Profiles are always imported but gated by their enable option, and they
   turn programs/services on with `lib.mkDefault`.
3. `modules.system.programs.*` and `modules.system.services.*` — granular NixOS software
   and services. A host can disable one piece while keeping a profile enabled without
   `mkForce`.

Profile modules use `lib.mkDefault`, so a host's normal-priority assignment
wins. For example, a host can set `modules.system.programs.opencode.enable = false`
while keeping the `workstation` profile enabled, without `mkForce`.

`modules/hardware/` is organizational, not strictly device-gated: `adb.nix` and
`virtualisation.nix` live there but are gated by program options
(`modules.system.programs.adb` and `modules.system.programs.virtualisation`).

## Current hosts

| Host | Profiles | Notable choices |
|---|---|---|
| `apollo` | `graphical`, `workstation`, `laptop`, `gaming` | Intel CPU, Intel + NVIDIA PRIME, sound, Bluetooth, Wi-Fi (wired DHCP off), Limine, fonts, Plasma, Flatpak, gaming profile with Steam/Prism Launcher/Bottles/qBittorrent on, btrfs subvolumes in `modules/fs.nix` |
| `iso` | `graphical` | Noctalia greeter off, Neovim on, audio, installation-CD module + `live.nix` (Calamares, iwd + dhcpcd, xanmod, polkit) |

Both use `stateVersion = "26.05"`. Flatpak is enabled directly in
`hosts/apollo/host.nix`; Steam goes through `modules.system.programs.steam`.
