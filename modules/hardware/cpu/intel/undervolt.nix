{
  lib,
  config,
  ...
}: let
  cfg = config.modules.device.cpu.intel.undervolt;
in {
  config = lib.mkIf cfg.enable {
    boot.kernelModules = ["msr"];

    services.undervolt = {
      enable = true;
      inherit (cfg) p1 p2;
    };

    systemd.services.undervolt = {
      # RAPL consumers can reset PL1/PL2; apply undervolt after them.
      after = [
        "multi-user.target"
        "sysinit.target"
        "systemd-modules-load.service"
        "thermald.service"
        "power-profiles-daemon.service"
      ];
      before = lib.mkForce [];
    };
  };
}
