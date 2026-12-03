{ config, lib, pkgs, vars, ... }:
{
  # --- Çekirdek, Önyükleyici ve Nix ---
  system.stateVersion = vars.stateVersion;

  nixpkgs.config.allowUnfree = true;
  environment.sessionVariables.NIXPKGS_ALLOW_UNFREE = "1";

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    loader = {
      efi.canTouchEfiVariables = true;
      systemd-boot = {
        enable = true;
        configurationLimit = 5;
      };
    };
  };

  zramSwap = { enable = true; memoryPercent = 50; };
  services.fstrim.enable = true;

  programs.nh = {
    enable = true;
    flake = "/etc/nixos";
    clean = {
      enable = true;
      dates = "Sat *-*-* 11:00:00";
      extraArgs = "--keep 5 --keep-since 7d";
    };
  };

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    max-jobs = "auto";
    http-connections = 50;
  };

  # --- Saat, Bölge ve Klavye ---
  time.timeZone = vars.timeZone;
  networking.timeServers = [ "time.cloudflare.com" "pool.ntp.org" ];

  i18n = {
    defaultLocale = vars.locale;
    extraLocaleSettings = lib.genAttrs [
      "LC_ADDRESS" "LC_IDENTIFICATION" "LC_MEASUREMENT" "LC_MONETARY"
      "LC_NAME" "LC_NUMERIC" "LC_PAPER" "LC_TELEPHONE" "LC_TIME"
    ] (_: vars.locale);
  };

  console.useXkbConfig = true;
  services.xserver.xkb = { layout = vars.keyboardLayout; variant = ""; };

  # --- Kullanıcı ---
  programs.fish.enable = true;
  users.users.${vars.username} = {
    isNormalUser = true;
    description = vars.username;
    shell = pkgs.fish;
    extraGroups = [ "networkmanager" "wheel" "gamemode" ];
  };

  # --- Otomatik Güncelleme ---
  programs.git = {
    enable = true;
    config.safe.directory = "/etc/nixos";
  };

  system.autoUpgrade = {
    enable = true;
    flake = "/etc/nixos#${vars.hostName}";
    dates = "Sat *-*-* 10:00:00";
    operation = "boot";
    persistent = true;
  };

  systemd.services.nh-clean.after = [ "nixos-upgrade.service" ];

  systemd.services.nixos-upgrade.preStart =
    let
      asUser = "${pkgs.util-linux}/bin/runuser -u ${vars.username} -- ${pkgs.coreutils}/bin/env HOME=/home/${vars.username}";
    in
    ''
      if [ -n "$(${asUser} ${pkgs.git}/bin/git -C /etc/nixos status --porcelain)" ]; then
        echo "/etc/nixos kirli; otomatik guncelleme atlandi." >&2
        exit 1
      fi
      ${asUser} ${config.nix.package}/bin/nix flake update --flake /etc/nixos --commit-lock-file
    '';
}
