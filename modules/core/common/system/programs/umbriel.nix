{
  lib,
  pkgs,
  inputs,
  config,
  ...
}: let
  cfg = config.modules.system.programs.umbriel;
in {
  config = lib.mkIf cfg.enable {
    nixpkgs.overlays = [
      (final: _: {
        myUmbriel = inputs.wrapper-modules.wrappers.umbriel.wrap {
          inherit (final) pkgs;

          settings = let
            noctalia = lib.getExe final.myNoctalia;
            terminal = lib.getExe final.myTerminal;
            umbriel = lib.getExe final.umbriel;
          in {
            general = {
              autostart = [noctalia];
              xwayland = true;
              xwayland_native_resolution = true;
              xwayland_xsettings = true;
              xwayland_primary_output = "eDP-1";
              attach_modal_dialogs = true;
              focus_on_activate = false;
              show_cheatsheet = false;
            };

            events = {
              lid_close = "${umbriel} msg output-disable eDP-1";
              lid_open = "${umbriel} msg output-enable eDP-1";
            };

            output."eDP-1" = {
              mode = "1920x1080@144.149";
              position = [0 0];
              scale = 1.0;
              hdr = "auto";
              sdr_transfer = "gamma22";
              color_profile = "edid";
              sdr_gamut = "native";
            };

            appearance = {
              prefer_no_csd = true;
              border_width = 3;
              corner_radius = 16;

              shadow = {
                enabled = false;
                softness = 10;
                offset_x = 2;
                offset_y = 2;
              };
            };

            animation = {
              enabled = true;
              windows_in.curve = "spring:1,600";
              windows_out.curve = "spring:1,900";
              windows_move.curve = "spring:1,550";
              windows_resize.curve = "spring:1,600";
              workspaces.curve = "spring:1,550";
              overview.curve = "spring:1,550";
            };

            colors = {
              backdrop = "#000000FF";
              border = {
                focused = "#b4befeFF";
                unfocused = "#292933FF";
              };
            };

            input = {
              x11_input_allow = false;
              tiled_edge_resize = false;

              keyboard = {
                layout = "us,ru";
                options = "grp:alt_shift_toggle";
                numlock_toggle = true;
              };

              touchpad = {
                tap = true;
                natural_scroll = true;
              };

              cursor = {
                theme = "oreo_spark_purple_bordered_cursors";
                size = 30;
                # Hiding the cursor on typing breaks Sober (Wine/XWayland)
                # keyboard input in umbriel 1.1.0; see noctalia-dev/umbriel#941.
                hide_when_typing = false;
              };
            };

            layout = {
              mode = "scrolling";
              gap = 10;
              extent_presets = [0.333 0.5 0.667];

              scrolling = {
                default_extent_fraction = 0.5;
                center_underfull_strip = false;
              };
            };

            hot_corners.top_left.enabled = false;

            overview = {
              shortcuts = false;
              close_buttons = false;
              background_blur = true;
            };

            keybinds = {
              "Mod+Shift+S" = {
                action = "spawn ${noctalia} msg screenshot-annotate";
                repeat = false;
              };
              "Mod+Return" = {
                action = "spawn ${terminal}";
                repeat = false;
              };
              "Mod+D" = {
                action = "spawn ${noctalia} msg panel-toggle launcher";
                repeat = false;
              };
              "Mod+V" = {
                action = "spawn ${noctalia} msg panel-toggle clipboard";
                repeat = false;
              };
              "Mod+Q" = {
                action = "window-close";
                repeat = false;
              };
              "Mod+Shift+Q" = "session-quit";

              "XF86AudioRaiseVolume" = {
                action = "spawn ${noctalia} msg volume-up";
                allow_when_locked = true;
              };
              "XF86AudioLowerVolume" = {
                action = "spawn ${noctalia} msg volume-down";
                allow_when_locked = true;
              };
              "XF86AudioMute" = {
                action = "spawn ${noctalia} msg volume-mute";
                allow_when_locked = true;
                repeat = false;
              };
              "XF86AudioPlay" = {
                action = "spawn ${noctalia} msg media toggle";
                allow_when_locked = true;
                repeat = false;
              };
              "XF86AudioNext" = {
                action = "spawn ${noctalia} msg media next";
                allow_when_locked = true;
              };
              "XF86AudioPrev" = {
                action = "spawn ${noctalia} msg media previous";
                allow_when_locked = true;
              };
              "XF86MonBrightnessUp" = {
                action = "spawn ${noctalia} msg brightness-up";
                allow_when_locked = true;
              };
              "XF86MonBrightnessDown" = {
                action = "spawn ${noctalia} msg brightness-down";
                allow_when_locked = true;
              };

              "Mod+H" = "window-focus-left";
              "Mod+J" = "window-focus-down";
              "Mod+K" = "window-focus-up";
              "Mod+L" = "window-focus-right";
              "Mod+Shift+H" = "column-move-left";
              "Mod+Shift+J" = "window-move-down";
              "Mod+Shift+K" = "window-move-up";
              "Mod+Shift+L" = "column-move-right";

              "Mod+Space" = {
                action = "window-toggle-floating";
                repeat = false;
              };
              "Mod+F" = {
                action = "window-toggle-maximize";
                repeat = false;
              };
              "Mod+Shift+F" = {
                action = "window-toggle-fullscreen";
                repeat = false;
              };
              "Mod+R" = "window-cycle-primary-extent";
              "Mod+Shift+R" = "window-cycle-primary-extent-back";
              "Mod+Minus" = "window-modify-primary-extent -0.02";
              "Mod+Equal" = "window-modify-primary-extent +0.02";
              "Mod+Ctrl+Minus" = "window-modify-secondary-extent -0.02";
              "Mod+Ctrl+Equal" = "window-modify-secondary-extent +0.02";
              "Mod+Comma" = "window-consume-left";
              "Mod+Period" = "window-consume-right";
              "Mod+Ctrl+Comma" = "window-consume-from-left";
              "Mod+Ctrl+Period" = "window-consume-from-right";
              "Mod+Alt+L" = "column-focus-tab-next";
              "Mod+Alt+H" = "column-focus-tab-previous";
              "Mod+Grave" = {
                action = "overview-toggle";
                repeat = false;
              };

              "Mod+1" = "workspace-switch --index 1";
              "Mod+2" = "workspace-switch --index 2";
              "Mod+3" = "workspace-switch --index 3";
              "Mod+4" = "workspace-switch --index 4";
              "Mod+5" = "workspace-switch --index 5";
              "Mod+6" = "workspace-switch --index 6";
              "Mod+7" = "workspace-switch --index 7";
              "Mod+8" = "workspace-switch --index 8";
              "Mod+9" = "workspace-switch --index 9";
              "Mod+Shift+1" = "window-move-to-workspace --index 1";
              "Mod+Shift+2" = "window-move-to-workspace --index 2";
              "Mod+Shift+3" = "window-move-to-workspace --index 3";
              "Mod+Shift+4" = "window-move-to-workspace --index 4";
              "Mod+Shift+5" = "window-move-to-workspace --index 5";
              "Mod+Shift+6" = "window-move-to-workspace --index 6";
              "Mod+Shift+7" = "window-move-to-workspace --index 7";
              "Mod+Shift+8" = "window-move-to-workspace --index 8";
              "Mod+Shift+9" = "window-move-to-workspace --index 9";

              "Mod+Alt+S" = {
                action = "window-move-to-scratchpad";
                repeat = false;
              };
              "Mod+S" = "scratchpad-toggle";
              "Mod+Ctrl+S" = {
                action = "window-restore-from-scratchpad";
                repeat = false;
              };
              "Mod+Tab" = "scratchpad-focus-next";
            };

            window_rule = [
              {
                match.app_id = "^dev.noctalia.Noctalia$";
                default_floating = true;
                default_floating_size_px = {
                  width = 1020;
                  height = 900;
                };
              }
              {
                match.app_id = "^dev.noctalia.UmbrielSharePicker$";
                default_floating = true;
                default_floating_size_px = {
                  width = 800;
                  height = 600;
                };
              }
              {
                match.app_id = "^dev.noctalia.UmbrielShortcuts$";
                default_floating = true;
                default_floating_size_px = {
                  width = 940;
                  height = 640;
                };
              }
              {
                match.title = "^(Picture-in-Picture|Picture in picture)$";
                default_floating = true;
                default_maximize = false;
                default_position = {
                  x = 20;
                  y = 20;
                  anchor = "bottom_right";
                };
              }
              {
                match.title = "^notificationtoasts_.+_desktop";
                default_position = {
                  x = 0;
                  y = 0;
                  anchor = "bottom_right";
                };
                default_focused = false;
                default_pinned = true;
              }
            ];

            layer_rule = [
              {
                match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$";
                blur = true;
                blur_ignore_alpha = 0.4;
                blur_popups = true;
              }
              {
                match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
                blur_optimized = false;
              }
            ];
          };
        };
      })
    ];

    environment.systemPackages = [pkgs.myUmbriel];
  };
}
