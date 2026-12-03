{ lib, ... }:
{
  # ==========================================
  # Dosya Sistemleri (Btrfs mount seçenekleri ve veri diskleri)
  # hardware-configuration.nix ile birleşir; o dosyaya dokunmaya gerek yok.
  # Veri disklerinde device/fsType mkDefault ile tanımlı: format sonrası bağlı
  # olmasalar bile kurulum kırılmaz ve açılışta otomatik bağlanırlar.
  # ==========================================
  fileSystems = {
    "/".options = [ "noatime" "compress=zstd" ];
    "/nix".options = [ "noatime" "compress=zstd" ];
    "/home".options = [ "noatime" "compress=zstd" ];

    "/mnt/nvme" = {
      device = lib.mkDefault "/dev/disk/by-uuid/ec43d47a-d5fc-4a99-8f8d-e9cbebb885b6";
      fsType = lib.mkDefault "btrfs";
      options = [ "noatime" "compress=zstd" "nofail" "x-systemd.device-timeout=10s" ];
    };

    "/mnt/depo" = {
      device = lib.mkDefault "/dev/disk/by-uuid/07bbbd51-7133-4db2-ac0c-46bb4e19642c";
      fsType = lib.mkDefault "btrfs";
      options = [ "noatime" "compress=zstd" "nofail" "x-systemd.device-timeout=10s" ];
    };
  };

  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
  };

  # ==========================================
  # GPU / Grafik (AMD)
  # ==========================================
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # ==========================================
  # Ses (PipeWire)
  # ==========================================
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  # ==========================================
  # Çevre Birimleri
  # ==========================================
  services.udisks2.enable = true;
  services.libinput.enable = true;

  services.udev.extraRules = ''
    # ATK N9 V2 Ultra (ATK Hub / WebHID)
    # uaccess: yalnızca aktif oturumdaki kullanıcıya erişim verir (0666 yerine)
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="373b", MODE="0660", TAG+="uaccess"
    SUBSYSTEM=="usb", ATTR{idVendor}=="373b", MODE="0660", TAG+="uaccess"
  '';

  # İhtiyaç olursa false -> true yapman yeterli
  hardware.bluetooth.enable = false;
  services.printing.enable = false;
}
