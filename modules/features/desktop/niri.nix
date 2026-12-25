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
      "application/pdf" = "org.pwmt.zathura-pdf-mupdf.desktop";
      "image/jpeg" = "imv.desktop";
      "image/png" = "imv.desktop";
      "image/gif" = "imv.desktop";
      "image/bmp" = "imv.desktop";
      "image/tiff" = "imv.desktop";
      "image/webp" = "imv.desktop";
      "video/mp4" = "mpv.desktop";
      "video/x-matroska" = "mpv.desktop";
      "video/webm" = "mpv.desktop";
      "video/mpeg" = "mpv.desktop";
      "video/x-msvideo" = "mpv.desktop";
      "video/quicktime" = "mpv.desktop";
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
      imv
      libnotify
      mpv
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
      (zathura.override { useMupdf = true; })
    ];
  };
}
