{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.modules.system.programs.virtualisation;
in {
  config = lib.mkIf cfg.enable {
    programs.virt-manager.enable = true;
    virtualisation.libvirtd = {
      enable = true;
      onBoot = "ignore";
      qemu = {
        package = pkgs.qemu_kvm;
        # runAsRoot = true;
        swtpm.enable = true;
      };
      onShutdown = "suspend";
    };

    systemd.services.libvirtd.wantedBy = lib.mkForce [];
    networking.firewall.trustedInterfaces = ["virbr0"];
  };
}
