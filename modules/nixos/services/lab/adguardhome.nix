{
  flake.modules.nixos.adguardhome =
    { ... }:
    {
      services = {
        adguardhome = {
          enable = true;
          host = "0.0.0.0";
          port = 3053;
          openFirewall = true;
          mutableSettings = true;

          settings = {
            dns = {
              bind_hosts = [ "0.0.0.0" ];
              port = 53;
              anonymize_client_ip = false;
              ratelimit = 0;
              upstream_mode = "parallel";
              upstream_dns = [
                "[/tail596f0a.ts.net/]100.100.100.100"
                "https://dns.cloudflare.com/dns-query"
                "https://dns.quad9.net/dns-query"
                "quic://dns.adguard-dns.com"
              ];
              bootstrap_dns = [
                "1.1.1.1"
                "9.9.9.9"
                "8.8.8.8"
              ];
              fallback_dns = [
                "1.1.1.1"
                "9.9.9.9"
              ];
              enable_dnssec = true;
              cache_size = 4194304;
              cache_optimistic = true;
              all_servers = false;
              fastest_addr = false;
            };

            filtering = {
              protection_enabled = true;
              filtering_enabled = true;
              filters_update_interval = 12;
              blocking_mode = "default";
              safebrowsing_enabled = true;
              rewrites = [
                {
                  domain = "gateway";
                  answer = "192.168.1.1";
                  enabled = true;
                }
                {
                  domain = "fin.owlenz.xyz";
                  answer = "192.168.1.104";
                  enabled = true;
                }
                {
                  domain = "navi.owlenz.xyz";
                  answer = "192.168.1.104";
                  enabled = true;
                }
                {
                  domain = "vault.owlenz.xyz";
                  answer = "192.168.1.104";
                  enabled = true;
                }
                {
                  domain = "abs.owlenz.xyz";
                  answer = "192.168.1.104";
                  enabled = true;
                }
              ];
            };

            filters = [
              {
                enabled = true;
                url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/ultimate.txt";
                name = "HaGeZi Multi ULTIMATE";
                id = 1;
              }
              {
                enabled = true;
                url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/tif.txt";
                name = "HaGeZi Threat Intelligence Feeds";
                id = 2;
              }
              {
                enabled = true;
                url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/popupads.txt";
                name = "HaGeZi Pop-Up Ads";
                id = 3;
              }
              {
                enabled = true;
                url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/doh.txt";
                name = "HaGeZi Encrypted DNS/DoH Bypass Block";
                id = 4;
              }
              {
                enabled = true;
                url = "https://big.oisd.nl/";
                name = "OISD Big";
                id = 5;
              }
              {
                enabled = true;
                url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_1.txt";
                name = "AdGuard DNS filter";
                id = 6;
              }
              {
                enabled = true;
                url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_2.txt";
                name = "AdAway Default Blocklist";
                id = 7;
              }
              {
                enabled = true;
                url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_7.txt";
                name = "Perflyst and Dandelion Sprout Smart-TV Blocklist";
                id = 8;
              }
              {
                enabled = true;
                url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/native.winoffice.txt";
                name = "HaGeZi Windows/Office Native Trackers";
                id = 9;
              }
              {
                enabled = true;
                url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/native.apple.txt";
                name = "HaGeZi Apple Native Trackers";
                id = 10;
              }
              {
                enabled = true;
                url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/native.samsung.txt";
                name = "HaGeZi Samsung Native Trackers";
                id = 11;
              }
              {
                enabled = true;
                url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/native.xiaomi.txt";
                name = "HaGeZi Xiaomi Native Trackers";
                id = 12;
              }
            ];

            user_rules = [
              # Prevent browsers/OSes from bypassing local DNS via canary domains
              "||use-application-dns.net^"
              "||mask.icloud.com^"
              "||mask-h2.icloud.com^"
              "||canary.apple-dns.net^"

              # Allow Facebook domains broken by HaGeZi Multi ULTIMATE
              "@@||facebook.com^"
              "@@||fbcdn.net^"
              "@@||fbsbx.com^"
              "@@||messenger.com^"
            ];
          };
        };

        resolved = {
          settings = {
            Resolve = {
              DNSStubListener = false;
              MulticastDNS = false;
            };
          };
        };
      };

      networking.firewall = {
        allowedTCPPorts = [ 53 ];
        allowedUDPPorts = [ 53 ];
      };
    };
}
