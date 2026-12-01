{
  lib,
  config,
  ...
}: let
  cfg = config.modules.system.services.power-profiles-daemon;
in {
  config = lib.mkIf cfg.enable {
    services.power-profiles-daemon.enable = true;

    # PPD starts at "balanced" on every boot and has no persistence of its own.
    systemd.services.ppd-profile = lib.mkIf (cfg.profile != null) {
      description = "Select the power-profiles-daemon profile";
      wantedBy = ["multi-user.target"];
      after = ["power-profiles-daemon.service"];
      requires = ["power-profiles-daemon.service"];

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${config.services.power-profiles-daemon.package}/bin/powerprofilesctl set ${cfg.profile}";
      };
    };
  };
}
