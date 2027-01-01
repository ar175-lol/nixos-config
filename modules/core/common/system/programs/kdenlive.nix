{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.modules.system.programs.kdenlive;

  kdenlive = pkgs.kdePackages.kdenlive;

  # With QT_QPA_PLATFORMTHEME=gtk3 (homes/ar175/themes/qt.nix), Qt delegates
  # file/color dialogs to GTK3, which aborts with "No GSettings schemas are
  # installed on the system" when no gschemas are in XDG_DATA_DIRS
  # (nixpkgs#490941, nixpkgs#38919). kdePackages.kdenlive is not wrapped with
  # them, so prepend the schema dirs the way wrapGAppsHook/GNOME module do.
  schemaDirs = lib.concatMapStringsSep ":" (p: "${p}/share/gsettings-schemas/${p.name}") [
    pkgs.gtk3
    pkgs.gsettings-desktop-schemas
  ];

  kdenliveWrapped = pkgs.symlinkJoin {
    name = "${kdenlive.name}-gsettings";
    paths = [kdenlive];
    postBuild = ''
      rm -f $out/bin/kdenlive
      cat >$out/bin/kdenlive <<'EOF'
      #!@shell@
      if [ -n "''${XDG_DATA_DIRS:-}" ]; then
        export XDG_DATA_DIRS="@schemaDirs@:$XDG_DATA_DIRS"
      else
        export XDG_DATA_DIRS="@schemaDirs@"
      fi
      exec @kdenlive@/bin/kdenlive "$@"
      EOF
      chmod +x $out/bin/kdenlive
      substituteInPlace $out/bin/kdenlive \
        --replace-fail '@shell@' '${pkgs.runtimeShell}' \
        --replace-fail '@schemaDirs@' '${schemaDirs}' \
        --replace-fail '@kdenlive@' '${kdenlive}'
    '';
  };
in {
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [kdenliveWrapped];
  };
}
