{
  config,
  lib,
  ...
}: let
  inherit (lib) mkDefault;
  cfg = config.modules.profiles.laptop;
in {
  config = lib.mkIf cfg.enable {
    modules = {
      device = {
        cpu.intel = {
          maxPerfPct = mkDefault 80;
          undervolt.enable = mkDefault true;
        };
        gpu.nvidia.maxClockMHz = mkDefault 1400;
      };

      system = {
        services = {
          power-profiles-daemon = {
            enable = mkDefault true;
            profile = mkDefault "power-saver";
          };
        };
        zram.enable = mkDefault true;
      };
    };
  };
}
