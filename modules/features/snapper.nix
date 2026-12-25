{ ... }:
{
  flake.nixosModules.homeSnapshots = {
    # Create the nested snapshot subvolume on the already mounted Btrfs home.
    # Keeping it root-only protects old copies of private user files.
    systemd.tmpfiles.rules = [
      "v /home/.snapshots 0700 root root -"
    ];

    services.snapper = {
      snapshotInterval = "hourly";
      persistentTimer = true;
      cleanupInterval = "1h";

      configs.home = {
        SUBVOLUME = "/home";
        FSTYPE = "btrfs";

        TIMELINE_CREATE = true;
        TIMELINE_CLEANUP = true;
        TIMELINE_LIMIT_HOURLY = "1-12";
        TIMELINE_LIMIT_DAILY = "1-7";
        TIMELINE_LIMIT_WEEKLY = "0-4";
        TIMELINE_LIMIT_MONTHLY = "0-3";
        TIMELINE_LIMIT_QUARTERLY = 0;
        TIMELINE_LIMIT_YEARLY = 0;

        NUMBER_CLEANUP = true;
        NUMBER_LIMIT = "1-5";
        NUMBER_LIMIT_IMPORTANT = "1-2";

        # Allow older snapshots to be cleaned sooner under disk pressure.
        # Free-space cleanup does not require enabling Btrfs quotas.
        FREE_LIMIT = "0.15";
      };
    };

    systemd.services.snapper-timeline = {
      after = [ "systemd-tmpfiles-setup.service" ];
      unitConfig.RequiresMountsFor = "/home";
    };
    systemd.services.snapper-cleanup = {
      after = [ "systemd-tmpfiles-setup.service" ];
      unitConfig.RequiresMountsFor = "/home";
    };
  };
}
