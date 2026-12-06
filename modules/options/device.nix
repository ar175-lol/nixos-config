{lib, ...}: let
  inherit (lib) mkEnableOption mkOption;
  inherit (lib.types) bool enum float int nullOr str;
in {
  options.modules.device = {
    hasSound = mkOption {
      type = bool;
      default = false;
      description = "Whether the host has usable audio hardware.";
    };

    hasBluetooth = mkOption {
      type = bool;
      default = false;
      description = "Whether the host has a Bluetooth radio.";
    };

    hasWifi = mkOption {
      type = bool;
      default = false;
      description = "Whether the host uses Wi-Fi; enables iwd.";
    };

    hasEthernet = mkOption {
      type = bool;
      default = false;
      description = "Whether the host uses wired Ethernet; enables dhcpcd.";
    };

    cpu = {
      type = mkOption {
        type = nullOr (enum ["intel" "amd"]);
        default = null;
        description = "CPU vendor, used for microcode updates.";
      };

      intel = {
        maxPerfPct = mkOption {
          type = nullOr int;
          default = null;
          description = ''
            Upper bound on CPU frequency as a percentage of maximum turbo,
            written to intel_pstate's max_perf_pct. 100 is stock behaviour and
            null leaves the kernel default untouched.
          '';
        };

        undervolt = {
          enable = mkEnableOption "undervolt (Intel CPU power limits)";

          p1 = {
            limit = mkOption {
              type = int;
              default = 25;
              description = "PL1 power limit in Watts.";
            };
            window = mkOption {
              type = int;
              default = 28;
              description = "PL1 time window in seconds.";
            };
          };

          p2 = {
            limit = mkOption {
              type = int;
              default = 35;
              description = "PL2 power limit in Watts.";
            };
            window = mkOption {
              type = float;
              default = 2.4;
              description = "PL2 time window in seconds.";
            };
          };
        };
      };
    };

    gpu = {
      intel.enable = mkOption {
        type = bool;
        default = false;
        description = "Whether the host has integrated Intel graphics.";
      };

      nvidia = {
        enable = mkOption {
          type = bool;
          default = false;
          description = "Whether the host has a dedicated NVIDIA GPU.";
        };

        maxClockMHz = mkOption {
          type = nullOr int;
          default = null;
          description = ''
            Upper bound on the GPU boost clock in MHz, applied as
            `nvidia-smi -lgc 300 <maxClockMHz>`. null leaves the clocks
            unlocked.
          '';
        };

        prime = {
          enable = mkOption {
            type = bool;
            default = false;
            description = "Whether NVIDIA PRIME offload should be configured.";
          };

          intelBusId = mkOption {
            type = str;
            default = "PCI:0:2:0";
            description = "PCI bus ID of the Intel GPU for PRIME.";
          };

          nvidiaBusId = mkOption {
            type = str;
            default = "PCI:1:0:0";
            description = "PCI bus ID of the NVIDIA GPU for PRIME.";
          };
        };
      };
    };
  };
}
