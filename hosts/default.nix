{ vars, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../modules
  ];

  system.stateVersion = vars.stateVersion;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 3;
}
