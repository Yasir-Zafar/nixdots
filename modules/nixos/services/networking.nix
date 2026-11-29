{
  pkgs,
  my,
  ...
}: {
  networking = {
    hostName = my.host;

    networkmanager = {
      enable = true;
      dns = "systemd-resolved";

      wifi = {
        # iwd instead of wpa_supplicant (trial 2026-11-19); to go back drop this and wireless.iwd
        backend = "iwd";
        # off: wifi power saving adds latency spikes (games, ssh); costs a little battery
        powersave = false;
        macAddress = "preserve";
      };

      ethernet.macAddress = "preserve";
    };

    # with iwd, power saving is switched off here (check: iw dev wlan0 get power_save)
    wireless.iwd.settings.DriverQuirks.PowerSaveDisable = "*";

    firewall = {
      enable = true;
      allowPing = true;

      allowedTCPPorts = [
        8081
        19000
        19001
        19002
        80
        443
      ];

      allowedUDPPorts = [
        7777
      ];

      allowedTCPPortRanges = [
        {
          from = 1714;
          to = 1764;
        }
      ];
      allowedUDPPortRanges = [
        {
          from = 1714;
          to = 1764;
        }
      ];
    };
  };

  services = {
    resolved = {
      enable = true;

      settings = {
        Resolve = {
          # my own DNS over TLS; home wifi ignores the router's DNS (nmcli ignore-auto-dns)
          DNS = [
            "1.1.1.1#cloudflare-dns.com"
            "1.0.0.1#cloudflare-dns.com"
            "8.8.8.8#dns.google"
          ];
          DNSOverTLS = "opportunistic";
          MulticastDNS = true;
          LLMNR = false; # spoofable on public wifi; mDNS covers .local names
          Cache = true;
          CacheFromLocalhost = true;
          DNSSEC = "allow-downgrade";

          FallbackDNS = [
            "1.1.1.1"
            "1.0.0.1"
            "8.8.8.8"
          ];
        };
      };
    };

    timesyncd = {
      enable = true;
      servers = [
        "time.cloudflare.com"
        "pool.ntp.org"
      ];
    };

    openssh = {
      enable = false;

      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
      };
    };
  };

  boot.kernel.sysctl = {
    "net.core.rmem_max" = 268435456;
    "net.core.wmem_max" = 268435456;
    "net.ipv4.tcp_rmem" = "4096 65536 268435456";
    "net.ipv4.tcp_wmem" = "4096 65536 268435456";
    "net.ipv4.tcp_congestion_control" = "bbr";
    # no stalls on paths that drop big packets
    "net.ipv4.tcp_mtu_probing" = 1;
    # keep full speed on long-lived connections after a pause
    "net.ipv4.tcp_slow_start_after_idle" = 0;
  };

  environment.systemPackages = with pkgs; [
    wget
    curl
    nmap
    inetutils
  ];
}
