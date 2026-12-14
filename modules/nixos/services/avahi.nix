{
  flake.modules.nixos.avahi = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      uxplay
    ];
    systemd.user.services.uxplay = {
      description = "UxPlay AirPlay Mirroring & Audio Server";
      after = [
        "graphical-session.target"
        "pipewire.service"
        "pulseaudio.service"
      ];
      wants = [ "graphical-session.target" ];
      wantedBy = [ "graphical-session.target" ];

      serviceConfig = {
        ExecStart = "${pkgs.uxplay}/bin/uxplay -n p03 -nh -p 7000 -hls";
        Restart = "on-failure";
        RestartSec = 5;
      };
    };
    system.nssModules = with pkgs; [
      nssmdns
    ];
    services.avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
      publish = {
        enable = true;
        userServices = true;
      };
    };

    # UxPlay AirPlay (-p 7000 uses 3 consecutive TCP & UDP ports)
    networking.firewall.allowedTCPPortRanges = [
      {
        from = 7000;
        to = 7002;
      }
    ];
    networking.firewall.allowedUDPPortRanges = [
      {
        from = 7000;
        to = 7002;
      }
    ];
  };
}
