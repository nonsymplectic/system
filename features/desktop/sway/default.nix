# Sway window manager feature
# Includes both NixOS system configuration and Home Manager user configuration
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.sway;
  ui = config.my.ui;

  hex = c: lib.removePrefix "#" c;
  alpha = a: c: "${hex c}${a}";

  # Swaylock configuration derived from UI tokens
  swaylockSettings = import ./swaylockSettings.nix {inherit alpha ui;};

  # Waybar autostart if enabled
  barAutostart = lib.optionalString config.features.waybar.enable ''
    exec sh -lc '${pkgs.procps}/bin/pgrep -x waybar >/dev/null || exec waybar'
  '';

  disableFloating = ''
    for_window [floating] floating disable
  '';

  wallpaperSetting = lib.optionalString config.features.wallpaper.enable ''
    output * bg ${config.features.wallpaper.package}/wall.png fill
  '';

  hideCursor = ''
    seat * hide_cursor 5000
    seat * hide_cursor when-typing enable
  '';

  # Sway window colors derived from UI tokens
  clientColors = import ./clientColors.nix {inherit ui;};
  baseKeybindings = import ./baseKeybindings.nix {inherit config pkgs;};
in {
  options.features.sway = {
    enable = lib.mkEnableOption "Sway window manager";

    extraFlags = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "Extra CLI flags for sway (e.g., --unsupported-gpu)";
    };

    extraConfig = lib.mkOption {
      type = lib.types.str;
      default = "";
      description = "Extra sway configuration";
    };

    keybindings = lib.mkOption {
      type = lib.types.attrs;
      default = {};
      description = "Additional keybindings to merge with defaults";
    };
  };

  config = lib.mkIf cfg.enable {
    # NixOS system-level configuration
    #    services.displayManager.sessionPackages = [pkgs.sway];
    #    security.pam.services.swaylock = {};
    security.polkit.enable = true;

    # XDG portal for screen sharing, etc.
    xdg.portal = {
      enable = true;
      wlr.enable = true;
      extraPortals = [pkgs.xdg-desktop-portal-gtk];
      config.common.default = "*"; # Use first portal in lexicographical order
    };

    # Home Manager user-level configuration
    home-manager.sharedModules = [
      {
        # Dunst notification daemon
        services.dunst = {
          enable = true;

          settings = {
            global = {
              origin = "top-right";
              offset = "12x12";
              width = 360;
              padding = 12;
              horizontal_padding = 12;
              frame_width = 1;
              frame_color = ui.colors.muted;
              highlight = ui.colors.focus;
              separator_color = "frame";

              progress_bar = true;
              progress_bar_min_width = 280;
              progress_bar_max_width = 336;

              font = "${ui.font.family} ${toString ui.font.size}";
              markup = "full";
              format = "<b>%s</b>\\n%b";
              alignment = "left";
              word_wrap = true;
              stack_duplicates = true;
              hide_duplicate_count = true;
              show_indicators = false;
              mouse_left_click = "close_current";
              mouse_right_click = "close_all";
            };

            urgency_low = {
              background = ui.colors.background;
              foreground = ui.colors.foreground;
              frame_color = ui.colors.muted;
              timeout = 3;
            };

            urgency_normal = {
              background = ui.colors.background;
              foreground = ui.colors.foreground;
              frame_color = ui.colors.focus;
              timeout = 5;
            };

            urgency_critical = {
              background = ui.colors.background;
              foreground = ui.colors.foreground;
              frame_color = ui.colors.error;
              timeout = 0;
            };
          };
        };

        # Brightnessctl for Screen brightness
        home.packages = [pkgs.brightnessctl];

        # Swaylock for lockscreen
        programs.swaylock = {
          enable = true;
          package = pkgs.swaylock-effects;
          settings = swaylockSettings;
        };

        # Sway window manager
        wayland.windowManager.sway = {
          enable = true;
          systemd.enable = true;
          wrapperFeatures.gtk = true;

          extraOptions = cfg.extraFlags;

          config = lib.mkMerge [
            {
              defaultWorkspace = "workspace number 1";
              workspaceLayout = "tabbed";

              terminal = "foot";
              menu = "exec fuzzel";

              fonts = {
                names = [ui.font.family];
                size = builtins.toString ui.font.size;
              };

              colors = clientColors;

              keybindings = baseKeybindings // cfg.keybindings;
            }

            # Disable built-in swaybar when using waybar
            (lib.mkIf config.features.waybar.enable {bars = [];})
          ];

          extraConfig = disableFloating + barAutostart + wallpaperSetting + hideCursor + cfg.extraConfig;
        };
      }
    ];
  };
}
