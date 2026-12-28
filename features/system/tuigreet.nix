{
  lib,
  pkgs,
  ...
}: let
  greeting = "Michal ist King";

  # Create session files
  sessionsDir = pkgs.runCommand "greetd-sessions" {} ''
    mkdir -p $out/share/wayland-sessions

    cat > $out/share/wayland-sessions/sway.desktop << EOF
    [Desktop Entry]
    Name=Sway
    Comment=Sway Wayland compositor
    Exec=sway
    Type=Application
    EOF

    cat > $out/share/wayland-sessions/tty.desktop << EOF
    [Desktop Entry]
    Name=TTY
    Comment=Plain text console
    Exec=${pkgs.bash}/bin/bash --login
    Type=Application
    EOF
  '';
in {
  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings = {
      default_session = {
        command = lib.concatStringsSep " " [
          (lib.getExe pkgs.tuigreet)
          "--time"
          "--sessions ${sessionsDir}/share/wayland-sessions"
          "--remember"
          "--greeting ${lib.escapeShellArg greeting}"
          "--asterisks"
          "--asterisks-char '*'"
        ];
        user = "greeter";
      };
    };
  };
}
