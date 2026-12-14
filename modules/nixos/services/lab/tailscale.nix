{
  flake.modules.nixos.tailscale =
    { pkgs, ... }:
    {
      services.tailscale = {
        enable = true;
        openFirewall = true;
        useRoutingFeatures = "server";
      };

      networking.firewall.trustedInterfaces = [ "tailscale0" ];

      # Declarative node-level Tailscale Serve (real Let's Encrypt HTTPS -> local HTTP)
      # Accessible at https://p03.tail596f0a.ts.net (port 443) or :<port>
      systemd.services.tailscale-serve-homelab = {
        description = "Declarative Tailscale Serve mappings for homelab";
        after = [
          "tailscaled.service"
          "network-online.target"
        ];
        wants = [
          "tailscaled.service"
          "network-online.target"
        ];
        wantedBy = [ "multi-user.target" ];

        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = pkgs.writeShellScript "tailscale-serve-homelab" ''
            set -euo pipefail
            TS="${pkgs.tailscale}/bin/tailscale"

            $TS serve --yes --service=svc:home --https=443 http://127.0.0.1:8123
            $TS serve --yes --service=svc:vault --https=443 http://127.0.0.1:8222
            $TS serve --yes --service=svc:adg --https=443 http://127.0.0.1:3053
            $TS serve --yes --service=svc:krkp --https=443 http://127.0.0.1:3000
            $TS serve --yes --service=svc:komga --https=443 http://127.0.0.1:5001
            $TS serve --yes --service=svc:abs --https=443 http://127.0.0.1:5002
            $TS serve --yes --service=svc:ntfy --https=443 http://127.0.0.1:2586
            $TS serve --yes --service=svc:timetagger --https=443 http://127.0.0.1:9999
            $TS serve --bg --yes --https=7297 unix:/run/user/1000/rex/serve.sock

            # Uncomment any more services you create under Tailscale Admin -> Services:
            # $TS serve --yes --service=svc:jellyfin --https=443 http://127.0.0.1:8096
            # $TS serve --yes --service=svc:immich --https=443 http://127.0.0.1:2283
            # $TS serve --yes --service=svc:navidrome --https=443 http://127.0.0.1:4533
          '';
        };
      };
    };
}
