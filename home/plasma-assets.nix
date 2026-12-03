{ pkgs, inputs, ... }:
let
  desktop2json = pkgs.writeText "desktop2json.py" ''
    import configparser, json, sys
    cp = configparser.ConfigParser(interpolation=None)
    cp.optionxform = str
    cp.read("metadata.desktop", encoding="utf-8")
    s = cp["Desktop Entry"]
    kp = {
        "Authors": [{"Email": s.get("X-KDE-PluginInfo-Email", ""), "Name": s.get("X-KDE-PluginInfo-Author", "")}],
        "Category": s.get("X-KDE-PluginInfo-Category", ""),
        "Icon": s.get("Icon", ""),
        "Id": s.get("X-KDE-PluginInfo-Name", ""),
        "Version": s.get("X-KDE-PluginInfo-Version", ""),
        "Website": s.get("X-KDE-PluginInfo-Website", ""),
    }
    for k, v in s.items():
        if k in ("Name", "Comment") or k.startswith(("Name[", "Comment[")):
            kp[k.replace("Comment", "Description", 1)] = v
    meta = {
        "KPackageStructure": "Plasma/Applet",
        "KPlugin": kp,
        "X-Plasma-API-Minimum-Version": s.get("X-Plasma-API-Minimum-Version", "6.0"),
    }
    if "X-Plasma-Provides" in s:
        meta["X-Plasma-Provides"] = s["X-Plasma-Provides"]
    with open(sys.argv[1], "w", encoding="utf-8") as f:
        json.dump(meta, f, indent=4, ensure_ascii=False)
  '';

  mkPlasmoid = { pname, id, src }:
    pkgs.stdenvNoCC.mkDerivation {
      inherit pname src;
      version = src.shortRev or "unstable";
      nativeBuildInputs = [ pkgs.python3 ];
      dontBuild = true;
      installPhase = ''
        runHook preInstall
        dst="$out/share/plasma/plasmoids/${id}"
        mkdir -p "$dst"
        cp -r contents "$dst/"
        if [ -f metadata.json ]; then
          cp metadata.json "$dst/"
        else
          python3 ${desktop2json} "$dst/metadata.json"
        fi
        [ -d translate ] && cp -r translate "$dst/"
        runHook postInstall
      '';
    };

  plasmoids = map mkPlasmoid [
    { pname = "plasmoid-takbir";                     id = "com.github.abdulrahman-103.takbir";        src = inputs.plasmoid-takbir; }
    { pname = "plasmoid-advanced-desktop-indicator"; id = "com.github.dualitykyle.advancedindicator"; src = inputs.plasmoid-advanced-indicator; }
    { pname = "plasmoid-advanced-weather-widget";    id = "org.kde.plasma.advanced-weather-widget";   src = inputs.plasmoid-advanced-weather; }
    { pname = "plasmoid-plasma-drawer";              id = "p-connor.plasma-drawer";                   src = inputs.plasmoid-plasma-drawer; }
  ];

  yamis-icon-theme = pkgs.stdenvNoCC.mkDerivation {
    pname = "yamis-icon-theme";
    version = inputs.yamis-icons.shortRev or "unstable";
    src = inputs.yamis-icons;
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      mkdir -p "$out/share/icons/YAMIS"
      cp -r ./* "$out/share/icons/YAMIS/"
      runHook postInstall
    '';
  };
in
{
  home.packages = plasmoids ++ [
    yamis-icon-theme
    pkgs.papirus-icon-theme # YAMIS'in miras aldığı yedek ikon seti
    pkgs.vimix-cursors
  ];

  xdg.dataFile."color-schemes/Nothing.colors".source = ./color-schemes/Nothing.colors;
}
