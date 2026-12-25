{ ... }:
{
  flake.nixosModules.niriDesktop = { lib, pkgs, ... }: {
    programs.niri = {
      enable = true;
      useNautilus = false;
    };

    programs.thunar.enable = true;

    # Obsidian is proprietary; allow just this requested unfree application.
    nixpkgs.config.allowUnfreePredicate = pkg: lib.getName pkg == "obsidian";

    xdg.mime.defaultApplications = {
      "text/html" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
      "inode/directory" = "thunar.desktop";
      "application/x-bittorrent" = "transmission-gtk.desktop";
      "x-scheme-handler/magnet" = "transmission-gtk.desktop";
    };

    programs.uwsm = {
      enable = true;
      waylandCompositors.niri = {
        prettyName = "Niri";
        comment = "Niri compositor managed by UWSM";
        # Match the compositor path that UWSM itself recommends.
        binPath = "/run/current-system/sw/bin/niri";
        # Import Wayland/Niri variables before UWSM starts graphical services.
        extraArgs = [ "--session" ];
      };
    };

    programs.dconf.enable = true;

    security.polkit.enable = true;

    services = {
      blueman.enable = true;
      gvfs.enable = true;
      tumbler.enable = true;
      udisks2.enable = true;
    };

    environment.sessionVariables = {
      NIXOS_OZONE_WL = "1";
    };

    environment.systemPackages = with pkgs; [
      alacritty
      brightnessctl
      chromium
      firefox
      fuzzel
      libnotify
      obsidian
      playerctl
      pavucontrol
      ranger
      swaybg
      swaylock
      transmission_4-gtk
      waybar
      wev
      wl-clipboard
      wireplumber
      xwayland-satellite
    ];
  };
}
