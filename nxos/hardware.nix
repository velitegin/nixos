{ ... }:
{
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
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="373b", MODE="0666"
    SUBSYSTEM=="usb", ATTR{idVendor}=="373b", MODE="0666"
  '';

  # İhtiyaç olursa false -> true yapman yeterli
  hardware.bluetooth.enable = false;
  services.printing.enable = false;
}
