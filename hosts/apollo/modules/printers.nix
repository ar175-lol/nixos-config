{
  config,
  lib,
  pkgs,
  ...
}: let
  cups = config.services.printing.package;
  printerName = "Pantum-Wireless-Driverless";
  printerDescription = "Pantum";
  printerUri = "ipp://192.168.1.14/ipp/print";
in {
  config = lib.mkIf config.modules.system.programs.printing.enable {
    hardware.printers = {
      ensurePrinters = [
        {
          name = printerName;
          description = printerDescription;
          deviceUri = printerUri;
          model = "everywhere";
          ppdOptions.PageSize = "A4";
        }
      ];
      ensureDefaultPrinter = printerName;
    };

    systemd.services = {
      # Do not let printer provisioning kill the running CUPS scheduler.
      cups.serviceConfig.ExecStartPost = lib.mkForce [];

      cups-ensure-printers = {
        description = "Ensure CUPS printer provisioning";
        wantedBy = ["multi-user.target"];
        after = ["cups.service"];
        requires = ["cups.service"];
        serviceConfig = {
          Type = "oneshot";
          Restart = "no";
          SuccessExitStatus = 1;
          ExecStart = pkgs.writeShellScript "cups-ensure-printers" ''
            set -u
            ${cups}/bin/lpadmin -p ${printerName} -D ${printerDescription} -E -m everywhere -o PageSize=A4 -v ${printerUri} &&
              ${cups}/bin/lpadmin -d ${printerName}
          '';
        };
      };
    };
  };
}
