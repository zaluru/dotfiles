{
  lib,
  config,
  ...
}:
let

  inherit (config.mine) user;
  inherit (lib) mkEnableOption mkIf;
  cfg = config.mine.apps.vicinae;

in
{
  options.mine.apps.vicinae = {
    enable = mkEnableOption "Enable vicinae - high performance launcher.";
  };

  config = mkIf cfg.enable {
    home-manager.users.${user.name} = {
      programs.vicinae = {
        enable = true;
        systemd = {
          enable = true;
          autoStart = true;
        };

        mutableSettings = true;
        settings = {

          close_on_focus_loss = true;
          activate_on_single_click = false;
          theme = {
            dark = {
              name = "oxocarbon-dark-oled";
            };
          };
          launcher_window = {
            opacity = 0.8;
            compact_mode = {
              enabled = false;
            };
          };
          providers = {
            browser-extension = {
              enabled = true;
              entrypoints = {
                browse-tabs = {
                  enabled = false;
                };
              };
            };
            core = {
              entrypoints = {
                report-bug = {
                  enabled = false;
                };
                sponsor = {
                  enabled = false;
                };
              };
            };
            developer = {
              enabled = false;
              entrypoints = {
                create = {
                  enabled = true;
                };
              };
            };
            font = {
              enabled = true;
            };
            snippets = {
              preferences = {
                enabled = true;
                undo = true;
                layout = "";
                prePasteDelay = "0";
                keyDelay = "2";
              };
            };
            system = {
              entrypoints = {
                browse-apps = {
                  enabled = false;
                };
              };
            };
          };

        };
      };

      xdg.dataFile = {
        "vicinae/themes".source = ./themes;
      };
    };
  };
}
