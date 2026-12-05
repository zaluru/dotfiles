{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let

  inherit (lib) mkIf types mkOption;
  inherit (lib.zaluru) mkOpt;
  inherit (config.mine) user;
  cfg = config.mine.desktop.kde;

in
{
  config = mkIf cfg.enable {
    home-manager.users.${user.name} = {
      programs.plasma = {
        panels = [
          {
            location = "top";
            screen = cfg.panel.screen;
            height = 26;
            widgets = [
              {
                kickoff = {
                  sortAlphabetically = true;
                  icon = "nix-snowflake-white";
                };
              }
              "org.dhruv8sh.kara"
              {
                applicationTitleBar = {
                  behavior = {
                    # I have always a single instance of this wdiget on a single display
                    # Without those options it will not report the active window on a second screen etc.
                    activeTaskSource = "activeTask";
                    filterByActivity = false;
                    filterByScreen = false;
                    filterByVirtualDesktop = false;
                  };
                  mouseAreaDrag.enable = false;
                  mouseAreaClick.enable = false;
                  mouseAreaWheel.enable = false;
                  layout = {
                    elements = [ "windowTitle" ];
                    horizontalAlignment = "left";
                    showDisabledElements = "deactivated";
                    verticalAlignment = "center";
                  };
                  overrideForMaximized.enable = false;
                  titleReplacements = [
                    {
                      type = "regexp";
                      originalTitle = "^Brave Web Browser$";
                      newTitle = "Brave";
                    }
                    {
                      type = "regexp";
                      originalTitle = ''\\bDolphin\\b'';
                      newTitle = "File manager";
                    }
                  ];
                  windowTitle = {
                    font = {
                      bold = false;
                      fit = "fixedSize";
                      size = 12;
                    };
                    hideEmptyTitle = true;
                    undefinedWindowTitle = "";
                    margins = {
                      bottom = 0;
                      left = 10;
                      right = 5;
                      top = 0;
                    };
                    source = "appName";
                  };
                };
              }
              "org.kde.plasma.panelspacer"
              {
                plasmusicToolbar = {
                  panelIcon = {
                    albumCover = {
                      useAsIcon = false;
                      radius = 8;
                    };
                    icon = "view-media-track";
                  };
                  playbackSource = "auto";
                };
              }
              {
                systemTray = {
                  # To find the identifiers of the tray elements check ~/.config/plasma-org.kde.plasma.desktop-appletsrc
                  items = {
                    hidden = [
                      "steam"
                      "polychromatic-tray-applet"
                      "org.kde.plasma.clipboard"
                      "org.kde.plasma.notifications"
                      "xdg-desktop-portal-kde"
                      "Easy Effects"
                      "Bitwarden_status_icon_1"
                      "com.bitwarden.desktop"
                      "A PipeWire Graph Qt GUI Interface" # qpwgraph
                      "org.kde.plasma.mediacontrolle"
                      "remmina-icon"
                      "org.kde.plasma.mediacontroller"
                      "vicinae"
                      "org.kde.merkuro.contact.applet"
                      "Heroic Games Launcher_status_icon_1"
                      "tray-icon tray app main" # Recomplauncher

                      # Ehh electron
                      # https://github.com/electron/electron/issues/40936
                      "chrome_status_icon_1"
                    ];
                  };
                  icons = {
                    spacing = "small";
                  };
                };
              }
              {
                # How to configure: https://github.com/nix-community/plasma-manager/issues/455
                name = "org.kde.plasma.weather";
                config = {
                  WeatherStation = {
                    updateInterval = 30; # (Mins)
                    source = "${config.nix-private.plasma.weather-location}";
                  };
                  Appearance = {
                    showTemperatureInCompactMode = true;
                    showPressureInTooltip = true;
                  };
                };
              }
              {
                digitalClock = {
                  calendar.firstDayOfWeek = "monday";
                  time.format = "24h";
                };
              }
            ];
          }
        ];
        startup.desktopScript."configure_kara" = {
          # can debug with command - plasma-interactiveconsole
          # https://develop.kde.org/docs/plasma/scripting/
          # kara saves changes to ~/.config/plasma-org.kde.plasma.desktop-appletsrc
          text = ''
            function forEachWidgetInContainmentList(containmentList, callback) {
              for (const containment of containmentList) {
                for (const widget of containment.widgets()) {
                  callback(widget, containment);
                  if (widget.type === "org.kde.plasma.systemtray") {
                    const systemtrayId = widget.readConfig("SystrayContainmentId");
                    if (systemtrayId) {
                      const systrayContainment = desktopById(systemtrayId);
                      if (systrayContainment) {
                        forEachWidgetInContainmentList([systrayContainment], callback);
                      }
                    }
                  }
                }
              }
            }

            function forEachWidget(callback) {
              forEachWidgetInContainmentList(desktops(), callback);
              forEachWidgetInContainmentList(panels(), callback);
            }

            function forEachWidgetByType(type, callback) {
              forEachWidget((widget, containment) => {
                if (widget.type === type) {
                  callback(widget, containment);
                }
              });
            }

            function widgetSetProperty({ widgetType, configGroup, configKey, configValue }) {
              if (!(widgetType && configGroup && configKey)) return;

              forEachWidgetByType(widgetType, (widget) => {
                widget.currentConfigGroup = [configGroup];
                widget.writeConfig(configKey, configValue);
              });
            }

            const settings = [
              { configGroup: "general", configKey: "spacing", configValue: "0" },
              { configGroup: "general", configKey: "highlightType", configValue: "1" },
              { configGroup: "type2", configKey: "fixedLen", configValue: "20" },
              { configGroup: "type2", configKey: "template", configValue: "%d" },
              { configGroup: "ConfigDialog", configKey: "DialogWidth", configValue: "720" },
              { configGroup: "ConfigDialog", configKey: "DialogHeight", configValue: "540" },
              { configGroup: "appearance", configKey: "plasmaStyleColors", configValue: "false"},
              { configGroup: "appearance", configKey: "plasmaSemiColors", configValue: "false"},
              { configGroup: "appearance", configKey: "pColor", configValue: "107,67,178"},
              { configGroup: "appearance", configKey: "semiColor", configValue: "103,58,183"},
            ];

            for (var i = 0; i < settings.length; i++) {
              var setting = settings[i];
              widgetSetProperty({
                widgetType: "org.dhruv8sh.kara",
                configGroup: setting.configGroup,
                configKey: setting.configKey,
                configValue: setting.configValue,
              });
            }
          '';
          priority = 3;
          restartServices = [ "plasma-plasmashell" ];
        };
      };
    };
  };
}

    