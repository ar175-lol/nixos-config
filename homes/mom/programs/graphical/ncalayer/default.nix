{
  inputs,
  lib,
  osConfig,
  ...
}: let
  cfg = osConfig.modules.system.services.ncalayer;
in {
  imports = [inputs.ncalayer.homeModules.default];

  config = lib.mkIf cfg.enable {
    services.ncalayer.enable = true;
  };
}
