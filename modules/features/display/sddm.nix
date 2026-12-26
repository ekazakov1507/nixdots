{ ... }:
{
  flake.nixosModules.sddmDisplay = { config, lib, pkgs, ... }:
    let
      themeName = "t480-noctalia";
      visual = config.t480.visualAccessibility;
      themeDirectory = "share/sddm/themes/${themeName}";
      followDesktop = config.t480.sddmWallpaper == null;
      wallpaper = if followDesktop then config.t480.desktopWallpaper else config.t480.sddmWallpaper;
      wallpaperDirectory = "/var/lib/t480-wallpaper";
      cachedWallpaper = "${wallpaperDirectory}/desktop.png";
      syncWallpaper = pkgs.writeShellApplication {
        name = "sync-sddm-wallpaper";
        runtimeInputs = [
          config.home-manager.users.user.programs.noctalia.package
          pkgs.coreutils
          pkgs.imagemagick
          pkgs.util-linux
        ];
        text = ''
          # Serialize wallpaper hooks and query the latest selection for the laptop display.
          exec 9> ${wallpaperDirectory}/sync.lock
          flock 9
          wallpaper=$(noctalia msg wallpaper-get ${lib.escapeShellArg visual.outputName})
          if [[ -z "$wallpaper" ]]; then
            rm -f -- ${cachedWallpaper}
            exit 0
          fi

          temporary=$(mktemp ${wallpaperDirectory}/wallpaper.XXXXXXXX)
          trap 'rm -f -- "$temporary"' EXIT
          if [[ "$wallpaper" =~ ^color:#[[:xdigit:]]{6}$ ]]; then
            magick -size 1x1 "xc:''${wallpaper#color:}" "PNG:$temporary"
          else
            test -f "$wallpaper"
            magick '-[0]' -auto-orient -resize '2560x1600>' -strip "PNG:$temporary" < "$wallpaper"
          fi
          chmod 0640 "$temporary"
          mv -fT -- "$temporary" ${cachedWallpaper}
        '';
      };
      themeConfig = pkgs.replaceVars ./sddm-theme/theme.conf {
        loginScale = toString visual.loginScale;
        backgroundImage = "${wallpaper}";
        syncedBackgroundImage = lib.optionalString followDesktop cachedWallpaper;
      };
      sddmTheme = pkgs.linkFarm "${themeName}-sddm-theme" [
        { name = "${themeDirectory}/Main.qml"; path = ./sddm-theme/Main.qml; }
        { name = "${themeDirectory}/metadata.desktop"; path = ./sddm-theme/metadata.desktop; }
        { name = "${themeDirectory}/theme.conf"; path = themeConfig; }
      ];
    in
    {
      options.t480.sddmWallpaper = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Separate SDDM wallpaper; null follows the desktop wallpaper.";
      };

      config = {
        # The desktop user can publish an image for SDDM without exposing their home directory.
        systemd.tmpfiles.rules = lib.optionals followDesktop [
          "d ${wallpaperDirectory} 2750 user sddm - -"
        ];

        home-manager.users.user.programs.noctalia.settings.hooks = lib.mkIf followDesktop {
          started = lib.getExe syncWallpaper;
          wallpaper_changed = lib.getExe syncWallpaper;
        };

        services.displayManager.defaultSession = "niri-uwsm";

        systemd.services.display-manager.environment = {
          XCURSOR_THEME = visual.cursorTheme;
          XCURSOR_SIZE = toString visual.cursorSize;
        };

        services.displayManager.sddm = {
          enable = true;
          package = pkgs.kdePackages.sddm;
          enableHidpi = true;
          autoNumlock = true;
          theme = themeName;
          settings.Theme.CursorTheme = visual.cursorTheme;
          settings.Theme.CursorSize = visual.cursorSize;

          wayland = {
            enable = true;
            compositor = "weston";
          };

          extraPackages = [
            sddmTheme
          ];
        };

        environment.systemPackages = [
          sddmTheme
          visual.cursorPackage
        ];
      };
    };
}
