{ pkgs, ... }:
let
  mkScript = name: runtimeInputs: text:
    pkgs.writeShellApplication { inherit name runtimeInputs text; };

  ffDeps = with pkgs; [ coreutils procps rsync util-linux ];
  ffPreamble = ''
    SRC="$HOME/.config/mozilla/firefox"
    DST="/mnt/depo/yedek/firefox"
    if pgrep -x firefox >/dev/null || pgrep -x .firefox-wrappe >/dev/null; then
      echo "Hata: Islem oncesi Firefox'u kapat."
      exit 1
    fi
    if ! mountpoint -q /mnt/depo; then
      echo "Hata: /mnt/depo bagli degil."
      exit 1
    fi
  '';

  ffbk = mkScript "ffbk" ffDeps ''
    ${ffPreamble}
    [ -d "$SRC" ] || { echo "Hata: Profil bulunamadi ($SRC)."; exit 1; }
    mkdir -p "$DST"
    rsync -a --delete --info=stats1 \
      --exclude={'cache2/','startupCache/','shader-cache/','minidumps/','Crash Reports/','*.sqlite-wal','*.sqlite-shm','lock','.parentlock'} \
      "$SRC/" "$DST/"
    echo "Firefox delta yedegi tamamlandi -> $DST"
  '';

  ffrs = mkScript "ffrs" ffDeps ''
    ${ffPreamble}
    [ -d "$DST" ] || { echo "Hata: Yedek bulunamadi ($DST)."; exit 1; }
    read -r -p "Mevcut Firefox profili yedekle degistirilecek. Devam? [e/H]: " onay
    [[ "$onay" =~ ^[eE]$ ]] || { echo "Iptal edildi."; exit 0; }
    mkdir -p "$SRC"
    rsync -a --delete --info=stats1 "$DST/" "$SRC/"
    echo "Firefox yedegi geri yuklendi -> $SRC"
  '';

  nxup = mkScript "nxup" (with pkgs; [ coreutils git gh ]) ''
    cd /etc/nixos
    git add -A
    if git diff --cached --quiet; then
      echo "Commit edilecek degisiklik yok."
    else
      git commit -m "''${*:-$(date +%Y-%m-%d_%H:%M)}"
    fi
    git push
  '';
in
{
  home.packages = [ ffbk ffrs nxup ];
}
