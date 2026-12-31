{
  config,
  pkgs,
}: let
  audioNotify = pkgs.writeShellScript "sway-audio-notify" ''
    set -euo pipefail

    action="''${1:?missing audio action}"

    case "$action" in
      volume)
        step="''${2:?missing volume step}"
        device="@DEFAULT_AUDIO_SINK@"
        title="Vol"
        notification_id="volume-notify"
        ${pkgs.wireplumber}/bin/wpctl set-volume "$device" "$step"
        ;;
      mute)
        device="@DEFAULT_AUDIO_SINK@"
        title="Vol"
        notification_id="volume-notify"
        ${pkgs.wireplumber}/bin/wpctl set-mute "$device" toggle
        ;;
      mic-mute)
        device="@DEFAULT_AUDIO_SOURCE@"
        title="Mic"
        notification_id="microphone-notify"
        ${pkgs.wireplumber}/bin/wpctl set-mute "$device" toggle
        ;;
      *)
        echo "unknown audio action: $action" >&2
        exit 2
        ;;
    esac

    volume_output="$(${pkgs.wireplumber}/bin/wpctl get-volume "$device")"
    value="$(printf '%s\n' "$volume_output" | ${pkgs.gawk}/bin/awk 'NR == 1 {print int($2 * 100)}')"

    if printf '%s\n' "$volume_output" | ${pkgs.gawk}/bin/awk 'NR == 1 {exit ($3 == "[MUTED]" ? 0 : 1)}'; then
      title="''${title} muted"
    else
      title="''${title} ''${value}%"
    fi

    ${pkgs.libnotify}/bin/notify-send \
      -t 2000 \
      -h "string:x-canonical-private-synchronous:$notification_id" \
      -h "int:value:$value" \
      "$title" \
  '';

  brightnessNotify = pkgs.writeShellScript "sway-brightness-notify" ''
    set -euo pipefail

    ${pkgs.brightnessctl}/bin/brightnessctl -c backlight set "''${1:?missing brightness step}"
    value="$(${pkgs.brightnessctl}/bin/brightnessctl -m | ${pkgs.gawk}/bin/awk -F, 'NR == 1 {gsub(/%/, "", $4); print int($4)}')"

    ${pkgs.libnotify}/bin/notify-send \
      -t 2000 \
      -h string:x-canonical-private-synchronous:brightness-notify \
      -h "int:value:$value" \
      "Brightness" \
      "''${value}%"
  '';
in {
  # Launch / session
  "Mod4+Return" = "exec foot";
  "Mod4+d" = "exec fuzzel";
  "Mod4+Shift+f" = "exec ${config.features.browsers.command}";
  "Mod4+Shift+q" = "kill";
  "Mod4+Shift+r" = "reload";
  "Mod4+Shift+e" = "exec swaymsg exit";
  "Mod4+Shift+p" = "exec ${pkgs.swaylock-effects}/bin/swaylock";

  # Focus movement (vim + arrows)
  "Mod4+h" = "focus left";
  "Mod4+j" = "focus down";
  "Mod4+k" = "focus up";
  "Mod4+l" = "focus right";
  "Mod4+Left" = "focus left";
  "Mod4+Down" = "focus down";
  "Mod4+Up" = "focus up";
  "Mod4+Right" = "focus right";

  # Focus parent
  "Mod4+a" = "focus parent";

  # Container movement
  "Mod4+Shift+h" = "move left";
  "Mod4+Shift+j" = "move down";
  "Mod4+Shift+k" = "move up";
  "Mod4+Shift+l" = "move right";
  "Mod4+Shift+Left" = "move left";
  "Mod4+Shift+Down" = "move down";
  "Mod4+Shift+Up" = "move up";
  "Mod4+Shift+Right" = "move right";

  # Layout
  "Mod4+s" = "layout stacking";
  "Mod4+w" = "layout tabbed";
  "Mod4+e" = "layout toggle split";
  "Mod4+b" = "splith";
  "Mod4+v" = "splitv";

  # Fullscreen / floating
  "Mod4+f" = "fullscreen toggle";
  "Mod4+Shift+space" = "floating toggle";
  "Mod4+space" = "focus mode_toggle";

  # Workspaces
  "Mod4+1" = "workspace number 1";
  "Mod4+2" = "workspace number 2";
  "Mod4+3" = "workspace number 3";
  "Mod4+4" = "workspace number 4";
  "Mod4+5" = "workspace number 5";
  "Mod4+6" = "workspace number 6";
  "Mod4+7" = "workspace number 7";
  "Mod4+8" = "workspace number 8";
  "Mod4+9" = "workspace number 9";
  "Mod4+0" = "workspace number 10";

  "Mod4+Shift+1" = "move container to workspace number 1";
  "Mod4+Shift+2" = "move container to workspace number 2";
  "Mod4+Shift+3" = "move container to workspace number 3";
  "Mod4+Shift+4" = "move container to workspace number 4";
  "Mod4+Shift+5" = "move container to workspace number 5";
  "Mod4+Shift+6" = "move container to workspace number 6";
  "Mod4+Shift+7" = "move container to workspace number 7";
  "Mod4+Shift+8" = "move container to workspace number 8";
  "Mod4+Shift+9" = "move container to workspace number 9";
  "Mod4+Shift+0" = "move container to workspace number 10";

  "Mod4+Tab" = "workspace back_and_forth";

  # Resize mode
  "Mod4+r" = "mode resize";

  # Volume controls: 5% normally, 1% with Shift.
  "XF86AudioRaiseVolume" = "exec ${audioNotify} volume 5%+";
  "XF86AudioLowerVolume" = "exec ${audioNotify} volume 5%-";
  "Shift+XF86AudioRaiseVolume" = "exec ${audioNotify} volume 1%+";
  "Shift+XF86AudioLowerVolume" = "exec ${audioNotify} volume 1%-";
  "XF86AudioMute" = "exec ${audioNotify} mute";
  "XF86AudioMicMute" = "exec ${audioNotify} mic-mute";

  # Laptop Monitor controls
  "XF86MonBrightnessUp" = "exec ${brightnessNotify} 5%+";
  "XF86MonBrightnessDown" = "exec ${brightnessNotify} 5%-";
}
