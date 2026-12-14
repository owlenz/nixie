{
  flake.modules.nixos.arr =
    { pkgs, ... }:
    {
      services = {
        ## indexers manager
        prowlarr = {
          enable = true;
          openFirewall = true;
        };
        ## cloudflare bypassing
        flaresolverr = {
          enable = true;
          openFirewall = true;
        };
        # movie & tv show requesting
        seerr = {
          enable = true;
          openFirewall = true;
        };
        # movies
        radarr = {
          enable = true;
          user = "arr";
          openFirewall = true;
        };
        # tv shows
        sonarr = {
          enable = true;
          user = "arr";
          openFirewall = true;
        };
        # subtitles
        bazarr = {
          enable = true;
          user = "arr";
          openFirewall = true;
        };
        # torrent client
        qbittorrent = {
          enable = true;
          user = "arr";
          group = "media";
          webuiPort = 8080;
          openFirewall = true;
        };
      };
      users.users.arr = {
        isSystemUser = true;
        group = "arr";
        extraGroups = [
          "media"
          "bazarr"
        ];
      };
      users.groups.arr = { };
      environment.systemPackages = with pkgs; [
        ffsubsync
      ];
      systemd.services.bazarr.serviceConfig = {
        UMask = "0002";
      };
      systemd.tmpfiles.rules = [
        "d /media/Downloads 0775 arr media -"
      ];
      # Workaround for ISP-blocked Cloudflare 188.114.96.0/23 range
      networking.extraHosts = ''
        104.18.32.7 api.radarr.video radarr.video prowlarr.servarr.com indexers.prowlarr.com
      '';
    };
}
