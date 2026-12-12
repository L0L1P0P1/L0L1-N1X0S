{
  config,
  lib,
  ...
}:
{
  options.navidrome = {
    enable = lib.mkEnableOption "enables navidrome music server";
    musicFolder = lib.mkOption {
      description = "Directory navidrome scans for music";
      type = lib.types.str;
      default = "/mnt/e/Musics";
    };
    port = lib.mkOption {
      description = "Port navidrome listens on";
      type = lib.types.port;
      default = 4533;
    };
  };

  config = lib.mkIf config.navidrome.enable {
    services.navidrome = {
      enable = true;
      openFirewall = true;
      settings = {
        Address = "0.0.0.0";
        Port = config.navidrome.port;
        MusicFolder = config.navidrome.musicFolder;
        ScanSchedule = "@every 1h";
        EnableSharing = true;
      };
    };

    # music lives on a separately mounted drive; wait for it
    systemd.services.navidrome.unitConfig.RequiresMountsFor = [ config.navidrome.musicFolder ];
  };
}
