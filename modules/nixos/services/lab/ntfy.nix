{ ... }:
{
  flake.modules.nixos.ntfy =
    { ... }:
    {
      services.ntfy-sh = {
        enable = true;
        settings = {
          base-url = "https://ntfy.tail596f0a.ts.net";
          listen-http = "127.0.0.1:2586";
          behind-proxy = true;
          # Required for iOS: sends an empty poll-request via APNs so the iOS app
          # wakes up and fetches the actual message directly from this server.
          upstream-base-url = "https://ntfy.sh";
          cache-file = "/var/lib/ntfy-sh/cache.db";
          cache-duration = "24h";
        };
      };
    };
}
