{
  lib,
  pkgs,
  config,
  ...
}: let
  inherit (lib) getBin mkIf;
  cfg = config.modules.system.services.gpu-clocks;
  nvidia = config.modules.device.gpu.nvidia;
  # nvidia-smi lives in the package's `bin` output, not in `out`.
  smi = "${getBin config.hardware.nvidia.package}/bin/nvidia-smi";

  cap = pkgs.writeShellScript "gpu-clock-cap" ''
    # Honour a machine without an NVIDIA device instead of failing forever.
    if [ ! -e /dev/nvidia0 ]; then
      echo "gpu-clocks: /dev/nvidia0 missing, no NVIDIA GPU to cap" >&2
      exit 0
    fi

    # The driver can take a moment to accept NVML calls right after boot.
    tries=0
    while [ "$tries" -lt 20 ]; do
      if ${smi} -lgc 300,${toString cfg.maxClockMHz}; then
        exit 0
      fi
      tries=$((tries + 1))
      sleep 1
    done

    echo "gpu-clocks: nvidia-smi -lgc 300,${toString cfg.maxClockMHz} kept failing" >&2
    exit 1
  '';
in {
  config = mkIf (cfg.enable && nvidia.enable && cfg.maxClockMHz != null) {
    systemd.services.gpu-clocks = {
      description = "Cap NVIDIA GPU clocks (nvidia-smi -lgc)";

      wantedBy = ["multi-user.target"];
      after = ["multi-user.target"];

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = cap;
      };
    };

    # Clock locks live in the driver and are dropped when it reinitialises.
    powerManagement.resumeCommands = "${cap}";
  };
}
