{ pkgs, ... }:
{
  imports = [ ./plasma-assets.nix ];

  programs.plasma = {
    enable = true;

    # ==========================================
    # Görünüm ve Tema
    # ==========================================
    workspace = {
      colorScheme = "Nothing";
      theme = "darkly";
      widgetStyle = "Darkly";
      iconTheme = "YAMIS";
      cursor.theme = "Vimix-white-cursors";
      wallpaper = "${pkgs.kdePackages.plasma-workspace-wallpapers}/share/wallpapers/Mountain";
      windowDecorations = {
        library = "org.kde.breeze";
        theme = "Esinti";
      };
    };

    # ==========================================
    # Sanal Masaüstleri (KWin)
    # ==========================================
    kwin = {
      virtualDesktops = {
        number = 3;
        rows = 1;
      };
    };

    # ==========================================
    # Paneller ve Widget / Applet Düzeni
    # ==========================================
    panels = [
      # --- Üst Panel ---
      {
        location = "top";
        height = 32;
        floating = false;
        widgets = [
          {
            name = "luisbocanegra.panel.colorizer";
            config = {
              General = {
                hideWidget = true;
              };
            };
          }
          {
            name = "com.github.dualitykyle.advancedindicator";
            config = {
              General = {
                leftClickAction = "goto";
                middleClickAction = "desktop";
                navigationWrap = false;
              };
              Minimal = {
                minimalColorMode = "custom";
                minimalPanelScale = 0.5;
                minimalPillLength = 2.5;
                minimalScaleWithPanel = true;
                minimalSpacing = 4;
                minimalStyle = "pills";
              };
            };
          }
          {
            name = "com.github.abdulrahman-103.takbir";
            config = {
              General = {
                city = "Ankara";
                country = "Turkiye";
                hourFormat = false;
                languageIndex = 2;
                method = 10;
                notifications = false;
              };
            };
          }
          {
            name = "org.kde.plasma.advanced-weather-widget";
            config = {
              General = {
                # Şehir merkezi (kasıtlı olarak düşük hassasiyet)
                altitude = 938;
                countryCode = "TR";
                latitude = 39.92;
                longitude = 32.85;
                locationName = "Ankara, Türkiye";
                timezone = "Europe/Istanbul";
                weatherProvider = "bbc";
                panelSimpleIconStyle = "colorful";
                panelSimpleTempShadowColor = "#ffffffff";
                panelSimpleTempShadowIntensity = 0.1;
                simpleFontSizeManual = 16;
                simpleFontSizeMode = "manual";
                simpleIconSizeMode = "auto";
                simplePanelDim = 24;
                simplePanelLargeDim = 32;
                widgetDefaultTab = "forecast";
                widgetLayoutMode = "simple";
                widgetMinWidth = 610;
                widgetMinWidthMode = "manual";
                widgetTabOrder = "details;forecast;history;radar";
                widgetTabsPosition = "bottom";
                widgetVisibleTabs = "details;forecast;history";
              };
            };
          }
          "org.kde.plasma.panelspacer"
          "org.kde.plasma.marginsseparator"
          {
            digitalClock = {
              date.position = "besideTime";
              time.showSeconds = "always";
            };
          }
          "org.kde.plasma.panelspacer"
          {
            systemTray.items = {
              shown = [
                "steam"
                "org.kde.plasma.notifications"
                "org.kde.plasma.volume"
                "org.kde.plasma.clipboard"
                "org.kde.plasma.mediacontroller"
              ];
              hidden = [
                "org.kde.plasma.networkmanagement"
                "org.kde.kdeconnect"
                "org.kde.plasma.brightness"
                "org.kde.plasma.keyboardlayout"
                "org.kde.plasma.devicenotifier"
              ];
              extra = [
                "org.kde.plasma.cameraindicator"
                "org.kde.kscreen"
                "org.kde.plasma.keyboardindicator"
                "org.kde.plasma.notifications"
                "org.kde.plasma.volume"
                "org.kde.plasma.manage-inputmethod"
                "org.kde.plasma.clipboard"
                "org.kde.plasma.mediacontroller"
                "org.kde.plasma.networkmanagement"
                "org.kde.kdeconnect"
                "org.kde.plasma.brightness"
                "org.kde.plasma.keyboardlayout"
                "org.kde.plasma.devicenotifier"
              ];
            };
          }
          {
            name = "p-connor.plasma-drawer";
            config = {
              General = {
                appIconSize = 192;
                backgroundOpacity = 0;
                showSystemActionLabels = true;
                systemActionIconSize = 64;
              };
            };
          }
        ];
      }

      # --- Alt Dock Paneli ---
      {
        location = "bottom";
        height = 64;
        floating = false;
        lengthMode = "fit";
        hiding = "dodgewindows";
        widgets = [
          {
            iconTasks = {
              launchers = [
                "applications:systemsettings.desktop"
                "preferred://filemanager"
                "applications:firefox.desktop"
              ];
            };
          }
        ];
      }
    ];

    # ==========================================
    # Kısayollar (kglobalshortcutsrc)
    # ==========================================
    shortcuts = {
      kwin = {
        "Overview" = [
          "Meta"
          "Meta+W"
        ];
        "Show Desktop" = [ ];
        "Switch to Desktop 1" = [
          "Ctrl+F1"
          "Meta+1"
          "Meta+F1"
        ];
        "Switch to Desktop 2" = [
          "Ctrl+F2"
          "Meta+2"
          "Meta+F2"
        ];
        "Switch to Desktop 3" = [
          "Ctrl+F3"
          "Meta+3"
          "Meta+F3"
        ];
        "Window Close" = "Meta+Q";
        "Window to Desktop 1" = "Meta+!";
        "Window to Desktop 2" = "Meta+'";
        "Window to Desktop 3" = "Meta+^";
      };

      plasmashell = {
        "activate application launcher" = "Alt+F1";
        "activate task manager entry 1" = [ ];
        "activate task manager entry 2" = [ ];
        "activate task manager entry 3" = [ ];
        "activate task manager entry 4" = [ ];
        "activate task manager entry 5" = [ ];
        "activate task manager entry 6" = [ ];
        "activate task manager entry 7" = [ ];
        "activate task manager entry 8" = [ ];
        "activate task manager entry 9" = [ ];
        "manage activities" = [ ];
        "next activity" = "Meta+A";
        "previous activity" = "Meta+Shift+A";
      };
    };

    # ==========================================
    # Ek KDE / KWin / Güç / Fare Ayarları
    # ==========================================
    configFile = {
      kdeglobals = {
        General.AccentColor = "61,174,233";
        KDE = {
          AnimationDurationFactor = 0.75;
          contrast = 4;
          frameContrast = 0.2;
        };
      };

      kwinrc = {
        "Effect-overview".FilterWindows = false;
        "Effect-slide" = {
          HorizontalGap = 0;
          SlideBackground = false;
          VerticalGap = 0;
        };
        "Script-desktopchangeosd" = {
          PopupHideDelay = 200;
          TextOnly = true;
        };
        Xwayland.Scale = 1;
      };

      kcminputrc."Libinput][9610][8229][Glorious Model D- Wireless" = {
        PointerAccelerationProfile = 1;
      };

      powerdevilrc."AC][SuspendAndShutdown" = {
        AutoSuspendAction = 0;
        PowerButtonAction = 64;
      };
    };
  };
}
