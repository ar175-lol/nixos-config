{
  lib,
  pkgs,
  config,
  ...
}: let
  inherit (lib) mkIf;
  cfg = config.modules.system.services.cpu-frequency;

  cap = pkgs.writeShellScript "cpu-frequency-cap" ''
    target=/sys/devices/system/cpu/intel_pstate/max_perf_pct

    # Not every CPU exposes intel_pstate (AMD, or pstate disabled); leave those alone.
    if [ ! -e "$target" ]; then
      echo "cpu-frequency: $target missing, nothing to cap" >&2
      exit 0
    fi

    printf '%s\n' ${toString cfg.maxPerfPct} > "$target"
  '';
in {
  config = mkIf (cfg.enable && cfg.maxPerfPct != null) {
    systemd.services.cpu-frequency = {
      description = "Cap CPU frequency (intel_pstate max_perf_pct)";

      wantedBy = ["multi-user.target"];
      after = [
        "multi-user.target"
        "power-profiles-daemon.service"
        "thermald.service"
      ];

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = cap;
      };
    };

    # Re-assert the cap after resume in case firmware reset the HWP bounds.
    powerManagement.resumeCommands = "${cap}";
  };
}
