{ ... }:
{
  flake.nixosModules.sddmDisplay = { config, lib, pkgs, ... }:
    let
      themeName = "t480-noctalia";
      visual = config.t480.visualAccessibility;
      themeDirectory = "share/sddm/themes/${themeName}";
      wallpaper = lib.optionalString (config.t480.sddmWallpaper != null) (
        toString (builtins.path { path = config.t480.sddmWallpaper; name = "sddm-wallpaper"; })
      );
      themeConfig = pkgs.replaceVars ./sddm-theme/theme.conf {
        loginScale = toString visual.loginScale;
        backgroundImage = wallpaper;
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
        description = "Optional SDDM wallpaper, independent from the desktop wallpaper.";
      };

      config = {
      services.displayManager.defaultSession = "niri-uwsm";

      systemd.services.display-manager.environment = {
        XCURSOR_THEME = "Adwaita";
        XCURSOR_SIZE = toString visual.cursorSize;
      };

      services.displayManager.sddm = {
        enable = true;
        package = pkgs.kdePackages.sddm;
        enableHidpi = true;
        autoNumlock = true;
        theme = themeName;
        settings.Theme.CursorTheme = "Adwaita";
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
        pkgs.adwaita-icon-theme
      ];
      };
    };
}
