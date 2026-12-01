{ pkgs, vars, ... }:
let
  ffbk = pkgs.writeShellScriptBin "ffbk" ''
    set -euo pipefail
    SRC="$HOME/.config/mozilla/firefox"
    DST="/mnt/depo/yedek/firefox"

    if ${pkgs.procps}/bin/pgrep -x firefox >/dev/null || ${pkgs.procps}/bin/pgrep -x .firefox-wrappe >/dev/null; then
      echo "Hata: Yedek almadan once Firefox'u kapat."
      exit 1
    fi

    if ! ${pkgs.util-linux}/bin/mountpoint -q /mnt/depo; then
      echo "Hata: /mnt/depo bagli degil."
      exit 1
    fi

    if [ ! -d "$SRC" ]; then
      echo "Hata: Firefox profil klasoru bulunamadi ($SRC)."
      exit 1
    fi

    mkdir -p "$DST"
    ${pkgs.rsync}/bin/rsync -a --delete --info=stats1 \
      --exclude='cache2/' \
      --exclude='startupCache/' \
      --exclude='shader-cache/' \
      --exclude='minidumps/' \
      --exclude='Crash Reports/' \
      --exclude='*.sqlite-wal' \
      --exclude='*.sqlite-shm' \
      --exclude='lock' \
      --exclude='.parentlock' \
      "$SRC/" "$DST/"

    echo "Firefox delta yedegi tamamlandi -> $DST"
  '';

  ffrs = pkgs.writeShellScriptBin "ffrs" ''
    set -euo pipefail
    SRC="$HOME/.config/mozilla/firefox"
    DST="/mnt/depo/yedek/firefox"

    if ${pkgs.procps}/bin/pgrep -x firefox >/dev/null || ${pkgs.procps}/bin/pgrep -x .firefox-wrappe >/dev/null; then
      echo "Hata: Geri yuklemeden once Firefox'u kapat."
      exit 1
    fi

    if [ ! -d "$DST" ]; then
      echo "Hata: Yedek klasoru bulunamadi ($DST)."
      exit 1
    fi

    read -r -p "Mevcut Firefox profili yedekle degistirilecek. Devam? [e/H]: " onay
    case "$onay" in
      e|E) ;;
      *) echo "Iptal edildi."; exit 0 ;;
    esac

    mkdir -p "$SRC"
    ${pkgs.rsync}/bin/rsync -a --delete --info=stats1 "$DST/" "$SRC/"
    echo "Firefox yedegi geri yuklendi -> $SRC"
  '';

  nxAliases = {
    nxbt = "git -C /etc/nixos add -A && nh os boot /etc/nixos -H ${vars.hostName}";
    nxnw = "git -C /etc/nixos add -A && nh os switch /etc/nixos -H ${vars.hostName}";
    nxt = "git -C /etc/nixos add -A && nh os test /etc/nixos -H ${vars.hostName}";
    nxup = "sh -c 'cd /etc/nixos && git add -A && (git diff --cached --quiet || git commit -m \"$(date +%Y-%m-%d_%H:%M)\") && git push'";
    nxfl = "nix flake update --flake /etc/nixos";
    nxgc = "nh clean all --keep 3";
    nxls = "nixos-rebuild list-generations";
    scbk = "cp ~/.config/kglobalshortcutsrc /etc/nixos/home/kglobalshortcutsrc && echo 'KDE kisayollari /etc/nixos/home/ altina yedeklendi.'";
    scrs = "cp /etc/nixos/home/kglobalshortcutsrc ~/.config/kglobalshortcutsrc && echo 'KDE kisayollari geri yuklendi (etkili olmasi icin oturumu yeniden baslat).'";
    nx = "printf '%s\\n' 'nxbt : Yeni nesli derle ve bir sonraki acilisa (boot) hazirla' 'nxnw : Yeni nesli derle ve hemen uygula (switch)' 'nxt  : Yeni nesli boot girdisi olusturmadan test et (test)' 'nxup : /etc/nixos degisikliklerini commit edip GitHuba yedekle' 'nxfl : flake.lock icindeki tum girdileri guncelle' 'nxgc : Son 3 nesli koruyarak eski nesilleri ve cop paketleri temizle' 'nxls : Mevcut sistem nesillerini (generations) listele' 'ffbk : Firefox profilini /mnt/depo altina delta yedekle' 'ffrs : Firefox profilini /mnt/depo yedeginden geri yukle' 'scbk : KDE kisayollarini /etc/nixos/home altina yedekle' 'scrs : Yedeklenen KDE kisayollarini geri yukle'";
  };
in
{
  home.packages = [ ffbk ffrs ];

  programs.bash = {
    enable = true;
    shellAliases = nxAliases;
  };

  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      set -g fish_greeting
    '';

    shellAliases = {
      ls = "eza --icons --group-directories-first";
      ll = "eza -l --icons --group-directories-first";
      la = "eza -la --icons --group-directories-first";
      cat = "bat --paging=never";
    } // nxAliases;

    shellAbbrs = {
      g = "git";
      gs = "git status";
      ga = "git add";
      gc = "git commit";
      gp = "git push";
    };
  };

  programs.starship = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      add_newline = false;
      character = {
        success_symbol = "[❯](bold green)";
        error_symbol = "[❯](bold red)";
      };
      directory.truncation_length = 3;
    };
  };

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.eza.enable = true;
  programs.bat.enable = true;
  programs.btop.enable = true;
}
