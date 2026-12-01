{lib, ...}: let
  inherit (lib) mkEnableOption mkOption types;
in {
  options.modules.system.services = {
    power-profiles-daemon = {
      enable = mkEnableOption "power-profiles-daemon";

      profile = mkOption {
        type = types.nullOr (types.enum ["power-saver" "balanced" "performance"]);
        default = null;
        description = ''
          Profile selected once at boot. power-profiles-daemon does not persist
          the active profile across reboots; null leaves its own default.
        '';
      };
    };
    thermald.enable = mkEnableOption "thermald (Intel thermal daemon)";
    cpu-frequency = {
      enable = mkEnableOption "CPU frequency cap via intel_pstate max_perf_pct";

      maxPerfPct = mkOption {
        type = types.nullOr types.int;
        default = 80;
        description = ''
          Upper bound on CPU frequency as a percentage of maximum turbo,
          written to intel_pstate's max_perf_pct. 100 is stock behaviour and
          null leaves the kernel default untouched.
        '';
      };
    };
    gpu-clocks = {
      enable = mkEnableOption "NVIDIA GPU clock cap via nvidia-smi -lgc";

      maxClockMHz = mkOption {
        type = types.nullOr types.int;
        default = 1400;
        description = ''
          Upper bound on the GPU boost clock in MHz, applied as
          `nvidia-smi -lgc 300 <maxClockMHz>`. null leaves the clocks unlocked.
        '';
      };
    };
    undervolt = {
      enable = mkEnableOption "undervolt (Intel CPU undervolting)";

      p1 = {
        limit = mkOption {
          type = types.int;
          default = 25;
          description = "PL1 power limit in Watts.";
        };
        window = mkOption {
          type = types.int;
          default = 28;
          description = "PL1 time window in seconds.";
        };
      };

      p2 = {
        limit = mkOption {
          type = types.int;
          default = 35;
          description = "PL2 power limit in Watts.";
        };
        window = mkOption {
          type = types.float;
          default = 2.4;
          description = "PL2 time window in seconds.";
        };
      };
    };
  };
}
