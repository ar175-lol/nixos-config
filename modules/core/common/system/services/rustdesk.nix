{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.modules.system.services.rustdesk;
in {
  config = lib.mkIf cfg.enable {
    boot.kernelModules = ["uinput"];

    environment.systemPackages = [pkgs.rustdesk-flutter];
  };
}
