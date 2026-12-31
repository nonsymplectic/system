{config, ...}: let
  theme = config.my.catppuccin;
in {
  catppuccin = {
    enable = theme.enable;
    autoEnable = theme.autoEnable;
    flavor = theme.flavor;
    accent = theme.color;
  };
}
