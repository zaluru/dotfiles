{ lib, config, ... }:

let
  inherit (config.mine) user;
  inherit (lib) mkIf;

  cfg = config.mine.apps.vicinae;

  defaults = {
    openCount = 0;
    createdAt = 1797446276;
    updatedAt = 1797965484;
    lastUsedAt = 1797965484;
    app = "default";
  };

  shortcuts = [
    # Generate a new id with:
    # printf 'sct-%s\n' "$(openssl rand -hex 6)"
    {
      id = "sct-395432184cfc";
      name = "Google";
      alias = "!g";
      icon = "icon://omnicast/google?fill=primary-text";
      url = "https://www.google.com/search?q={query}";
    }
    {
      id = "sct-474d2cb1a9ee";
      name = "NixOS Packages";
      alias = "!np";
      icon = "icon://omnicast/nixos?fill=primary-text";
      url = "https://search.nixos.org/packages?query={query}";
    }
    {
      id = "sct-f9e89d9824d4";
      name = "NixOS Options";
      alias = "!no";
      icon = "icon://omnicast/nixos?fill=primary-text";
      url = "https://search.nixos.org/options?query={query}&type=options";
    }
    {
      id = "sct-d11319e3eafc";
      name = "NixOS Home Manager";
      alias = "!hm";
      icon = "icon://omnicast/nixos?fill=primary-text";
      url = "https://search.nixos.org/options?query={query}&source=home_manager&type=options";
    }
    {
      id = "sct-75f3972c01c1";
      name = "YouTube";
      icon = "icon://favicon/www.youtube.com?fallback=icon://omnicast/image?fill%3Dprimary-text";
      url = "https://www.youtube.com/results?search_query={query}";
    }
    {
      id = "sct-74e7ad43ff6d";
      name = "Nix Packages Issues";
      alias = "!npi";
      icon = "icon://omnicast/nixos?fill=primary-text";
      url = "https://github.com/NixOS/nixpkgs/issues?q=is%3Aissue+state%3Aopen+{query}";
    }
    {
      id = "sct-21415bed6b5b";
      name = "Flathub";
      alias = "!fh";
      icon = "icon://favicon/flathub.org?fallback=icon://omnicast/image?fill%3Dprimary-text";
      url = "https://flathub.org/en/apps/search?q={query}";
    }
    {
      id = "sct-96e7bea154dd";
      name = "ProtonDB";
      alias = "!pdb";
      icon = "icon://favicon/www.protondb.com?fallback=icon://omnicast/image?fill%3Dprimary-text";
      url = "https://www.protondb.com/search?q={query}";
    }
    {
      id = "sct-43ea1b06122b";
      name = "NixOS Wiki";
      alias = "!nw";
      icon = "icon://omnicast/nixos?fill=primary-text";
      url = "https://wiki.nixos.org/w/index.php?search={query}";
    }
    {
      id = "sct-265dd72be061";
      name = "NixOS Discourse";
      alias = "!nd";
      icon = "icon://omnicast/nixos?fill=primary-text";
      url = "https://discourse.nixos.org/search?q={query}";
    }
  ];

  mergedShortcuts = map (shortcut: (removeAttrs shortcut [ "alias" ]) // defaults) shortcuts;

  shortcutsJson = builtins.toJSON mergedShortcuts;

  entrypoints = builtins.listToAttrs (
    builtins.filter (shortcut: shortcut.value != null) (
      map (shortcut: {
        name = shortcut.id;
        value = { inherit (shortcut) alias; };
      }) (builtins.filter (shortcut: shortcut ? alias) shortcuts)
    )
  );

in
{
  config = mkIf cfg.enable {
    home-manager.users.${user.name} = {

      programs.vicinae.settings.providers.shortcuts = {
        enabled = true;
        inherit entrypoints;
      };

      xdg.dataFile = {
        "vicinae/shortcuts/shortcuts.json".text = shortcutsJson;
      };
    };
  };
}
