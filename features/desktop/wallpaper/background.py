import argparse
import json
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np


def brownian_bridge(x0: float, T: float, N: int, rng=None):
    rng = np.random.default_rng() if rng is None else rng
    dt = T / (N - 1)
    inc = rng.normal(0.0, np.sqrt(dt), N - 1)
    B = np.concatenate([[0.0], inc.cumsum()])
    t = np.linspace(0.0, T, N)
    X = x0 + B - (t / T) * B[-1]
    return t, X


def plot_bridges_on_circle(
    *,
    n_paths: int,
    T: float,
    N: int,
    R: float = 1.0,
    scale: float = 0.25,
    background: str = "#eff1f5",
    color: str = "#4c4f69",
    alpha: float = 0.25,
    linewidth: float = 0.6,
    figsize=(1920 / 100, 1080 / 100),
    dpi: int = 100,
    seed: int | None = None,
):
    rng = np.random.default_rng(seed)

    fig = plt.figure(figsize=figsize, dpi=dpi)
    fig.patch.set_facecolor(background)

    ax = fig.add_axes([0.0, 0.0, 1.0, 1.0])
    ax.set_facecolor(background)
    ax.axis("off")
    ax.set_aspect("equal", "box")

    max_r = 0.0

    for _ in range(n_paths):
        t, X = brownian_bridge(0.0, T, N, rng)

        phi = rng.uniform(0.0, 2.0 * np.pi)

        # t=0 at south pole + random phase
        theta = 2.0 * np.pi * (t - t[0]) / T - np.pi / 2.0 + phi

        r = R + scale * X
        x = r * np.cos(theta)
        y = r * np.sin(theta)

        ax.plot(x, y, color=color, linewidth=linewidth, alpha=alpha)

        max_r = max(max_r, np.max(np.sqrt(x * x + y * y)))

    m = 1.05 * max_r
    ax.set_xlim(-m, m)
    ax.set_ylim(-m, m)

    return fig, ax


def main():
    parser = argparse.ArgumentParser(
        description="Generate the Brownian bridge wallpaper"
    )
    parser.add_argument(
        "--colors", required=True, help="JSON object containing semantic UI colors"
    )
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--n-paths", type=int, default=64)
    parser.add_argument("--points", type=int, default=10000)
    parser.add_argument("--scale", type=float, default=0.35)
    parser.add_argument("--alpha", type=float, default=2 / 3)
    parser.add_argument("--linewidth", type=float, default=2 / 3)
    parser.add_argument(
        "--seed",
        type=lambda value: int(value, 0),
        default=0,
        help="Random seed; accepts decimal or 0x-prefixed values",
    )
    args = parser.parse_args()

    colors = json.loads(args.colors)
    background = colors["background"]
    foreground = colors["foreground"]

    fig, _ = plot_bridges_on_circle(
        n_paths=args.n_paths,
        T=1.0,
        N=args.points,
        scale=args.scale,
        background=background,
        color=foreground,
        alpha=args.alpha,
        linewidth=args.linewidth,
        seed=args.seed,
    )

    args.output.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(args.output, dpi=100, facecolor=fig.get_facecolor())
    plt.close(fig)


if __name__ == "__main__":
    main()
