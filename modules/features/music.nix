{ ... }:
{
  flake.nixosModules.music = {
    # Keep MPD in the same user session as PipeWire and Noctalia.
    home-manager.users.user = { config, lib, pkgs, ... }:
      let
        musicDirectory = "${config.home.homeDirectory}/Music";
      in
      {
        home.packages = with pkgs; [
          mpc
          rmpc
        ];

        home.activation.createMusicDirectory = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          run ${pkgs.coreutils}/bin/mkdir -p ${lib.escapeShellArg musicDirectory}
        '';

        services.mpd = {
          enable = true;
          inherit musicDirectory;

          network = {
            listenAddress = "127.0.0.1";
            port = 6600;
          };

          extraConfig = ''
            auto_update "yes"
            restore_paused "yes"
            zeroconf_enabled "no"

            audio_output {
                type "pipewire"
                name "PipeWire"
                mixer_type "software"
            }
          '';
        };

        # Expose MPD playback to desktop media keys and Noctalia.
        services.mpd-mpris.enable = true;
      };
  };
}
