{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.modules.profiles.graphical;
  chooserWrapper = pkgs.writeShellScript "termfilechooser-yazi" ''
    multiple="$1"
    directory="$2"
    save="$3"
    path="$4"
    out="$5"
    debug="$6"

    set -e
    if [ "$debug" = 1 ]; then
      set -x
    fi

    term="${lib.getExe pkgs.myTerminal}"
    yazi="${lib.getExe pkgs.myYazi}"

    if [ ! -e "$path" ]; then
      path="$HOME"
    fi

    args=(--chooser-file="$out")
    if [ "$directory" = 1 ]; then
      args+=(--cwd-file="$out".1)
    fi
    args+=("$path")

    "$term" --app-id=termfilechooser --title=termfilechooser -e "$yazi" "''${args[@]}"

    if [ "$directory" = 1 ]; then
      if [ ! -s "$out" ] && [ -s "$out".1 ]; then
        cat "$out".1 > "$out"
      fi
      rm -f "$out".1
    fi
  '';
in {
  config = lib.mkIf cfg.enable {
    xdg.portal = {
      extraPortals = [
        pkgs.xdg-desktop-portal-gnome
        pkgs.xdg-desktop-portal-termfilechooser
        pkgs.xdg-desktop-portal-wlr
      ];
      config.niri = {
        default = lib.mkForce ["gnome"];
        "org.freedesktop.impl.portal.FileChooser" = lib.mkForce ["termfilechooser"];
        "org.freedesktop.impl.portal.Inhibit" = lib.mkForce ["none"];
        # xdg-desktop-portal-gnome's ScreenCast needs mutter; on niri it
        # registers no usable backend (RemoteDesktop/ScreenCast fail with
        # response 2). Route capture to portal-wlr explicitly: wlr.portal's
        # UseIn does not list niri, but an explicit portals.conf entry wins.
        "org.freedesktop.impl.portal.ScreenCast" = lib.mkForce ["wlr"];
        "org.freedesktop.impl.portal.Screenshot" = lib.mkForce ["wlr"];
      };
    };

    environment.etc."xdg/xdg-desktop-portal-termfilechooser/yazi-wrapper.sh" = {
      source = chooserWrapper;
      mode = "0555";
    };
  };
}
