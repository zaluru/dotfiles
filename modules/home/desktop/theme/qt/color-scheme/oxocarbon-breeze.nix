{
  lib,
  config,
  pkgs,
  ...
}:

let
  inherit (lib) mkEnableOption mkIf;
  inherit (config.mine) user;

  cfg = config.mine.desktop.theme.qt.color-scheme.breez-dark-oxocarbon;

  hexToRgb =
    hex:
    let
      normalized = lib.toLower (lib.removePrefix "#" hex);
      digits = lib.stringToCharacters normalized;

      hexDigits = {
        "0" = 0;
        "1" = 1;
        "2" = 2;
        "3" = 3;
        "4" = 4;
        "5" = 5;
        "6" = 6;
        "7" = 7;
        "8" = 8;
        "9" = 9;
        a = 10;
        b = 11;
        c = 12;
        d = 13;
        e = 14;
        f = 15;
      };

      valid =
        builtins.stringLength normalized == 6
        && builtins.all (digit: builtins.hasAttr digit hexDigits) digits;

      hexPairToInt = pair: builtins.foldl' (value: digit: value * 16 + hexDigits.${digit}) 0 pair;

      channel =
        offset:
        toString (hexPairToInt (builtins.genList (index: builtins.elemAt digits (offset + index)) 2));
    in
    assert valid;
    lib.concatStringsSep "," [
      (channel 0)
      (channel 2)
      (channel 4)
    ];

  mkOxocarbonTheme =
    {
      name,
      scheme,
      palette,
    }:
    let
      p = lib.mapAttrs (_: hexToRgb) palette;

      contents = ''
        [ColorEffects:Disabled]
        Color=56,56,56
        ColorAmount=0
        ColorEffect=0
        ContrastAmount=0.65
        ContrastEffect=1
        IntensityAmount=0.1
        IntensityEffect=2

        [ColorEffects:Inactive]
        ChangeSelectionColor=true
        Color=112,111,110
        ColorAmount=0.025
        ColorEffect=2
        ContrastAmount=0.1
        ContrastEffect=2
        Enable=false
        IntensityAmount=0
        IntensityEffect=0

        [Colors:Button]
        BackgroundAlternate=${p.surface}
        BackgroundNormal=${p.surface}
        DecorationFocus=${p.accent}
        DecorationHover=${p.hover}
        ForegroundActive=${p.accent}
        ForegroundInactive=${p.muted}
        ForegroundLink=${p.link}
        ForegroundNegative=${p.negative}
        ForegroundNeutral=${p.neutral}
        ForegroundNormal=${p.foreground}
        ForegroundPositive=${p.positive}
        ForegroundVisited=${p.visited}

        [Colors:Complementary]
        BackgroundAlternate=${p.surface}
        BackgroundNormal=${p.alternate}
        DecorationFocus=${p.accent}
        DecorationHover=${p.hover}
        ForegroundActive=${p.accent}
        ForegroundInactive=${p.muted}
        ForegroundLink=${p.link}
        ForegroundNegative=${p.negative}
        ForegroundNeutral=${p.neutral}
        ForegroundNormal=${p.foreground}
        ForegroundPositive=${p.positive}
        ForegroundVisited=${p.visited}

        [Colors:Header]
        BackgroundAlternate=${p.header}
        BackgroundNormal=${p.header}
        DecorationFocus=${p.accent}
        DecorationHover=${p.hover}
        ForegroundActive=${p.accent}
        ForegroundInactive=${p.muted}
        ForegroundLink=${p.link}
        ForegroundNegative=${p.negative}
        ForegroundNeutral=${p.neutral}
        ForegroundNormal=${p.foreground}
        ForegroundPositive=${p.positive}
        ForegroundVisited=${p.visited}

        [Colors:Header][Inactive]
        BackgroundAlternate=${p.headerInactive}
        BackgroundNormal=${p.headerInactive}
        DecorationFocus=${p.accent}
        DecorationHover=${p.hover}
        ForegroundActive=${p.accent}
        ForegroundInactive=${p.muted}
        ForegroundLink=${p.link}
        ForegroundNegative=${p.negative}
        ForegroundNeutral=${p.neutral}
        ForegroundNormal=${p.foreground}
        ForegroundPositive=${p.positive}
        ForegroundVisited=${p.visited}

        [Colors:Selection]
        BackgroundAlternate=${p.selection}
        BackgroundNormal=${p.selection}
        DecorationFocus=${p.accent}
        DecorationHover=${p.hover}
        ForegroundActive=${p.accent}
        ForegroundInactive=${p.muted}
        ForegroundLink=${p.link}
        ForegroundNegative=${p.negative}
        ForegroundNeutral=${p.neutral}
        ForegroundNormal=${p.foreground}
        ForegroundPositive=${p.positive}
        ForegroundVisited=${p.visited}

        [Colors:Tooltip]
        BackgroundAlternate=${p.surface}
        BackgroundNormal=${p.surface}
        DecorationFocus=${p.accent}
        DecorationHover=${p.hover}
        ForegroundActive=${p.accent}
        ForegroundInactive=${p.muted}
        ForegroundLink=${p.link}
        ForegroundNegative=${p.negative}
        ForegroundNeutral=${p.neutral}
        ForegroundNormal=${p.foreground}
        ForegroundPositive=${p.positive}
        ForegroundVisited=${p.visited}

        [Colors:View]
        BackgroundAlternate=${p.alternate}
        BackgroundNormal=${p.background}
        DecorationFocus=${p.accent}
        DecorationHover=${p.hover}
        ForegroundActive=${p.accent}
        ForegroundInactive=${p.muted}
        ForegroundLink=${p.link}
        ForegroundNegative=${p.negative}
        ForegroundNeutral=${p.neutral}
        ForegroundNormal=${p.foreground}
        ForegroundPositive=${p.positive}
        ForegroundVisited=${p.visited}

        [Colors:Window]
        BackgroundAlternate=${p.surface}
        BackgroundNormal=${p.background}
        DecorationFocus=${p.accent}
        DecorationHover=${p.hover}
        ForegroundActive=${p.accent}
        ForegroundInactive=${p.muted}
        ForegroundLink=${p.link}
        ForegroundNegative=${p.negative}
        ForegroundNeutral=${p.neutral}
        ForegroundNormal=${p.foreground}
        ForegroundPositive=${p.positive}
        ForegroundVisited=${p.visited}

        [General]
        ColorScheme=${scheme}
        Name=${name}
        shadeSortColumn=true

        [KDE]
        contrast=4

        [WM]
        activeBackground=${p.header}
        activeBlend=${p.foreground}
        activeForeground=${p.foreground}
        inactiveBackground=${p.headerInactive}
        inactiveBlend=${p.muted}
        inactiveForeground=${p.secondary}
      '';
    in
    pkgs.writeText "${scheme}.colors" contents;

  oxocarbonDark = mkOxocarbonTheme {
    name = "Oxocarbon Breeze Dark";
    scheme = "OxocarbonBreezeDark";

    palette = {
      background = "#161616";
      alternate = "#202020";
      header = "#262626";
      headerInactive = "#191919";
      surface = "#303030";
      selection = "#39394D";

      foreground = "#F2F4F8";
      secondary = "#DDE1E6";
      muted = "#525252";

      accent = "#33B1FF";
      hover = "#78A9FF";
      link = "#78A9FF";

      negative = "#EE5396";
      neutral = "#BE95FF";
      positive = "#42BE65";
      visited = "#BE95FF";
    };
  };

  oxocarbonDarkOLED = mkOxocarbonTheme {
    name = "Oxocarbon Breeze Dark OLED";
    scheme = "OxocarbonBreezeDarkOLED";

    palette = {
      background = "#000000";
      alternate = "#111111";
      header = "#191919";
      headerInactive = "#0A0A0A";
      surface = "#262626";
      selection = "#262637";

      foreground = "#F2F4F8";
      secondary = "#DDE1E6";
      muted = "#525252";

      accent = "#33B1FF";
      hover = "#78A9FF";
      link = "#78A9FF";

      negative = "#EE5396";
      neutral = "#BE95FF";
      positive = "#42BE65";
      visited = "#BE95FF";
    };
  };

in
{
  options.mine.desktop.theme.qt.color-scheme.breez-dark-oxocarbon = {
    enable = mkEnableOption "Install Oxocarbon Breeze color schemes";
  };

  config = mkIf cfg.enable {
    home-manager.users.${user.name}.xdg.dataFile = {
      "color-schemes/OxocarbonBreezeDark.colors".source = oxocarbonDark;

      "color-schemes/OxocarbonBreezeDarkOLED.colors".source = oxocarbonDarkOLED;

      "color-schemes/BreezDark.colors.example".source =
        "${pkgs.kdePackages.breeze}/share/color-schemes/BreezeDark.colors";
    };
  };
}
