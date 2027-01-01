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
    rustdesk.enable = mkEnableOption "rustdesk (privileged client service, for Wayland screen capture + uinput)";
    ncalayer.enable = mkEnableOption "ncalayer (Kazakhstan government CA layer)";
  };
}
