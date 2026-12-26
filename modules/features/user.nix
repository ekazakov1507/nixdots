{ inputs, ... }:
{
  flake.nixosModules.user = { config, pkgs, ... }:
    let
      username = "user";
      visual = config.t480.visualAccessibility;
      keyboard = config.services.xserver.xkb;
    in
    {
      users.mutableUsers = true;

      users.users.${username} = {
        isNormalUser = true;
        description = "T480 User";
        extraGroups = [
          "networkmanager"
          "wheel"
        ];
      };

      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;

      home-manager.users.${username} = {
        home.username = username;
        home.homeDirectory = "/home/${username}";
        home.stateVersion = "26.05";

        home.packages = with pkgs; [
          git
          htop
        ];

        xdg.enable = true;

        home.pointerCursor = {
          name = visual.cursorTheme;
          package = visual.cursorPackage;
          size = visual.cursorSize;
          gtk.enable = true;
          x11.enable = true;
        };

        gtk = {
          enable = true;
          colorScheme = "dark";
          theme = {
            name = "Adwaita-dark";
            package = pkgs.gnome-themes-extra;
          };
          # GTK4 and libadwaita use their native dark appearance.
          gtk4.theme = null;
        };

        qt = {
          enable = true;
          platformTheme.name = "gtk3";
          style.name = "adwaita-dark";
        };

        dconf.settings."org/gnome/desktop/interface" = {
          text-scaling-factor = visual.gtkTextScale;
          cursor-size = visual.cursorSize;
        };

        programs.kitty = {
          enable = true;
          font = {
            name = "JetBrainsMono Nerd Font";
            package = pkgs.nerd-fonts.jetbrains-mono;
            size = 16;
          };
          settings = {
            background = "#111820";
            foreground = "#edf4ef";
            cursor = "#ffdf6c";
            background_opacity = "1.0";
          };
        };

        home.sessionVariables.TERMINAL = "kitty";

        programs.ranger = {
          enable = true;
          settings = {
            preview_images = true;
            preview_images_method = "kitty";
          };
        };

        programs.zathura = {
          enable = true;
          package = pkgs.zathura.override { useMupdf = true; };
          options = {
            font = "sans-serif 14";
            adjust-open = "width";
            recolor = true;
            recolor-lightcolor = "#111820";
            recolor-darkcolor = "#edf4ef";
            recolor-keephue = true;
            recolor-reverse-video = true;
            selection-clipboard = "clipboard";
          };
        };

        imports = [ inputs.niri.homeModules.config ];
        programs.niri.package = pkgs.niri;
        programs.niri.settings = {
          input = {
            keyboard = {
              numlock = true;
              xkb = {
                inherit (keyboard) layout options;
              };
            };
            touchpad = {
              tap = true;
              dwt = true;
              natural-scroll = true;
            };
          };

          outputs.${visual.outputName}.scale = visual.outputScale;
          cursor = {
            theme = visual.cursorTheme;
            size = visual.cursorSize;
          };
          layout = {
            gaps = 16;
            center-focused-column = "never";
            background-color = "transparent";
            default-column-width.proportion = 1.0;
            focus-ring = {
              width = visual.focusRingWidth;
              active.color = visual.focusRingActiveColor;
              inactive.color = visual.focusRingInactiveColor;
            };
          };
          overview.workspace-shadow.enable = false;
          hotkey-overlay = {
            skip-at-startup = true;
            hide-not-bound = true;
          };
          window-rules = [ {
            geometry-corner-radius = {
              top-left = 20.0;
              top-right = 20.0;
              bottom-left = 20.0;
              bottom-right = 20.0;
            };
            clip-to-geometry = true;
          } ];
          layer-rules = [ {
            matches = [ { namespace = "^noctalia-wallpaper"; } ];
            place-within-backdrop = true;
          } ];
          debug.honor-xdg-activation-with-invalid-serial = [ ];
          spawn-at-startup = [ { argv = [ "uwsm" "app" "--" "noctalia" ]; } ];
          prefer-no-csd = true;
          screenshot-path = "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png";
          xwayland-satellite.path = "xwayland-satellite";

          binds = {
            "Mod+Shift+Slash" = {
              repeat = false;
              action.show-hotkey-overlay = [ ];
            };
            "Mod+S" = {
              repeat = false;
              hotkey-overlay.title = "Open software launcher";
              action.spawn = [ "noctalia" "msg" "panel-toggle" "launcher" ];
            };
            "Mod+T" = {
              repeat = false;
              hotkey-overlay.title = "Open terminal";
              action.spawn = [ "kitty" ];
            };
            "Mod+F" = {
              repeat = false;
              hotkey-overlay.title = "Open file manager";
              action.spawn = [ "thunar" ];
            };
            "Mod+B" = {
              repeat = false;
              hotkey-overlay.title = "Open browser";
              action.spawn = [ "firefox" ];
            };
            "Mod+M" = {
              repeat = false;
              hotkey-overlay.title = "Open music player";
              action.spawn = [ "kitty" "rmpc" ];
            };
            "Mod+N" = {
              repeat = false;
              hotkey-overlay.title = "Open notes (Obsidian)";
              action.spawn = [ "obsidian" ];
            };
            "Mod+L" = {
              repeat = false;
              hotkey-overlay.title = "Lock screen";
              action.spawn = [ "noctalia" "msg" "session" "lock" ];
            };
            "Mod+Ctrl+Minus" = {
              repeat = false;
              hotkey-overlay.title = "Display scale 100%";
              action.spawn = [ "niri" "msg" "output" "${visual.outputName}" "scale" "1" ];
            };
            "Mod+Ctrl+0" = {
              repeat = false;
              hotkey-overlay.title = "Restore default display scale";
              action.spawn = [ "niri" "msg" "output" "${visual.outputName}" "scale" "${toString visual.outputScale}" ];
            };
            "Mod+Ctrl+Equal" = {
              repeat = false;
              hotkey-overlay.title = "Display scale 150%";
              action.spawn = [ "niri" "msg" "output" "${visual.outputName}" "scale" "1.5" ];
            };
            "Mod+Space" = {
              repeat = false;
              hotkey-overlay.hidden = true;
              action.spawn = [ "noctalia" "msg" "panel-toggle" "launcher" ];
            };
            "Mod+D" = {
              repeat = false;
              hotkey-overlay.hidden = true;
              action.spawn = [ "noctalia" "msg" "panel-toggle" "launcher" ];
            };
            "Mod+Shift+S" = {
              repeat = false;
              hotkey-overlay.title = "Open control center";
              action.spawn = [ "noctalia" "msg" "panel-toggle" "control-center" ];
            };
            "Mod+Comma" = {
              repeat = false;
              hotkey-overlay.title = "Open settings";
              action.spawn = [ "noctalia" "msg" "settings-toggle" ];
            };
            "Mod+V" = {
              repeat = false;
              hotkey-overlay.title = "Open clipboard";
              action.spawn = [ "noctalia" "msg" "panel-toggle" "clipboard" ];
            };
            "Mod+C" = {
              repeat = false;
              hotkey-overlay.title = "Open calculator";
              action.spawn = [ "noctalia" "msg" "panel-toggle" "launcher" "/calc" ];
            };
            "XF86AudioRaiseVolume" = {
              allow-when-locked = true;
              action.spawn = [ "noctalia" "msg" "volume-up" ];
            };
            "XF86AudioLowerVolume" = {
              allow-when-locked = true;
              action.spawn = [ "noctalia" "msg" "volume-down" ];
            };
            "XF86AudioMute" = {
              repeat = false;
              allow-when-locked = true;
              action.spawn = [ "noctalia" "msg" "volume-mute" ];
            };
            "XF86AudioMicMute" = {
              repeat = false;
              allow-when-locked = true;
              action.spawn = [ "noctalia" "msg" "mic-mute" ];
            };
            "XF86AudioPlay" = {
              repeat = false;
              allow-when-locked = true;
              action.spawn = [ "noctalia" "msg" "media" "toggle" ];
            };
            "XF86AudioStop" = {
              allow-when-locked = true;
              action.spawn = [ "noctalia" "msg" "media" "stop" ];
            };
            "XF86AudioPrev" = {
              allow-when-locked = true;
              action.spawn = [ "noctalia" "msg" "media" "previous" ];
            };
            "XF86AudioNext" = {
              allow-when-locked = true;
              action.spawn = [ "noctalia" "msg" "media" "next" ];
            };
            "XF86MonBrightnessUp" = {
              allow-when-locked = true;
              action.spawn = [ "noctalia" "msg" "brightness-up" ];
            };
            "XF86MonBrightnessDown" = {
              allow-when-locked = true;
              action.spawn = [ "noctalia" "msg" "brightness-down" ];
            };
            "Mod+O" = {
              repeat = false;
              action.toggle-overview = [ ];
            };
            "Mod+Q" = {
              repeat = false;
              action.close-window = [ ];
            };
            "Mod+Shift+F" = {
              repeat = false;
              action.fullscreen-window = [ ];
            };
            "Mod+Left".action.focus-column-left = [ ];
            "Mod+Down".action.focus-window-down = [ ];
            "Mod+Up".action.focus-window-up = [ ];
            "Mod+Right".action.focus-column-right = [ ];
            "Mod+Alt+H".action.focus-column-left = [ ];
            "Mod+Alt+J".action.focus-window-down = [ ];
            "Mod+Alt+K".action.focus-window-up = [ ];
            "Mod+Alt+L".action.focus-column-right = [ ];
            "Mod+Ctrl+Left".action.move-column-left = [ ];
            "Mod+Ctrl+Down".action.move-window-down = [ ];
            "Mod+Ctrl+Up".action.move-window-up = [ ];
            "Mod+Ctrl+Right".action.move-column-right = [ ];
            "Mod+Ctrl+H".action.move-column-left = [ ];
            "Mod+Ctrl+J".action.move-window-down = [ ];
            "Mod+Ctrl+K".action.move-window-up = [ ];
            "Mod+Ctrl+L".action.move-column-right = [ ];
            "Mod+1".action.focus-workspace = [ 1 ];
            "Mod+2".action.focus-workspace = [ 2 ];
            "Mod+3".action.focus-workspace = [ 3 ];
            "Mod+4".action.focus-workspace = [ 4 ];
            "Mod+5".action.focus-workspace = [ 5 ];
            "Mod+6".action.focus-workspace = [ 6 ];
            "Mod+7".action.focus-workspace = [ 7 ];
            "Mod+8".action.focus-workspace = [ 8 ];
            "Mod+9".action.focus-workspace = [ 9 ];
            "Mod+Ctrl+1".action.move-column-to-workspace = [ 1 ];
            "Mod+Ctrl+2".action.move-column-to-workspace = [ 2 ];
            "Mod+Ctrl+3".action.move-column-to-workspace = [ 3 ];
            "Mod+Ctrl+4".action.move-column-to-workspace = [ 4 ];
            "Mod+Ctrl+5".action.move-column-to-workspace = [ 5 ];
            "Mod+Ctrl+6".action.move-column-to-workspace = [ 6 ];
            "Mod+Ctrl+7".action.move-column-to-workspace = [ 7 ];
            "Mod+Ctrl+8".action.move-column-to-workspace = [ 8 ];
            "Mod+Ctrl+9".action.move-column-to-workspace = [ 9 ];
            "Mod+Shift+1".action.move-window-to-workspace = [ 1 ];
            "Mod+Shift+2".action.move-window-to-workspace = [ 2 ];
            "Mod+Shift+3".action.move-window-to-workspace = [ 3 ];
            "Mod+Shift+4".action.move-window-to-workspace = [ 4 ];
            "Mod+Shift+5".action.move-window-to-workspace = [ 5 ];
            "Mod+Shift+6".action.move-window-to-workspace = [ 6 ];
            "Mod+Shift+7".action.move-window-to-workspace = [ 7 ];
            "Mod+Shift+8".action.move-window-to-workspace = [ 8 ];
            "Mod+Shift+9".action.move-window-to-workspace = [ 9 ];
            "Print".action.screenshot = [ ];
            "Ctrl+Print".action.screenshot-screen = [ ];
            "Alt+Print".action.screenshot-window = [ ];
            "Mod+Shift+E" = {
              repeat = false;
              action.spawn = [ "noctalia" "msg" "session" "logout" ];
            };
          };
        };

        # Optional fallback bar; Noctalia remains the active desktop shell.
        programs.waybar = {
          enable = true;
          systemd.enable = false;
          settings.mainBar = {
            layer = "top";
            position = "top";
            height = 34;
            spacing = 8;
            margin-top = 8;
            margin-left = 10;
            margin-right = 10;
            modules-left = [ "niri/workspaces" ];
            modules-center = [ "niri/window" ];
            modules-right = [ "tray" "network" "pulseaudio" "battery" "battery#bat0" "battery#bat1" "clock" ];
            "niri/workspaces" = {
              format = "{icon}";
              format-icons = {
                active = "[*]";
                default = "[ ]";
              };
            };
            "niri/window" = {
              format = "{}";
              icon = false;
              separate-outputs = true;
              max-length = 70;
            };
            tray = {
              spacing = 10;
            };
            network = {
              format-wifi = "NET {essid} {signalStrength}%";
              format-ethernet = "NET wired";
              format-disconnected = "NET down";
              tooltip-format = "{ifname}";
            };
            pulseaudio = {
              format = "VOL {volume}%";
              format-muted = "VOL mute";
              scroll-step = 5;
            };
            battery = {
              interval = 10;
              states = {
                warning = 30;
                critical = 15;
              };
              format = "TOT {capacity}%";
              format-charging = "TOT {capacity}% +";
              format-plugged = "TOT {capacity}% AC";
              format-full = "TOT full";
              tooltip-format = "Total {capacity}% {time}";
            };
            "battery#bat0" = {
              bat = "BAT0";
              interval = 10;
              states = {
                warning = 30;
                critical = 15;
              };
              format = "BAT0 {capacity}%";
              format-charging = "BAT0 {capacity}% +";
              format-plugged = "BAT0 {capacity}% AC";
              format-full = "BAT0 full";
              tooltip-format = "BAT0 {capacity}% {time}";
            };
            "battery#bat1" = {
              bat = "BAT1";
              interval = 10;
              states = {
                warning = 30;
                critical = 15;
              };
              format = "BAT1 {capacity}%";
              format-charging = "BAT1 {capacity}% +";
              format-plugged = "BAT1 {capacity}% AC";
              format-full = "BAT1 full";
              tooltip-format = "BAT1 {capacity}% {time}";
            };
            clock = {
              format = "{:%a %d %b  %H:%M}";
            };
          };

          style = ''
            * {
              border: none;
              border-radius: 0;
              font-family: sans-serif;
              font-size: 13px;
              min-height: 0;
            }

            window#waybar {
              background: rgba(20, 24, 28, 0.92);
              color: #e6edf3;
            }

            #workspaces,
            #window,
            #tray,
            #network,
            #pulseaudio,
            #battery,
            #clock {
              background: #1f252c;
              border-radius: 10px;
              margin: 6px 0;
              padding: 4px 10px;
            }

            #workspaces button {
              color: #8b949e;
              padding: 0 6px;
            }

            #workspaces button.active,
            #workspaces button.focused {
              color: #f0f6fc;
            }

            #window {
              color: #9bd1ff;
            }

            #battery.warning {
              color: #f7b955;
            }

            #battery.critical {
              color: #ff7b72;
            }

            #battery.charging,
            #battery.plugged {
              color: #7ee787;
            }
          '';
        };

        programs.bash.enable = true;
        programs.git.enable = true;
        programs.home-manager.enable = true;
      };
    };
}
