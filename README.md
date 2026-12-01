# NixOS Yapılandırması

## Kurulum (Format Sonrası)

```bash
sudo rm -rf /etc/nixos && \
sudo mkdir -p /etc/nixos && sudo chown $USER:users /etc/nixos && \
nix-shell -p git --run "git clone https://github.com/velitegin/nixos.git /etc/nixos" && \
sudo nixos-generate-config --show-hardware-config > /etc/nixos/hosts/hardware-configuration.nix && \
sudo nixos-rebuild boot --flake /etc/nixos#nx --option extra-experimental-features "nix-command flakes"
```

İşlem bittikten sonra sistemi yeniden başlat (`reboot`).

## Referans

Bu yapılandırma [tempestian/nixos-config](https://github.com/tempestian/nixos-config) reposundan esinlenerek oluşturulmuştur.
