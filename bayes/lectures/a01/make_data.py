"""Data behind the A1 figures, written to data.json beside this file.

Standard library only, fixed seeds: `python3 make_data.py` reproduces data.json
exactly. Every number quoted on a slide comes from here.
"""

import json
import math
import random
from pathlib import Path

N = 300
CONV_A, CONV_B = 39, 54
DRAWS = 200_000


def beta_logpdf(x, a, b):
    return (
        (a - 1) * math.log(x)
        + (b - 1) * math.log1p(-x)
        - (math.lgamma(a) + math.lgamma(b) - math.lgamma(a + b))
    )


def beta_from_mean_sd(mu, sd):
    k = mu * (1 - mu) / sd**2 - 1
    return mu * k, (1 - mu) * k


def lift_draws(rng, a0, b0):
    pa = [rng.betavariate(a0 + CONV_A, b0 + N - CONV_A) for _ in range(DRAWS)]
    pb = [rng.betavariate(a0 + CONV_B, b0 + N - CONV_B) for _ in range(DRAWS)]
    return [b - a for a, b in zip(pa, pb)]


def histogram(xs, lo, hi, bins):
    width = (hi - lo) / bins
    counts = [0] * bins
    for x in xs:
        i = int((x - lo) / width)
        if 0 <= i < bins:
            counts[i] += 1
    total = len(xs) * width
    return [round(lo + (i + 0.5) * width, 6) for i in range(bins)], [c / total for c in counts]


def ab_test():
    rng = random.Random(1)
    flat = lift_draws(rng, 1, 1)
    a0, b0 = beta_from_mean_sd(0.13, 0.02)
    informed = lift_draws(rng, a0, b0)

    xs, dens = histogram([100 * d for d in flat], -6, 16, 88)
    grid = [0.05 + i * 0.3 / 200 for i in range(201)]
    post_b = [math.exp(beta_logpdf(p, 1 + CONV_B, 1 + N - CONV_B)) for p in grid]
    peak = max(post_b)

    value, users, cost = 40, 50_000, 40_000
    profit = sorted(value * users * d - cost for d in informed)
    pxs, pdens = histogram([p / 1000 for p in profit], -120, 160, 70)

    return {
        "flat": {
            "p_lift_gt_0": sum(d > 0 for d in flat) / DRAWS,
            "p_lift_gt_2pts": sum(d > 0.02 for d in flat) / DRAWS,
            "lift_pts": xs,
            "density": dens,
        },
        "informed": {
            "alpha": a0,
            "beta": b0,
            "p_lift_gt_0": sum(d > 0 for d in informed) / DRAWS,
            "p_lift_gt_2pts": sum(d > 0.02 for d in informed) / DRAWS,
        },
        "bayes_rule": {
            "p": grid,
            # Shapes scaled to a common peak of 1: with a flat prior the
            # likelihood and the posterior coincide, which is the point.
            "posterior": [v / peak for v in post_b],
        },
        "profit": {
            "value": value,
            "users": users,
            "cost": cost,
            "k": pxs,
            "density": pdens,
            "mean": sum(profit) / DRAWS,
            "p_positive": sum(p > 0 for p in profit) / DRAWS,
            "q05": profit[int(0.05 * DRAWS)],
            "q95": profit[int(0.95 * DRAWS)],
        },
    }


# ---- samplers on a correlated 2-D Gaussian -------------------------------------

RHO = 0.95


def gauss_u(x, y):
    return (x * x - 2 * RHO * x * y + y * y) / (2 * (1 - RHO**2))


def gauss_grad(x, y):
    c = 1 / (1 - RHO**2)
    return c * (x - RHO * y), c * (y - RHO * x)


def leapfrog(grad, q, p, eps, steps):
    path = [q]
    gx, gy = grad(*q)
    px, py = p[0] - eps / 2 * gx, p[1] - eps / 2 * gy
    x, y = q
    for i in range(steps):
        x, y = x + eps * px, y + eps * py
        path.append((x, y))
        gx, gy = grad(x, y)
        if i < steps - 1:
            px, py = px - eps * gx, py - eps * gy
    px, py = px - eps / 2 * gx, py - eps / 2 * gy
    return path, (px, py)


def samplers():
    rng = random.Random(7)
    start = (-1.8, -1.2)

    rw, q, accepted = [start], start, 0
    for _ in range(80):
        prop = (q[0] + rng.gauss(0, 0.25), q[1] + rng.gauss(0, 0.25))
        if math.log(rng.random()) < gauss_u(*q) - gauss_u(*prop):
            q, accepted = prop, accepted + 1
        rw.append(q)

    trajectories, q = [], start
    for _ in range(6):
        p = (rng.gauss(0, 1), rng.gauss(0, 1))
        path, p_end = leapfrog(gauss_grad, q, p, 0.12, 18)
        h0 = gauss_u(*q) + (p[0] ** 2 + p[1] ** 2) / 2
        h1 = gauss_u(*path[-1]) + (p_end[0] ** 2 + p_end[1] ** 2) / 2
        if math.log(rng.random()) < h0 - h1:
            q = path[-1]
        trajectories.append(path)

    return {
        "rho": RHO,
        "random_walk": rw,
        "random_walk_acceptance": accepted / 80,
        "hmc_trajectories": trajectories,
    }


# ---- Neal's funnel, centred, sampled with plain HMC ----------------------------


def funnel_u(v, x):
    # v ~ Normal(0, 3), x | v ~ Normal(0, exp(v / 2))
    return v * v / 18 + x * x / (2 * math.exp(v)) + v / 2


def funnel_grad(v, x):
    return v / 9 - x * x / (2 * math.exp(v)) + 0.5, x / math.exp(v)


def funnel():
    rng = random.Random(11)
    background = []
    for _ in range(1500):
        v = rng.gauss(0, 3)
        background.append((v, rng.gauss(0, math.exp(v / 2))))

    q, kept, divergent = (0.0, 1.0), [], []
    for _ in range(3000):
        p = (rng.gauss(0, 1), rng.gauss(0, 1))
        h0 = funnel_u(*q) + (p[0] ** 2 + p[1] ** 2) / 2
        try:
            path, p_end = leapfrog(funnel_grad, q, p, 0.25, 12)
            end = path[-1]
            h1 = funnel_u(*end) + (p_end[0] ** 2 + p_end[1] ** 2) / 2
        except OverflowError:
            end, h1 = q, math.inf
        # A divergence: the energy error explodes along the trajectory.
        if not math.isfinite(h1) or h1 - h0 > 1000:
            divergent.append(q)
            continue
        if math.log(rng.random()) < h0 - h1:
            q = end
        kept.append(q)

    return {
        "background": background,
        "divergent": divergent,
        "draws": len(kept) + len(divergent),
        "n_divergent": len(divergent),
    }


def rounded(obj):
    if isinstance(obj, float):
        return round(obj, 5)
    if isinstance(obj, (list, tuple)):
        return [rounded(o) for o in obj]
    if isinstance(obj, dict):
        return {k: rounded(v) for k, v in obj.items()}
    return obj


if __name__ == "__main__":
    data = {"ab": ab_test(), "samplers": samplers(), "funnel": funnel()}
    out = Path(__file__).with_name("data.json")
    out.write_text(json.dumps(rounded(data), separators=(",", ":")))
    ab, fn = data["ab"], data["funnel"]
    print(
        f"flat P(lift>2pts)={ab['flat']['p_lift_gt_2pts']:.3f} "
        f"informed={ab['informed']['p_lift_gt_2pts']:.3f} "
        f"profit mean={ab['profit']['mean']:.0f} P>0={ab['profit']['p_positive']:.3f} "
        f"q05={ab['profit']['q05']:.0f} q95={ab['profit']['q95']:.0f}"
    )
    print(
        f"random-walk acceptance={data['samplers']['random_walk_acceptance']:.2f} "
        f"funnel divergences={fn['n_divergent']}/{fn['draws']}"
    )
