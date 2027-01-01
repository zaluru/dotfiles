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
  options.mine.desktop.kde = {
    enable = mkOpt types.bool false "KDE";
    panel = mkOption {
      default = { };
      description = "Options for the kde panel";
      type = types.submodule {
        options = {
          screen =
            mkOpt types.int 0
              "Choose on which screen the panel will be displayed, defaults to screen 0";
        };
      };
    };

    launcher = mkOption {
      default = "krunner";
      description = "Choose the application launcher: 'krunner' or 'vicinae'";
      type = types.enum [
        "krunner"
        "vicinae"
      ];
    };

    wallpaper = mkOpt (types.listOf types.str) [
      "${builtins.toString (
        inputs.nix-private-config + /media/wallpapers/urushi_lacker/Katsushika_Hokusai_x_Hatsune_Miku.jpg
      )}"
      "${builtins.toString (
        inputs.nix-private-config + /media/wallpapers/arca.live-b-tsfiction-104052638.png
      )}"
    ] "List of paths to wallpapers";
  };

  config = mkIf cfg.enable {
    environment = {
      # Disable baloo indexing - used by KDE apps, i had terrible performance with this enabled, also I don't need it
      etc."xdg/baloofilerc".source = (pkgs.formats.ini { }).generate "baloorc" {
        "Basic Settings" = {
          "Indexing-Enabled" = false;
        };
      };

      systemPackages = [
        pkgs.xsettingsd # Required for proper cursor on xwayland apps https://discourse.nixos.org/t/system-cursor-theme-and-scaling-not-being-followed-by-some-apps-system-packages-flatpak/49917/13
        pkgs.xrdb # Required for proper cursor on xwayland apps https://discourse.nixos.org/t/system-cursor-theme-and-scaling-not-being-followed-by-some-apps-system-packages-flatpak/49917/13
        pkgs.kdePackages.partitionmanager # Does not seem to work when installed to users home manager, related issue https://github.com/NixOS/nixpkgs/issues/273659
        pkgs.kdePackages.keepsecret
      ];

      plasma6.excludePackages = with pkgs.kdePackages; [
        konsole
        elisa
        gwenview
        okular
        kate
        khelpcenter
        baloo-widgets
        discover
        #spectacle
        #ark
      ];
    };

    services.desktopManager.plasma6.enable = true;

    # Removes personal information management tools like Merkuro Contacts/Calendar/Mail
    programs.kde-pim.enable = false;

    home-manager.sharedModules = [ inputs.plasma-manager.homeModules.plasma-manager ];

    home-manager.users.${user.name} = {

      # Required for proper cursor on xwayland apps https://www.reddit.com/r/NixOS/comments/1htxgly/steam_not_using_cursor_theme/
      home.file.".local/share/icons/default".source =
        "${pkgs.kdePackages.breeze}/share/icons/breeze_cursors";

      xdg.portal = {
        enable = true;
        config.kde = {
          default = [ "kde" ];
          "org.freedesktop.portal.FileChooser" = [ "kde" ];
          "org.freedesktop.portal.OpenURI" = [ "kde" ];
        };
        extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
      };

      qt = {
        enable = true;
        platformTheme.name = "kde";
      };

      services.gpg-agent = {
        pinentry = {
          package = pkgs.pinentry-qt;
          program = "pinentry-qt";
        };
      };

      xdg.configFile = {
        "plasma-workspace/env/session-variables.sh".text = ''
          export GDK_BACKEND=wayland,x11
          export QT_QPA_PLATFORM=wayland;xcb
          #export SDL_VIDEODRIVER=wayland # Disable this for gamescope though - https://github.com/NixOS/nixpkgs/issues/162562#issuecomment-1523177264
          export CLUTTER_BACKEND=wayland
          export MOZ_ENABLE_WAYLAND=1
          export ANKI_WAYLAND=1
          export NIXOS_OZONE_WL=1
          export GTK_USE_PORTAL=1
        '';

        # Remove titlebar
        "breezerc" = {
          force = true;
          text = ''
            [Windeco Exception 0]
            BorderSize=0
            Enabled=true
            ExceptionPattern=.*
            ExceptionType=0
            HideTitleBar=true
            Mask=0
          '';
        };
      };

      # TODO: https://github.com/nix-community/plasma-manager/issues/419
      home.packages = with pkgs; [
        pkgs.exfatprogs # Required for partitionmanager to support exfat
        pkgs.unstable.klassy
        pkgs.kdePackages.qtmultimedia # For animated wallpapers with smart-video-wallpaper-reborn
        pkgs.kdePackages.isoimagewriter
        inputs.nixos-splash-plasma6.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];

      # TODO: disable desktop icons when this is completed - https://github.com/nix-community/plasma-manager/issues/117
      # TODO: gtkrc problem - https://github.com/nix-community/plasma-manager/issues/472
      programs = {
        plasma = {
          enable = true;
          workspace = {
            lookAndFeel = "org.kde.breezedark.desktop";
            colorScheme = "OxocarbonBreezeDark";
            splashScreen = {
              engine = "KSplashQML";
              theme = "NixOS-Splash-Plasma6";
            };
            inherit (cfg) wallpaper;
          };
          kscreenlocker.appearance = {
            wallpaper = builtins.head cfg.wallpaper; # This option currently does not support a list of wallpapers for every screen
          };
          kwin.virtualDesktops.names = [
            "1"
            "2"
            "3"
            "4"
            "5"
            "6"
            "7"
            "8"
            "9"
          ];
          configFile = {
            # Keyboard layout
            "kxkbrc"."Layout"."LayoutList" = "pl";
            "kxkbrc"."Layout"."Use" = true;

            # Notifications
            "plasmanotifyrc"."Notifications"."PopupPosition" = "TopRight";

            # Dolphin
            "dolphinrc"."DetailsMode"."PreviewSize" = 16;
            "dolphinrc"."DetailsMode"."SidePadding" = 0;
            "dolphinrc"."General/$i"."Version[$i]" = 202;
            "dolphinrc"."KFileDialog Settings"."Places Icons Auto-resize" = false;
            "dolphinrc"."KFileDialog Settings"."Places Icons Static Size" = 22;
            "dolphinrc"."PreviewSettings"."Plugins" =
              "mltpreview,appimagethumbnail,audiothumbnail,comicbookthumbnail,djvuthumbnail,ebookthumbnail,exrthumbnail,imagethumbnail,jpegthumbnail,kraorathumbnail,opendocumentthumbnail,svgthumbnail,windowsexethumbnail,windowsimagethumbnail,directorythumbnail";

            # File dialog options
            "kdeglobals"."KFileDialog Settings"."Allow Expansion" = false;
            "kdeglobals"."KFileDialog Settings"."Automatically select filename extension" = true;
            "kdeglobals"."KFileDialog Settings"."Breadcrumb Navigation" = false;
            "kdeglobals"."KFileDialog Settings"."Decoration position" = 2;
            "kdeglobals"."KFileDialog Settings"."LocationCombo Completionmode" = 5;
            "kdeglobals"."KFileDialog Settings"."PathCombo Completionmode" = 5;
            "kdeglobals"."KFileDialog Settings"."Show Bookmarks" = false;
            "kdeglobals"."KFileDialog Settings"."Show Full Path" = false;
            "kdeglobals"."KFileDialog Settings"."Show Inline Previews" = true;
            "kdeglobals"."KFileDialog Settings"."Show Preview" = false;
            "kdeglobals"."KFileDialog Settings"."Show Speedbar" = true;
            "kdeglobals"."KFileDialog Settings"."Show hidden files" = false;
            "kdeglobals"."KFileDialog Settings"."Sort by" = "Name";
            "kdeglobals"."KFileDialog Settings"."Sort directories first" = true;
            "kdeglobals"."KFileDialog Settings"."Sort hidden files last" = false;
            "kdeglobals"."KFileDialog Settings"."Sort reversed" = false;
            "kdeglobals"."KFileDialog Settings"."Speedbar Width" = 140;
            "kdeglobals"."KFileDialog Settings"."View Style" = "DetailTree";

            # Another baloo disabling just to be sure
            "baloofilerc"."Basic Settings"."Indexing-Enabled" = false;

            # Mouse
            "kcminputrc"."Libinput/5426/138/Razer Razer Viper Mini"."PointerAcceleration" = 0.000;
            "kcminputrc"."Libinput/5426/138/Razer Razer Viper Mini"."PointerAccelerationProfile" = 1;

            # Look and feel
            "kdeglobals"."General"."AccentColor" = "73,43,91";
            "kdeglobals"."KDE"."AnimationDurationFactor" = 0.17677669529663687;
            "kdeglobals"."KDE"."ShowDeleteCommand" = false;
            "kdeglobals"."General"."UseSystemBell" = true;
            "kdeglobals"."PreviewSettings"."MaximumRemoteSize" = 0; # Not sure what that is
            "kwinrc"."Effect-slide"."SlideBackground" = false;
            "kwinrc"."Effect-translucency"."MoveResize" = 63;
            "kwinrc"."Plugins"."shakecursorEnabled" = false; # Enlarges the cursor when shaking
            "kwinrc"."Plugins"."desktopchangeosdEnabled" = false; # Displa

            # Enable klassy for borders
            "kwinrc"."org.kde.kdecoration2"."theme" = "Klassy";
            # Configure ~/.config/Klassy

            # Terminal application
            "kdeglobals"."General"."TerminalApplication" = "alacritty";
            "kdeglobals"."General"."TerminalService" = "Alacritty.desktop";

            "kiorc"."Confirmations"."ConfirmDelete" = true;
            "kiorc"."Confirmations"."ConfirmEmptyTrash" = true;
            "kiorc"."Confirmations"."ConfirmTrash" = false;
            "kiorc"."Executable scripts"."behaviourOnLaunch" = "alwaysAsk";

            # Screen locker
            "kscreenlockerrc"."Daemon"."Autolock" = false;
            "kscreenlockerrc"."Daemon"."Timeout" = 0;

            "kservicemenurc"."Show"."RunGhosttyDir" = true;
            "kservicemenurc"."Show"."forgetfileitemaction" = true;
            "kservicemenurc"."Show"."installFont" = true;
            "kservicemenurc"."Show"."kactivitymanagerd_fileitem_linking_plugin" = true;
            "kservicemenurc"."Show"."runInKonsole" = true;
            "kservicemenurc"."Show"."tagsfileitemaction" = true;
            "ksmserverrc"."General"."loginMode" = "emptySession";

            # krunner
            "krunnerrc"."General"."FreeFloating" = true;
            "krunnerrc"."General"."ActivateWhenTypingOnDesktop" = false;
            "krunnerrc"."Plugins"."baloosearchEnabled" = false;
            "krunnerrc"."Plugins"."browserhistoryEnabled" = false;
            "krunnerrc"."Plugins"."browsertabsEnabled" = false;
            "krunnerrc"."Plugins"."calculatorEnabled" = false;
            "krunnerrc"."Plugins"."helprunnerEnabled" = false;
            "krunnerrc"."Plugins"."krunner_appstreamEnabled" = false;
            "krunnerrc"."Plugins"."krunner_bookmarksrunnerEnabled" = false;
            "krunnerrc"."Plugins"."krunner_charrunnerEnabled" = false;
            "krunnerrc"."Plugins"."krunner_dictionaryEnabled" = false;
            "krunnerrc"."Plugins"."krunner_katesessionsEnabled" = false;
            "krunnerrc"."Plugins"."krunner_killEnabled" = false;
            "krunnerrc"."Plugins"."krunner_konsoleprofilesEnabled" = false;
            "krunnerrc"."Plugins"."krunner_kwinEnabled" = false;
            "krunnerrc"."Plugins"."krunner_placesrunnerEnabled" = false;
            "krunnerrc"."Plugins"."krunner_plasma-desktopEnabled" = false;
            "krunnerrc"."Plugins"."krunner_powerdevilEnabled" = false;
            "krunnerrc"."Plugins"."krunner_recentdocumentsEnabled" = false;
            "krunnerrc"."Plugins"."krunner_sessionsEnabled" = false;
            "krunnerrc"."Plugins"."krunner_shellEnabled" = false;
            "krunnerrc"."Plugins"."krunner_spellcheckEnabled" = false;
            "krunnerrc"."Plugins"."krunner_webshortcutsEnabled" = false;
            "krunnerrc"."Plugins"."locationsEnabled" = false;
            "krunnerrc"."Plugins"."org.kde.activities2Enabled" = false;
            "krunnerrc"."Plugins"."org.kde.datetimeEnabled" = false;
            "krunnerrc"."Plugins"."unitconverterEnabled" = false;
            "krunnerrc"."Plugins"."windowsEnabled" = false;

            # Single virtual desktops row
            "kwinrc"."Desktops"."Rows" = 1;
          };
          dataFile = {
            "dolphin/view_properties/global/.directory"."Dolphin"."SortOrder" = 1;
            "dolphin/view_properties/global/.directory"."Dolphin"."SortRole" = "creationtime";
            "dolphin/view_properties/global/.directory"."Dolphin"."ViewMode" = 1;
            "dolphin/view_properties/global/.directory"."Dolphin"."VisibleRoles" =
              "CustomizedDetails,Details_text,Details_size,Details_creationtime,Details_type";
          };

          powerdevil.AC = {
            autoSuspend.action = "nothing";
            dimDisplay.enable = false;
            turnOffDisplay.idleTimeout = "never";
          };
        };
      };
    };
  };
}
