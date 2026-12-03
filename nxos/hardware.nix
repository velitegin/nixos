{ lib, ... }:
let
  btrfsOpts = [ "noatime" "compress=zstd" ];
  extDiskOpts = btrfsOpts ++ [ "nofail" "x-systemd.device-timeout=10s" ];
  mkExtBtrfs = uuid: {
    device = lib.mkDefault "/dev/disk/by-uuid/${uuid}";
    fsType = lib.mkDefault "btrfs";
    options = extDiskOpts;
  };
in
{
  # --- Dosya Sistemleri (Btrfs) ---
  fileSystems = {
    "/".options = btrfsOpts;
    "/nix".options = btrfsOpts;
    "/home".options = btrfsOpts;
    "/mnt/nvme" = mkExtBtrfs "ec43d47a-d5fc-4a99-8f8d-e9cbebb885b6";
    "/mnt/depo" = mkExtBtrfs "07bbbd51-7133-4db2-ac0c-46bb4e19642c";
  };

  services.btrfs.autoScrub = { enable = true; interval = "monthly"; };

  # --- Grafik (AMD) ve Ses (PipeWire) ---
  hardware.graphics = { enable = true; enable32Bit = true; };

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa = { enable = true; support32Bit = true; };
    pulse.enable = true;
    wireplumber.enable = true;
  };

  # --- Çevre Birimleri ---
  services.udisks2.enable = true;
  services.libinput.enable = true;

  # ATK N9 V2 Ultra kulaklık (ATK Hub / WebHID erişimi)
  services.udev.extraRules = ''
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="373b", MODE="0660", TAG+="uaccess"
    SUBSYSTEM=="usb", ATTR{idVendor}=="373b", MODE="0660", TAG+="uaccess"
  '';

  hardware.bluetooth.enable = false;
  services.printing.enable = false;
}
