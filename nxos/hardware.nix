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
  services.pulseaudio.enable = false;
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

  # İhtiyaç olursa false -> true yapman yeterli
  hardware.bluetooth.enable = false;
  services.printing.enable = false;
}
