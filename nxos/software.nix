{ lib, pkgs, ... }:
{
  # --- Masaüstü Ortamı (KDE Plasma 6) ---
  services = {
    xserver.enable = true;
    displayManager.plasma-login-manager.enable = true;
    desktopManager.plasma6.enable = true;
    flatpak.enable = true;
  };

  programs = {
    kdeconnect.enable = true;
    firefox.enable = true;
    appimage = { enable = true; binfmt = true; };
    steam = {
      enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
    };
    gamemode = {
      enable = true;
      settings.gpu = {
        apply_gpu_optimisations = "accept-responsibility";
        gpu_device = 1;
        amd_performance_level = "high";
      };
    };
  };

  environment.etc."xdg/gtk-3.0/settings.ini".text = ''
    [Settings]
    gtk-theme-name=Breeze
  '';

  # --- Yazı Tipleri ---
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

  # --- Sistem Paketleri ---
  environment.systemPackages = with pkgs; [
    # Masaüstü uygulamaları
    antigravity-ide-fhs
    brave
    darkly
    discord
    kdePackages.kate
    ladybird
    onlyoffice-desktopeditors
    vesktop
    whatsie
    heroic

    # Sistem ve terminal araçları
    curl
    gparted
    htop
    lshw
    nixd
    pciutils
    vim
    wget

    # Varsayılan imleç teması (Breeze)
    (lib.hiPrio (pkgs.writeTextDir "share/icons/default/index.theme" ''
      [Icon Theme]
      Inherits=breeze_cursors
    ''))
  ];
}
