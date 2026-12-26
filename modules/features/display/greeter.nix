{ inputs, ... }:
{
  flake.nixosModules.loginDisplay = { config, lib, pkgs, ... }:
    let
      visual = config.t480.visualAccessibility;
      keyboard = config.services.xserver.xkb;
      greeterPackage = inputs.nixpkgs-noctalia.legacyPackages.${pkgs.stdenv.hostPlatform.system}.noctalia-greeter;
    in
    {
      imports = [
        inputs.noctalia-greeter.nixosModules.default
        (lib.mkRenamedOptionModule [ "t480" "sddmWallpaper" ] [ "t480" "loginWallpaper" ])
      ];

      options.t480.loginWallpaper = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Optional independent wallpaper for the login screen.";
      };

      config = {
        services.displayManager.defaultSession = "niri-uwsm";
        services.displayManager.noctalia-greeter = {
          enable = true;
          package = greeterPackage;
          settings = {
            session.default = "niri-uwsm.desktop";
            user.default = "user";
            appearance = {
              theme_mode = "dark";
              hide_logo = true;
              password_style = "default";
              wallpaper.path = "${if config.t480.loginWallpaper == null then config.t480.desktopWallpaper else config.t480.loginWallpaper}";
            };
            output = {
              scale = visual.loginScale;
              use_synced_settings = false;
            };
            cursor = {
              theme = visual.cursorTheme;
              size = visual.cursorSize;
              path = "${visual.cursorPackage}/share/icons";
            };
            keyboard = {
              inherit (keyboard) layout options;
              numlock = true;
            };
          };
        };
      };
    };
}
