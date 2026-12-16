{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.modules.system.programs.localsend;
  # nixpkgs' dart fixup hook wraps the binary with literal quote characters
  # around the LD_LIBRARY_PATH entries (and localsend passes a literal "$out"),
  # so the dynamic loader cannot find libz.so.1 at runtime. Wire the same paths
  # up correctly instead of relying on the broken wrapper.
  # localsend = pkgs.localsend.overrideAttrs (_old: {
  #   runtimeDependencies = [];
  #   extraWrapProgramArgs = [
  #     "--prefix"
  #     "LD_LIBRARY_PATH"
  #     ":"
  #     "${placeholder "out"}/app/localsend/lib"
  #     "--prefix"
  #     "LD_LIBRARY_PATH"
  #     ":"
  #     "${lib.getLib pkgs.zlib}/lib"
  #   ];
  # });
in {
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [pkgs.localsend];

    networking.firewall = {
      allowedTCPPorts = [53317];
      allowedUDPPorts = [53317];
    };
  };
}
