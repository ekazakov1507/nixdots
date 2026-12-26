{ self, ... }:
{
  perSystem = { pkgs, ... }:
    let
      host = self.nixosConfigurations.t480.config;
      home = host.home-manager.users.user;
      niriConfig = home.xdg.configFile.niri-config.source;
    in
    {
      checks = {
        installer = pkgs.runCommand "t480-installer-checks" {
          nativeBuildInputs = [ pkgs.bash pkgs.shellcheck ];
        } ''
          shellcheck --source-path=SCRIPTDIR ${self}/scripts/live-install-t480.sh ${self}/tests/installer.sh
          bash ${self}/tests/installer.sh ${self}/scripts/live-install-t480.sh
          touch "$out"
        '';

        niri-config = pkgs.runCommand "t480-niri-config-check" {
          nativeBuildInputs = [ host.programs.niri.package ];
        } ''
          niri validate --config ${niriConfig}
          touch "$out"
        '';

        # The Home Manager source is built using Noctalia's config validator.
        noctalia-config = pkgs.runCommand "t480-noctalia-config-check" { } ''
          cp ${home.xdg.configFile."noctalia/config.toml".source} "$out"
        '';

        console-keymap = pkgs.runCommand "t480-console-keymap-check" { } ''
          cp ${host.console.keyMap} "$out"
        '';

        greeter-config =
          assert host.services.greetd.enable;
          assert !host.services.displayManager.sddm.enable;
          assert builtins.elem "niri-uwsm" host.services.displayManager.sessionData.sessionNames;
          pkgs.runCommand "t480-greeter-config-check" { } ''
            test -x ${host.services.displayManager.noctalia-greeter.package}/bin/noctalia-greeter-session
            cp ${host.systemd.tmpfiles.settings."10-noctalia-greeter"."/var/lib/noctalia-greeter/greeter.toml"."L+".argument} "$out"
          '';

        t480 = host.system.build.toplevel;
        disk-layouts =
          assert host.disko.devices.disk.main.content.partitions.root.content.type == "btrfs";
          assert builtins.attrNames host.boot.initrd.luks.devices == [ ];
          pkgs.runCommand "t480-disk-layout-check" { } ''
            touch "$out"
          '';
      };
    };
}
