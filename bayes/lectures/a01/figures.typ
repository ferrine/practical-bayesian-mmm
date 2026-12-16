// Figures for A1, drawn from data.json (written by make_data.py).
#import "../../../lib/style.typ": *

#let data = json("data.json")
#let ab = data.ab
#let smp = data.samplers
#let fnl = data.funnel

#let label(body, size: 15pt, fill: muted) = text(size: size, fill: fill, body)

// ---- slide 2: flexible x explicit ------------------------------------------

#let map-2x2 = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let w = 9.5
  let h = 3.2
  rect((w, h), (2 * w, 2 * h), fill: effect.lighten(85%), stroke: none)
  line((0, h), (2 * w + 0.4, h), stroke: 1.2pt + muted, mark: (end: ">", fill: muted))
  line((w, 0), (w, 2 * h + 0.4), stroke: 1.2pt + muted, mark: (end: ">", fill: muted))
  content((2 * w + 0.4, h - 0.35), label[more flexible], anchor: "north-east")
  content((w + 0.2, 2 * h + 0.4), label[more explicit assumptions], anchor: "north-west")
  content((w / 2, 1.5 * h), text(size: 19pt)[GLM, OLS])
  content((w / 2, 0.5 * h), text(size: 19pt)[rules, heuristics])
  content((1.5 * w, 0.5 * h), text(size: 19pt)[boosting, neural nets])
  content((1.5 * w, 1.5 * h + 0.3), text(size: 19pt, weight: "bold")[hierarchical models, GPs,])
  content((1.5 * w, 1.5 * h - 0.4), text(size: 19pt, weight: "bold")[Bayesian models])
  content((1.5 * w, 2 * h - 0.35), text(size: 14pt, fill: effect, weight: "bold")[this course], anchor: "north")
})

// ---- slide 4: posterior of the lift -----------------------------------------

#let lift-posterior = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let xs = ab.flat.lift_pts
  let ys = ab.flat.density
  let sx(x) = (x + 6) * 0.9
  let top = calc.max(..ys)
  let sy(y) = y / top * 5.2
  let pts = xs.zip(ys).map(((x, y)) => (sx(x), sy(y)))
  let right = xs.zip(ys).filter(((x, y)) => x >= 2).map(((x, y)) => (sx(x), sy(y)))
  line((sx(2), 0), ..right, (sx(xs.last()), 0), close: true, fill: effect.lighten(70%), stroke: none)
  line(..pts, stroke: 2.5pt + ink)
  line((0, 0), (sx(16), 0), stroke: 1pt + muted)
  for t in (-5, 0, 2, 5, 10, 15) {
    line((sx(t), 0), (sx(t), -0.15), stroke: 1pt + muted)
    content((sx(t), -0.25), label[#t], anchor: "north")
  }
  content((sx(16), -0.75), label[lift, percentage points], anchor: "north-east")
  line((sx(2), 0), (sx(2), 5.4), stroke: (paint: effect, dash: "dashed", thickness: 1.2pt))
  content((sx(10.5), 4.6), text(fill: effect.darken(20%), weight: "bold", size: 26pt)[P(lift > 2) = #calc.round(ab.flat.p_lift_gt_2pts, digits: 2)], anchor: "west")
})

// ---- slide 5: prior x likelihood = posterior ---------------------------------

#let bayes-panels = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let ps = ab.bayes_rule.p
  let post = ab.bayes_rule.posterior
  let panel(x0, title, ys, paint) = {
    let sx(p) = x0 + (p - 0.05) / 0.3 * 5.2
    let sy(y) = y * 2.6
    line((x0, 0), (x0 + 5.4, 0), stroke: 1pt + muted)
    line(..ps.zip(ys).map(((p, y)) => (sx(p), sy(y))), stroke: 2.5pt + paint)
    content((x0 + 2.7, 3.2), text(size: 17pt, weight: "bold", fill: paint, title))
    content((x0 + 2.7, -0.45), label(size: 13pt)[$p_B$ from 0.05 to 0.35])
  }
  panel(0, [prior: flat], ps.map(_ => 0.35), muted)
  content((6.25, 1.3), text(size: 30pt, fill: muted)[×])
  panel(7, [likelihood], post, base)
  content((13.25, 1.3), text(size: 30pt, fill: muted)[=])
  panel(14, [posterior], post, effect)
})

// ---- slide 7: the profit posterior --------------------------------------------

#let profit-posterior = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let ks = ab.profit.k
  let ds = ab.profit.density
  let top = calc.max(..ds)
  let sx(k) = (k + 120) * 0.075
  let sy(d) = d / top * 4.6
  let bw = (ks.at(1) - ks.at(0)) * 0.075
  for (k, d) in ks.zip(ds) {
    let paint = if k < 0 { muted.lighten(40%) } else { effect.lighten(25%) }
    rect((sx(k) - bw / 2, 0), (sx(k) + bw / 2, sy(d)), fill: paint, stroke: none)
  }
  line((0, 0), (sx(160), 0), stroke: 1pt + muted)
  line((sx(0), 0), (sx(0), 5), stroke: (paint: ink, thickness: 1.2pt))
  for t in (-100, -50, 0, 50, 100, 150) {
    content((sx(t), -0.2), label[#t], anchor: "north")
  }
  content((sx(160), -0.75), label[profit, thousands], anchor: "north-east")
  content((sx(-75), 4.2), text(size: 17pt, fill: muted, weight: "bold")[loss])
  content((sx(95), 4.2), text(size: 17pt, fill: effect.darken(20%), weight: "bold")[profit])
})

// ---- slide 8: the workflow loop -----------------------------------------------

#let workflow(fit-open: false) = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let step(x, body, hot: false) = {
    let fill = if hot { effect.lighten(80%) } else { white }
    let stroke = if hot { 2.5pt + effect } else { 1.5pt + ink }
    rect((x - 2.6, -0.6), (x + 2.6, 0.6), radius: 0.15, fill: fill, stroke: stroke)
    content((x, 0), text(size: 15pt, body))
  }
  let arrow(a, b) = line(a, b, stroke: 1.5pt + muted, mark: (end: ">", fill: muted))
  step(0, [prior predictive])
  step(6.6, [fit], hot: fit-open)
  step(13.2, [diagnose])
  step(19.8, [posterior predictive])
  arrow((2.6, 0), (4, 0))
  arrow((9.2, 0), (10.6, 0))
  arrow((15.8, 0), (17.2, 0))
  line((19.8, -0.6), (19.8, -1.8), (0, -1.8), (0, -0.6), stroke: 1.5pt + muted, mark: (end: ">", fill: muted))
  content((9.9, -1.8), box(fill: white, inset: 4pt, text(size: 15pt, fill: muted)[revise]))
})

// ---- slides 10 and 13: samplers on a correlated Gaussian ----------------------

#let ellipse-contours(sx, sy) = {
  import cetz.draw: *
  let rho = smp.rho
  for r in (0.8, 1.6, 2.4) {
    let pts = range(0, 73).map(i => {
      let t = i / 72 * 2 * calc.pi
      let u = r * calc.sqrt(1 + rho) * calc.cos(t)
      let w = r * calc.sqrt(1 - rho) * calc.sin(t)
      (sx((u + w) / calc.sqrt(2)), sy((u - w) / calc.sqrt(2)))
    })
    line(..pts, stroke: 0.8pt + rule)
  }
}

#let sampler-panel(kind) = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let sx(x) = (x + 2.6) * 2.2
  let sy(y) = (y + 2.6) * 1.45
  ellipse-contours(sx, sy)
  if kind == "rw" {
    line(..smp.random_walk.map(((x, y)) => (sx(x), sy(y))), stroke: 1.2pt + base)
    for (x, y) in smp.random_walk { circle((sx(x), sy(y)), radius: 0.05, fill: base, stroke: none) }
  } else {
    for path in smp.hmc_trajectories {
      line(..path.map(((x, y)) => (sx(x), sy(y))), stroke: 1.6pt + effect)
      let (x, y) = path.last()
      circle((sx(x), sy(y)), radius: 0.09, fill: effect, stroke: none)
    }
  }
  let (x0, y0) = smp.random_walk.first()
  circle((sx(x0), sy(y0)), radius: 0.12, fill: ink, stroke: none)
  content((sx(x0), sy(y0) - 0.3), label(size: 13pt)[start], anchor: "north")
})

#let leapfrog-figure = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let sx(x) = (x + 2.6) * 2.3
  let sy(y) = (y + 2.6) * 1.55
  ellipse-contours(sx, sy)
  let path = smp.hmc_trajectories.first()
  line(..path.map(((x, y)) => (sx(x), sy(y))), stroke: (paint: effect.lighten(40%), thickness: 1.2pt))
  for (x, y) in path { circle((sx(x), sy(y)), radius: 0.09, fill: effect, stroke: none) }
  let (x0, y0) = path.first()
  circle((sx(x0), sy(y0)), radius: 0.13, fill: ink, stroke: none)
  content((sx(x0) - 0.25, sy(y0)), label(size: 13pt)[kick], anchor: "east")
})

// ---- slide 14: Neal's funnel ----------------------------------------------------

#let funnel-figure = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let sx(x) = (calc.clamp(x, -12, 12) + 12) * 0.36
  let sy(v) = (calc.clamp(v, -8, 8) + 8) * 0.36
  for (v, x) in fnl.background {
    if calc.abs(x) <= 12 and calc.abs(v) <= 8 {
      circle((sx(x), sy(v)), radius: 0.035, fill: base.lighten(30%), stroke: none)
    }
  }
  for (v, x) in fnl.divergent {
    circle((sx(x), sy(v)), radius: 0.09, fill: rgb("#c62828"), stroke: none)
  }
  line((0, 0), (8.64, 0), stroke: 1pt + muted)
  line((0, 0), (0, 5.76), stroke: 1pt + muted)
  content((8.64, -0.2), label(size: 13pt)[$x$], anchor: "north-east")
  content((-0.2, 5.76), label(size: 13pt)[$v$ (log scale)], anchor: "north-east")
})
