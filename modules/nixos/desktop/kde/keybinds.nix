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
        # You can find shortcuts names in ~/.config/kglobalshortcutsrc
        shortcuts = {
          kwin = {
            "Window Close" = "Meta+Shift+C";
            "view_actual_size" = "Meta+0";

            "Window to Desktop 1" = "Meta+!";
            "Window to Desktop 2" = "Meta+@";
            "Window to Desktop 3" = "Meta+#";
            "Window to Desktop 4" = "Meta+$";
            "Window to Desktop 5" = "Meta+%";
            "Window to Desktop 6" = "Meta+^";
            "Window to Desktop 7" = "Meta+&";
            "Window to Desktop 8" = "Meta+*";
            "Window to Desktop 9" = "Meta+(";
            "Window to Desktop 10" = "Meta+)";

            "Switch to Desktop 1" = "Meta+1";
            "Switch to Desktop 2" = "Meta+2";
            "Switch to Desktop 3" = "Meta+3";
            "Switch to Desktop 4" = "Meta+4";
            "Switch to Desktop 5" = "Meta+5";
            "Switch to Desktop 6" = "Meta+6";
            "Switch to Desktop 7" = "Meta+7";
            "Switch to Desktop 8" = "Meta+8";
            "Switch to Desktop 9" = "Meta+9";
            "Switch to Desktop 10" = "Meta+0";

            "Show Desktop" = [ ];
            # TODO: seems to be breaking tiling with krohnkite currently :C
            #"Window On All Desktops" = "Meta+Shift+D";
            "Window On All Desktops" = [ ];

            "KrohnkiteBTreeLayout" = [ ];
            "KrohnkiteColumnsLayout" = [ ];
            "KrohnkiteDecrease" = [ ];
            "KrohnkiteFloatAll" = "Meta+Shift+F";
            "KrohnkiteFloatingLayout" = [ ];
            "KrohnkiteFocusDown" = "Meta+J";
            "KrohnkiteFocusLeft" = "Meta+H";
            "KrohnkiteFocusNext" = [ ];
            "KrohnkiteFocusPrev" = "Meta+\\";
            "KrohnkiteFocusRight" = [ ];
            "KrohnkiteFocusUp" = "Meta+K";
            "KrohnkiteGrowHeight" = "Meta+Ctrl+J";
            "KrohnkiteIncrease" = "Meta+I";
            "KrohnkiteMonocleLayout" = "Meta+M";
            "KrohnkiteNextLayout" = "Meta+\\\\";
            "KrohnkitePreviousLayout" = "Meta+|";
            "KrohnkiteQuarterLayout" = [ ];
            "KrohnkiteRotate" = [ ];
            "KrohnkiteRotatePart" = [ ];
            "KrohnkiteSetMaster" = "Meta+Return";
            "KrohnkiteShiftDown" = "Meta+Shift+J";
            "KrohnkiteShiftLeft" = "Meta+Shift+H";
            "KrohnkiteShiftRight" = "Meta+Shift+L";
            "KrohnkiteShiftUp" = "Meta+Shift+K";
            "KrohnkiteShrinkHeight" = "Meta+Ctrl+K";
            "KrohnkiteShrinkWidth" = "Meta+Ctrl+H";
            "KrohnkiteSpiralLayout" = [ ];
            "KrohnkiteSpreadLayout" = [ ];
            "KrohnkiteStackedLayout" = [ ];
            "KrohnkiteStairLayout" = [ ];
            "KrohnkiteTileLayout" = [ ];
            "KrohnkiteToggleFloat" = "Meta+F";
            "KrohnkiteTreeColumnLayout" = [ ];
            "KrohnkitegrowWidth" = "Meta+Ctrl+L";
          };

          plasmashell = {
            "activate task manager entry 1" = [ ];
            "activate task manager entry 2" = [ ];
            "activate task manager entry 3" = [ ];
            "activate task manager entry 4" = [ ];
            "activate task manager entry 5" = [ ];
            "activate task manager entry 6" = [ ];
            "activate task manager entry 7" = [ ];
            "activate task manager entry 8" = [ ];
            "activate task manager entry 9" = [ ];
            "activate task manager entry 10" = [ ];

            "activate application launcher" = [ ];
          };

          kaccess = {
            "Toggle Screen Reader On and Off" = [ ];
          };

          "services/Alacritty.desktop" = {
            "New" = "Meta+Shift+Return";
          };

          "services/org.kde.krunner.desktop" = {
            "_launch" = if cfg.launcher == "krunner" then "Meta+D" else "";
          };
          "services/vicinae.desktop" = {
            "toggle" = if cfg.launcher == "vicinae" then "Meta+D" else "";
          };

        };
      };
    };
  };
}
