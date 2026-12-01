{ lib, vars, ... }:
{
  imports = [
    ./shell.nix
    ./git.nix
    ./fastfetch.nix
    ./flatpak.nix
  ];

  home.username = vars.username;
  home.homeDirectory = "/home/${vars.username}";
  home.stateVersion = vars.stateVersion;
  home.enableNixpkgsReleaseCheck = false;

  # Steam/XWayland için başlangıçta yazılabilir default imleç dosyası oluşturur;
  # KDE Sistem Ayarları'ndan imleç değiştirildiğinde KDE bu dosyayı özgürce günceller.
  home.activation.initDefaultCursor = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e "$HOME/.icons/default/index.theme" ]; then
      mkdir -p "$HOME/.icons/default"
      printf '[Icon Theme]\nInherits=breeze_cursors\n' > "$HOME/.icons/default/index.theme"
    fi
  '';

  programs.home-manager.enable = true;
}
