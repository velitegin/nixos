{ config, lib, pkgs, vars, ... }:
{
  # --- Çekirdek ve Nix Ayarları ---
  system.stateVersion = vars.stateVersion;

  nixpkgs.config.allowUnfree = true;
  environment.sessionVariables.NIXPKGS_ALLOW_UNFREE = "1";

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 3;
  boot.kernelPackages = pkgs.linuxPackages_latest;
  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };
  services.fstrim.enable = true;

  programs.nh.enable = true;

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    max-jobs = "auto";
    cores = 0;
    http-connections = 50;
  };

  # --- Saat ve Bölge / Dil ---
  time.timeZone = vars.timeZone;
  time.hardwareClockInLocalTime = false;
  services.timesyncd.enable = true;
  networking.timeServers = [ "time.cloudflare.com" "pool.ntp.org" ];

  i18n.defaultLocale = vars.locale;
  i18n.extraLocaleSettings = lib.genAttrs [
    "LC_ADDRESS"
    "LC_IDENTIFICATION"
    "LC_MEASUREMENT"
    "LC_MONETARY"
    "LC_NAME"
    "LC_NUMERIC"
    "LC_PAPER"
    "LC_TELEPHONE"
    "LC_TIME"
  ] (_: vars.locale);

  console.keyMap = "trq";
  services.xserver.xkb = {
    layout = vars.keyboardLayout;
    variant = "";
  };

  # --- Kullanıcı ---
  programs.fish.enable = true;

  users.users.${vars.username} = {
    isNormalUser = true;
    description = vars.username;
    shell = pkgs.fish;
    extraGroups = [ "networkmanager" "wheel" "video" "gamemode" ];
  };

  # ==========================================
  # Otomatik Güncelleme ve Temizlik
  # ==========================================
  programs.git = {
    enable = true;
    config.safe.directory = "/etc/nixos";
  };

  system.autoUpgrade = {
    enable = true;
    flake = "/etc/nixos#${vars.hostName}";
    dates = "Sat *-*-* 10:00:00";
    operation = "boot";
    allowReboot = false;
    persistent = true;
  };

  systemd.services.nixos-upgrade.preStart = ''
    ${pkgs.util-linux}/bin/runuser -u ${vars.username} -- \
      ${pkgs.coreutils}/bin/env HOME=/home/${vars.username} \
      ${config.nix.package}/bin/nix flake update --flake /etc/nixos
  '';

  nix.gc = {
    automatic = true;
    dates = "Sat *-*-* 11:00:00";
    options = "--delete-older-than 14d";
  };
}
