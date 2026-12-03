{ pkgs, ... }:
let
  ffProfile = "$HOME/.config/mozilla/firefox";
  ffBackup = "/mnt/depo/yedek/firefox";

  firefoxRunning = "pgrep -x firefox >/dev/null || pgrep -x .firefox-wrappe >/dev/null";

  # Firefox profilini /mnt/depo altına delta yedekle
  ffbk = pkgs.writeShellApplication {
    name = "ffbk";
    runtimeInputs = with pkgs; [
      coreutils
      procps
      rsync
      util-linux
    ];
    text = ''
      SRC="${ffProfile}"
      DST="${ffBackup}"

      if ${firefoxRunning}; then
        echo "Hata: Yedek almadan once Firefox'u kapat."
        exit 1
      fi

      if ! mountpoint -q /mnt/depo; then
        echo "Hata: /mnt/depo bagli degil."
        exit 1
      fi

      if [ ! -d "$SRC" ]; then
        echo "Hata: Firefox profil klasoru bulunamadi ($SRC)."
        exit 1
      fi

      mkdir -p "$DST"
      rsync -a --delete --info=stats1 \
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
  };

  # Firefox profilini /mnt/depo yedeğinden geri yükle
  ffrs = pkgs.writeShellApplication {
    name = "ffrs";
    runtimeInputs = with pkgs; [
      coreutils
      procps
      rsync
      util-linux
    ];
    text = ''
      SRC="${ffProfile}"
      DST="${ffBackup}"

      if ${firefoxRunning}; then
        echo "Hata: Geri yuklemeden once Firefox'u kapat."
        exit 1
      fi

      if ! mountpoint -q /mnt/depo; then
        echo "Hata: /mnt/depo bagli degil."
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
      rsync -a --delete --info=stats1 "$DST/" "$SRC/"
      echo "Firefox yedegi geri yuklendi -> $SRC"
    '';
  };

  # /etc/nixos değişikliklerini commit edip push et.
  # Kullanım: nxup                 -> mesaj olarak tarih/saat
  #           nxup "plasma: tema"  -> verilen mesaj
  nxup = pkgs.writeShellApplication {
    name = "nxup";
    runtimeInputs = with pkgs; [
      coreutils
      git
      gh
    ];
    text = ''
      cd /etc/nixos
      git add -A
      if git diff --cached --quiet; then
        echo "Commit edilecek degisiklik yok."
      else
        git commit -m "''${*:-$(date +%Y-%m-%d_%H:%M)}"
      fi
      git push
    '';
  };
in
{
  home.packages = [
    ffbk
    ffrs
    nxup
  ];
}
