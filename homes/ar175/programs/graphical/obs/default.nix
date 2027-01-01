{
  lib,
  osConfig,
  ...
}: let
  cfg = osConfig.modules.system.programs.obs-studio;
in {
  config = lib.mkIf cfg.enable {
    programs.obs-studio.enable = true;
  };
}
