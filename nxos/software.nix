{ lib, pkgs, ... }:
{
  # ==========================================
  # Masaüstü Ortamı (KDE Plasma 6)
  # ==========================================
  services.xserver.enable = true;
  services.displayManager.plasma-login-manager.enable = true;
  services.desktopManager.plasma6.enable = true;
  programs.kdeconnect.enable = true;

  programs.firefox.enable = true;
  services.flatpak = {
    enable = true;
    remotes = [{
      name = "flathub";
      location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
    }];
    packages = [ ];
  };

  environment.etc."xdg/gtk-3.0/settings.ini".text = ''
    [Settings]
    gtk-theme-name=Breeze
  '';

  # ==========================================
  # Yazı Tipleri
  # ==========================================
  fonts = {
    enableDefaultPackages = true;

    packages = with pkgs; [
      inter
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      nerd-fonts.jetbrains-mono
    ];

    fontconfig.defaultFonts = {
      sansSerif = [ "Inter" ];
      serif = [ "Noto Serif" ];
      monospace = [ "JetBrainsMono Nerd Font" ];
      emoji = [ "Noto Color Emoji" ];
    };
  };

  # ==========================================
  # Oyun
  # ==========================================
  programs.steam = {
    enable = true;
    extraCompatPackages = with pkgs; [ proton-ge-bin ];
  };
  programs.gamemode = {
    enable = true;
    settings.gpu = {
      apply_gpu_optimisations = "accept-responsibility";
      gpu_device = 1;
      amd_performance_level = "high";
    };
  };

  # ==========================================
  # Sistem Paketleri (Tüm Programlar Tek Yerde)
  # ==========================================
  environment.systemPackages = with pkgs; [
    # --- Tarayıcı ve Masaüstü Uygulamaları ---
    floorp-bin
    discord
    onlyoffice-desktopeditors
    antigravity-ide-fhs
    kdePackages.kate
    darkly
    ladybird
    kdePackages.falkon
    brave

    # --- Sistem ve Terminal Araçları ---
    vim
    wget
    curl
    git
    htop
    pciutils
    lshw
    gparted
    nixd


    # --- Varsayılan İmleç Teması (Breeze) ---
    (lib.hiPrio (pkgs.writeTextDir "share/icons/default/index.theme" ''
      [Icon Theme]
      Inherits=breeze_cursors
    ''))
  ];
}
