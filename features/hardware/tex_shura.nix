# tex shura config
{
  config,
  lib,
  ...
}: let
  cfg = config.features.tex_shura;
in {
  options.features.tex_shura = {
    enable = lib.mkEnableOption "tex shura keyboard config";
  };

  config = lib.mkIf cfg.enable {
    home-manager.sharedModules = [
      {
        wayland.windowManager.sway.config = {
          input = {
            # wired
            "1241:1330:USB-HID_Keyboard" = {
              xkb_layout = "us";
            };
            # wireless
            "1241:9505:TEX-BLE-1_Keyboard" = {
              xkb_layout = "us";
            };
          };
        };
      }
    ];
  };
}
