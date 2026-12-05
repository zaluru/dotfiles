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
        window-rules = [
          # The screen window rule seems to be broken, to hack around it i set the initial position = "1920,0", so that it starts on the second screen
          {
            description = "Brave";
            match = {
              window-class.value = "brave brave-browser";
            };
            apply = {
              desktops.value = "Desktop_2";
            };
          }
          {
            description = "Firefox";
            match = {
              window-class.value = "firefox firefox";
            };
            apply = {
              desktops.value = "Desktop_2";
            };
          }
          {
            description = "Steam";
            match = {
              window-class.value = "steamwebhelper steam";
            };
            apply = {
              desktops.value = "Desktop_3";
            };
          }
          {
            description = "KeepassXC";
            match = {
              window-class.value = "keepassxc org.keepassxc.KeePassXC";
            };
            apply = {
              desktops.value = "Desktop_8";
              position.value = "1920,0";
            };
          }
          {
            description = "Bitwarden";
            match = {
              window-class.value = "electron Bitwarden";
            };
            apply = {
              desktops.value = "Desktop_8";
              position.value = "1920,0";
            };
          }
          {
            description = "Discord";
            match = {
              window-class.value = "Discord discord";
            };
            apply = {
              desktops.value = "Desktop_9";
              position.value = "1920,0";
            };
          }
          {
            description = "Element";
            match = {
              window-class.value = "electron Element";
            };
            apply = {
              desktops.value = "Desktop_9";
              position.value = "1920,0";
            };
          }
          {
            description = "Signal";
            match = {
              window-class.value = "electron signal";
            };
            apply = {
              desktops.value = "Desktop_9";
              position.value = "1920,0";
            };
          }
        ];
      };
    };
  };
}
