{ vars, ... }:
{
  # ==========================================
  # Temel Ağ ve Güvenlik Duvarı
  # ==========================================
  networking.hostName = vars.hostName;
  networking.networkmanager.enable = true;
  networking.networkmanager.dns = "systemd-resolved";
  networking.firewall.enable = true;

  # ==========================================
  # Şifreli DNS (DNS-over-TLS: Quad9 + Cloudflare)
  # ==========================================
  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNS = [ "9.9.9.9" "149.112.112.112" ];
      FallbackDNS = [ "1.1.1.1" "1.0.0.1" ];
      DNSOverTLS = "yes";
      Domains = [ "~." ];
    };
  };

  # ==========================================
  # DPI Aşma (zapret)
  # ==========================================
  services.zapret = {
    enable = true;
    httpSupport = true;
    udpSupport = true;
    udpPorts = [ "443" "50000:50099" ];
    params = [
      "--filter-tcp=80"
      "--dpi-desync=fake,multisplit"
      "--dpi-desync-split-pos=method+2"
      "--dpi-desync-fooling=md5sig"

      "--new"
      "--filter-tcp=443"
      "--dpi-desync=fake,multidisorder"
      "--dpi-desync-split-pos=1,midsld"
      "--dpi-desync-ttl=4"

      "--new"
      "--filter-udp=443,50000-50099"
      "--dpi-desync=fake"
      "--dpi-desync-any-protocol"
      "--dpi-desync-cutoff=n2"
      "--dpi-desync-repeats=6"
    ];
  };
}
