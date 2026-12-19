{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.modules.system.programs.virtualisation;
in {
  config = lib.mkIf cfg.enable {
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

    programs.virt-manager.enable = true;

    # libvirtd.socket is enabled, so the daemon starts on the first virsh /
    # virt-manager connection and exits when idle instead of running forever.
    systemd.services.libvirtd.wantedBy = lib.mkForce [];

    networking.firewall.trustedInterfaces = ["virbr0"];
  };
}
