{ pkgs, inputs, ... }:
let
  mkPlasmoid =
    {
      pname,
      id,
      src,
    }:
    pkgs.stdenvNoCC.mkDerivation {
      inherit pname src;
      version = src.shortRev or "unstable";
      dontBuild = true;
      installPhase = ''
        runHook preInstall
        mkdir -p "$out/share/plasma/plasmoids/${id}"
        cp -r contents metadata.json "$out/share/plasma/plasmoids/${id}/"
        if [ -d translate ]; then
          cp -r translate "$out/share/plasma/plasmoids/${id}/"
        fi
        runHook postInstall
      '';
    };

  takbir = mkPlasmoid {
    pname = "plasmoid-takbir";
    id = "com.github.abdulrahman-103.takbir";
    src = inputs.plasmoid-takbir;
  };

  advanced-desktop-indicator = mkPlasmoid {
    pname = "plasmoid-advanced-desktop-indicator";
    id = "com.github.dualitykyle.advancedindicator";
    src = inputs.plasmoid-advanced-indicator;
  };

  advanced-weather-widget = mkPlasmoid {
    pname = "plasmoid-advanced-weather-widget";
    id = "org.kde.plasma.advanced-weather-widget";
    src = inputs.plasmoid-advanced-weather;
  };

  plasma-drawer = pkgs.stdenvNoCC.mkDerivation {
    pname = "plasmoid-plasma-drawer";
    version = inputs.plasmoid-plasma-drawer.shortRev or "unstable";
    src = inputs.plasmoid-plasma-drawer;
    nativeBuildInputs = [ pkgs.python3 ];
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      mkdir -p "$out/share/plasma/plasmoids/p-connor.plasma-drawer"
      cp -r contents "$out/share/plasma/plasmoids/p-connor.plasma-drawer/"
      if [ -f metadata.json ]; then
        cp metadata.json "$out/share/plasma/plasmoids/p-connor.plasma-drawer/"
      else
        python3 - "$out/share/plasma/plasmoids/p-connor.plasma-drawer/metadata.json" <<'EOF'
      import configparser, json, sys

      cp = configparser.ConfigParser(interpolation=None)
      cp.optionxform = str
      cp.read("metadata.desktop", encoding="utf-8")
      s = cp["Desktop Entry"]

      kplugin = {
          "Authors": [{"Email": s.get("X-KDE-PluginInfo-Email", ""), "Name": s.get("X-KDE-PluginInfo-Author", "")}],
          "Category": s.get("X-KDE-PluginInfo-Category", ""),
          "Icon": s.get("Icon", ""),
          "Id": s.get("X-KDE-PluginInfo-Name", "p-connor.plasma-drawer"),
          "Version": s.get("X-KDE-PluginInfo-Version", ""),
          "Website": s.get("X-KDE-PluginInfo-Website", ""),
      }
      for k, v in s.items():
          if k == "Name" or k.startswith("Name[") or k == "Comment" or k.startswith("Comment["):
              out_k = k.replace("Comment", "Description", 1)
              kplugin[out_k] = v

      meta = {
          "KPackageStructure": "Plasma/Applet",
          "KPlugin": kplugin,
          "X-Plasma-API-Minimum-Version": s.get("X-Plasma-API-Minimum-Version", "6.0"),
      }
      if "X-Plasma-Provides" in s:
          meta["X-Plasma-Provides"] = s["X-Plasma-Provides"]

      with open(sys.argv[1], "w", encoding="utf-8") as f:
          json.dump(meta, f, indent=4, ensure_ascii=False)
      EOF
      fi
      if [ -d translate ]; then
        cp -r translate "$out/share/plasma/plasmoids/p-connor.plasma-drawer/"
      fi
      runHook postInstall
    '';
  };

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
  home.packages = [
    # 3. parti KDE Plasma widget'ları (Panel Colorizer plasma-manager ile otomatik kurulur)
    takbir
    advanced-desktop-indicator
    advanced-weather-widget
    plasma-drawer

    # İkon ve imleç temaları
    yamis-icon-theme
    pkgs.papirus-icon-theme
    pkgs.vimix-cursors
  ];

  # Özel renk şeması
  xdg.dataFile."color-schemes/Nothing.colors".source = ./color-schemes/Nothing.colors;
}
