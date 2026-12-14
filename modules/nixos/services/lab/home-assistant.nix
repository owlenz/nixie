{
  flake.modules.nixos.home-assistant =
    { pkgs, ... }:
    {
      services.home-assistant = {
        enable = true;

        customComponents = with pkgs.home-assistant-custom-components; [
          localthings
        ];

        extraComponents = [
          "default_config"
          "isal"
          "met"
          "adguard"
          "jellyfin"
          "qbittorrent"
          "sonarr"
          "radarr"
          "wake_on_lan"
          "systemmonitor"
          "samsungtv"
          "ps4"
          "tailscale"
          "immich"
        ];

        config = {
          default_config = { };

          homeassistant = {
            name = "Home";
            time_zone = "Africa/Cairo";
            unit_system = "metric";
            currency = "EGP";
          };

          http = {
            server_port = 8123;
            use_x_forwarded_for = true;
            trusted_proxies = [
              "127.0.0.1"
              "::1"
            ];
          };

          "automation ui" = "!include automations.yaml";
          "script ui" = "!include scripts.yaml";
          "scene ui" = "!include scenes.yaml";
        };
      };

      # Ensure UI-editable YAML files exist on first boot
      systemd.tmpfiles.rules = [
        "f /var/lib/hass/automations.yaml 0644 hass hass -"
        "f /var/lib/hass/scripts.yaml 0644 hass hass -"
        "f /var/lib/hass/scenes.yaml 0644 hass hass -"
      ];

      networking.firewall.allowedTCPPorts = [ 8123 ];
    };
}
