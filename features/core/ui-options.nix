{
  config,
  lib,
  ...
}: let
  inherit
    (lib)
    mkOption
    types
    ;

  catppuccinAccents = [
    "rosewater"
    "flamingo"
    "pink"
    "mauve"
    "red"
    "maroon"
    "peach"
    "yellow"
    "green"
    "teal"
    "sky"
    "sapphire"
    "blue"
    "lavender"
  ];

  catppuccinPalettes = {
    mocha = {
      rosewater = "#f5e0dc";
      flamingo = "#f2cdcd";
      pink = "#f5c2e7";
      mauve = "#cba6f7";
      red = "#f38ba8";
      maroon = "#eba0ac";
      peach = "#fab387";
      yellow = "#f9e2af";
      green = "#a6e3a1";
      teal = "#94e2d5";
      sky = "#89dceb";
      sapphire = "#74c7ec";
      blue = "#89b4fa";
      lavender = "#b4befe";

      text = "#cdd6f4";
      subtext1 = "#bac2de";
      subtext0 = "#a6adc8";
      surface2 = "#585b70";
      base = "#1e1e2e";
    };

    latte = {
      rosewater = "#dc8a78";
      flamingo = "#dd7878";
      pink = "#ea76cb";
      mauve = "#8839ef";
      red = "#d20f39";
      maroon = "#e64553";
      peach = "#fe640b";
      yellow = "#df8e1d";
      green = "#40a02b";
      teal = "#179299";
      sky = "#04a5e5";
      sapphire = "#209fb5";
      blue = "#1e66f5";
      lavender = "#7287fd";

      text = "#4c4f69";
      subtext1 = "#5c5f77";
      subtext0 = "#6c6f85";
      surface2 = "#acb0be";
      base = "#eff1f5";
    };
  };

  catppuccin = config.my.catppuccin;
  palette = catppuccinPalettes.${catppuccin.flavor};
  accent = palette.${catppuccin.color};

  # Terminal palette is the 16 ANSI colors in canonical order:
  # 0-7   = normal  (black, red, green, yellow, blue, magenta, cyan, white)
  # 8-15  = bright  (black, red, green, yellow, blue, magenta, cyan, white)
  ansi16 = types.addCheck (types.listOf types.str) (xs: builtins.length xs == 16);

  # Named view of ANSI 16-color palette
  ansi = {
    black = palette.base;
    red = palette.red;
    green = palette.green;
    yellow = palette.yellow;
    blue = palette.blue;
    magenta = palette.pink;
    cyan = palette.teal;
    white =
      if catppuccin.flavor == "latte"
      then palette.text
      else palette.subtext1;

    brightBlack =
      if catppuccin.flavor == "latte"
      then palette.base
      else palette.surface2;
    brightRed = palette.red;
    brightGreen = palette.green;
    brightYellow = palette.yellow;
    brightBlue = palette.blue;
    brightMagenta = palette.pink;
    brightCyan = palette.teal;
    brightWhite =
      if catppuccin.flavor == "latte"
      then palette.text
      else palette.subtext0;
  };

  ansiPalette = [
    ansi.black # black
    ansi.red # red
    ansi.green # green
    ansi.yellow # yellow
    ansi.blue # blue
    ansi.magenta # magenta
    ansi.cyan # cyan
    ansi.white # white

    ansi.brightBlack # bright black
    ansi.brightRed # bright red
    ansi.brightGreen # bright green
    ansi.brightYellow # bright yellow
    ansi.brightBlue # bright blue
    ansi.brightMagenta # bright magenta
    ansi.brightCyan # bright cyan
    ansi.brightWhite # bright white
  ];
in {
  options.my.catppuccin = {
    enable = mkOption {
      type = types.bool;
      default = true;
      description = "Enable Catppuccin in system and Home Manager modules.";
    };

    autoEnable = mkOption {
      type = types.bool;
      default = true;
      description = "Automatically enable Catppuccin integrations where supported.";
    };

    flavor = mkOption {
      type = types.enum ["mocha" "latte"];
      default = "latte";
      description = "Catppuccin flavor shared by NixOS, Home Manager, and UI tokens.";
    };

    color = mkOption {
      type = types.enum catppuccinAccents;
      default = "blue";
      description = "Catppuccin accent color shared by NixOS and Home Manager.";
    };
  };

  /*
  ============================================================
  UI tokens
  ------------------------------------------------------------
  Small host-defined token set for UI configuration:
  - Scale factor
  - Typography (UI + monospace roles)
  - Semantic colors

  Defaults derived from Catpuccin
  Hosts may override any token per-host.
  ============================================================
  */

  /*
  ============================================================
  Options: my.ui (canonical schema)
  ============================================================
  */

  options.my.ui = {
    /*
    ============================================================
    Scale
    ------------------------------------------------------------
    Abstract scaling factor for downstream consumers.
    ============================================================
    */

    scale = mkOption {
      type = types.number;
      default = 1.0;
      description = ''
        Abstract UI scale factor for downstream consumers.
      '';
    };

    /*
    ============================================================
    Fonts
    ------------------------------------------------------------
    Two font roles: font + monoFont.
    Each role provides family and size.
    ============================================================
    */

    font = {
      family = mkOption {
        type = types.str;
        default = "JetBrainsMono Nerd Font";
        description = "Primary UI font family.";
      };

      size = mkOption {
        type = types.int;
        default = 18;
        description = "Primary UI font size (pt).";
      };

      sizePx = mkOption {
        type = types.int;
        default = 25;
        description = "UI font size in px (for CSS-based components).";
      };
    };

    monoFont = {
      family = mkOption {
        type = types.str;
        default = "JetBrainsMono Nerd Font";
        description = "Monospace UI font family.";
      };

      size = mkOption {
        type = types.int;
        default = 18;
        description = "Monospace UI font size (pt).";
      };

      sizePx = mkOption {
        type = types.int;
        default = 25;
        description = "UI font size in px (for CSS-based components).";
      };
    };

    /*
    ============================================================
    Semantic colors (hex strings)
    ------------------------------------------------------------
    Colors are expressed as hex strings, e.g. "#rrggbb".
    ============================================================
    */

    colors = {
      # Reference ANSI slots (by name) for UI background/foreground.
      # This keeps terminal + UI aligned and avoids duplicate sources of truth.
      background = mkOption {
        type = types.str;
        default = ansi.black;
        description = "Background color (hex).";
      };
      foreground = mkOption {
        type = types.str;
        default = ansi.white;
        description = "Foreground/text color (hex).";
      };

      # Semantic roles (still ANSI-derived).
      primary = mkOption {
        type = types.str;
        default = accent;
        description = "Primary/accent color (hex).";
      };
      secondary = mkOption {
        type = types.str;
        default = ansi.yellow;
        description = "Secondary accent color (hex).";
      };
      muted = mkOption {
        type = types.str;
        default = ansi.brightBlack;
        description = "Muted/disabled color (hex).";
      };
      border = mkOption {
        type = types.str;
        default = ansi.brightBlack;
        description = "Border/outline color (hex).";
      };
      focus = mkOption {
        type = types.str;
        default = accent;
        description = "Focus/active indicator color (hex).";
      };
      error = mkOption {
        type = types.str;
        default = ansi.red;
        description = "Error color (hex).";
      };
      warning = mkOption {
        type = types.str;
        default = ansi.yellow;
        description = "Warning color (hex).";
      };
      success = mkOption {
        type = types.str;
        default = ansi.green;
        description = "Success color (hex).";
      };
    };

    terminal = {
      background = mkOption {
        type = types.str;
        default = ansi.black;
        description = "Terminal background color (hex).";
      };
      foreground = mkOption {
        type = types.str;
        default = ansi.white;
        description = "Terminal foreground color (hex).";
      };
      cursor = mkOption {
        type = types.str;
        default = ansi.white;
        description = "Terminal cursor color (hex).";
      };
      palette = mkOption {
        type = ansi16;
        default = ansiPalette;
        description = "ANSI 16-color terminal palette in canonical order.";
      };
    };
  };
}
