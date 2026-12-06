{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.modules.system.fonts;
in {
  config = {
    fonts = {
      fontconfig = {
        enable = true;
        defaultFonts = {
          monospace = ["JetBrainsMono Nerd Font"];
          sansSerif = ["JetBrainsMono Nerd Font"];
          serif = ["JetBrainsMono Nerd Font"];
        };
      };
      packages = [pkgs.nerd-fonts.jetbrains-mono];
    };

    fonts.enableDefaultPackages = lib.mkIf cfg.enable true;
  };
}
