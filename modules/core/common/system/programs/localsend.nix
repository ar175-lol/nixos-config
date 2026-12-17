{
  lib,
  config,
  ...
}: let
  cfg = config.modules.system.programs.localsend;
in {
  config = lib.mkIf cfg.enable {
    programs.localsend = {
      enable = true;
      openFirewall = true;
    };
  };
}
