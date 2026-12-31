# Brownian bridge wallpaper generated from the semantic UI color tokens.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.wallpaper;
  ui = config.my.ui;

  generator = pkgs.python3.withPackages (pythonPackages: [
    pythonPackages.matplotlib
    pythonPackages.numpy
  ]);

  seed =
    if cfg.new_wallpaper_per_gen
    then "0x${builtins.substring 0 16 (builtins.hashString "sha256" (builtins.readFile ../../flake.lock))}"
    else "0";

  wallpaper = pkgs.runCommand "brownian-bridge-wallpaper" {} ''
    export MPLBACKEND=Agg
    export MPLCONFIGDIR="$TMPDIR/matplotlib"
    mkdir -p "$out" "$MPLCONFIGDIR"

    ${generator}/bin/python ${./wallpaper/background.py} \
      --colors ${lib.escapeShellArg (builtins.toJSON ui.colors)} \
      --output "$out/wall.png" \
      --n-paths ${toString cfg.nPaths} \
      --points ${toString cfg.points} \
      --scale ${toString cfg.scale} \
      --alpha ${toString cfg.alpha} \
      --linewidth ${toString cfg.linewidth} \
      --seed ${seed}
  '';
in {
  options.features.wallpaper = {
    enable = lib.mkEnableOption "Brownian bridge wallpaper";

    new_wallpaper_per_gen = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Derive a new deterministic wallpaper seed from flake.lock.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      readOnly = true;
      default = wallpaper;
      description = "The generated wallpaper package.";
    };

    nPaths = lib.mkOption {
      type = lib.types.ints.positive;
      default = 64;
      description = "Number of Brownian bridges to draw.";
    };

    points = lib.mkOption {
      type = lib.types.ints.positive;
      default = 10000;
      description = "Number of points sampled per Brownian bridge.";
    };

    scale = lib.mkOption {
      type = lib.types.number;
      default = 0.35;
      description = "Radial scale of the Brownian bridges.";
    };

    alpha = lib.mkOption {
      type = lib.types.number;
      default = 2.0 / 3.0;
      description = "Opacity of each bridge.";
    };

    linewidth = lib.mkOption {
      type = lib.types.number;
      default = 2.0 / 3.0;
      description = "Line width of each bridge.";
    };
  };
}
