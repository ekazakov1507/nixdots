{ inputs, ... }:
{
  flake.nixosModules.loginDisplay = { config, lib, pkgs, ... }:
    let
      visual = config.t480.visualAccessibility;
      keyboard = config.services.xserver.xkb;
      greeterPackage = inputs.nixpkgs-noctalia.legacyPackages.${pkgs.stdenv.hostPlatform.system}.noctalia-greeter;
      followDesktop = config.t480.loginWallpaper == null;
      initialAppearance = (pkgs.formats.toml { }).generate "initial-greeter-sync.toml" {
        appearance.wallpaper.path = "${config.t480.desktopWallpaper}";
      };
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
          # Upstream constrains this rule to the appearance-only helper and active local user.
          passwordless-sync-users = lib.optional followDesktop "user";
          settings = {
            session.default = "niri-uwsm.desktop";
            user.default = "user";
            appearance = {
              theme_mode = "dark";
              hide_logo = true;
              password_style = "default";
            } // lib.optionalAttrs (!followDesktop) {
              wallpaper.path = "${config.t480.loginWallpaper}";
              wallpapers.${visual.outputName}.path = "${config.t480.loginWallpaper}";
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

        # Seed the mutable sync file once, before the first login. Native sync owns subsequent updates.
        systemd.tmpfiles.settings."10-noctalia-greeter"."/var/lib/noctalia-greeter/sync.toml".C = lib.mkIf followDesktop {
          argument = "${initialAppearance}";
          user = "greeter";
          group = "greeter";
          mode = "0640";
        };

        home-manager.users.user.programs.noctalia.settings = {
          shell.greeter_sync.auto_sync = followDesktop;
          hooks.started = lib.mkIf followDesktop "${lib.getExe config.home-manager.users.user.programs.noctalia.package} msg greeter-sync";
        };
      };
    };
}
