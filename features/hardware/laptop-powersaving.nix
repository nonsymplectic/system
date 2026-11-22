# Laptop Powersaving feature
{
  config,
  lib,
  ...
}: let
  cfg = config.features.laptop-powersaving;
in {
  options.features.laptop-powersaving = {
    enable = lib.mkEnableOption "Laptop powersaving support";
  };

  config = lib.mkIf cfg.enable {
    services.auto-cpufreq = {
      enable = true;
      settings = {
        battery = {
          governor = "powersave";
          turbo = "auto";
          enable_thresholds = true;
          start_threshold = 20;
          stop_threshold = 85;
        };
        charger = {
          governor = "performance";
          turbo = "always";
        };
      };
    };
  };
}
