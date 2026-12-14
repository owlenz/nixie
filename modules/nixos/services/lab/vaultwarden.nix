{ ... }:
{
  flake.modules.nixos.vaultwarden = { config, pkgs, ... }: {
    sops.secrets."vaultwarden/admin_token" = { };
    services.vaultwarden = {
      enable = true;
      dbBackend = "sqlite";
      backupDir = "/var/backup/vaultwarden";
      config = {
        DOMAIN = "https://vault.tail596f0a.ts.net";
        SIGNUPS_ALLOWED = true;
        ROCKET_ADDRESS = "0.0.0.0";
        ROCKET_PORT = 8222;
        WEBSOCKET_ENABLED = true;
      };
      environmentFile = config.sops.secrets."vaultwarden/admin_token".path;
    };

    # Encrypted daily Vaultwarden backups -> Google Drive via Restic + Rclone
    services.restic.backups.vaultwarden = {
      initialize = true;
      repository = "rclone:gdrive:Backups/vaultwarden";
      rcloneConfigFile = "/var/lib/rclone/rclone.conf";
      passwordFile = "/var/lib/restic/vaultwarden.pass";
      paths = [ "/var/backup/vaultwarden" ];
      backupPrepareCommand = "${pkgs.systemd}/bin/systemctl start backup-vaultwarden.service";
      timerConfig = {
        OnCalendar = "03:00";
        Persistent = true;
      };
      pruneOpts = [
        "--keep-daily 7"
        "--keep-weekly 4"
        "--keep-monthly 6"
      ];
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/rclone 0700 root root -"
      "d /var/lib/restic 0700 root root -"
    ];

    environment.systemPackages = with pkgs; [
      rclone
      restic
    ];

    services.caddy = {
      enable = true;
      email = "saifowlenzz@gmail.com";
      virtualHosts."vaultowlenz.duckdns.org" = {
        extraConfig = ''
          reverse_proxy 127.0.0.1:${toString config.services.vaultwarden.config.ROCKET_PORT}
        '';
      };
    };

    networking.extraHosts = ''
      127.0.0.1 vaultowlenz.duckdns.org
    '';

    networking.firewall.allowedTCPPorts = [ 8222 ];
  };
}
