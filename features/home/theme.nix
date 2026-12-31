{my, ...}: let
  theme = my.catppuccin;
in {
  catppuccin = {
    enable = theme.enable;
    autoEnable = theme.autoEnable;
    flavor = theme.flavor;
    accent = theme.color;

    cursors = {
      enable = false;
      accent = theme.color;
    };

    sway.enable = false;
    fuzzel.enable = false;
    mako.enable = false;
    swaylock.enable = false;
    waybar.enable = false;
    mpv.enable = false;
  };

  gtk = {
    enable = true;
  };

  qt = {
    enable = true;
    style.name = "kvantum";
  };
}
