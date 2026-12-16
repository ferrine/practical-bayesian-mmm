// Figures for L1. Every chart is drawn from ONE synthetic brand below, so the
// weekly data (slide 7), its traps (slide 8) and the model's decomposition
// (slide 11) are the same three years seen three ways.
#import "../../../lib/style.typ": *

#let weeks = range(156)

// Demand that exists without any advertising: trend, a yearly wave, Christmas.
#let season(w) = {
  let y = calc.rem(w, 52)
  1 + 0.08 * calc.sin(2 * calc.pi * w / 52) + 0.35 * calc.exp(-calc.pow(y - 49, 2) / 6)
}
#let baseline = weeks.map(w => 100 * (1 + 0.0025 * w) * season(w))

// Spend. TV runs in flights, one of them always before Christmas (the
// confounder); search follows demand; social comes in short bursts.
#let tv-flights = ((6, 12), (30, 36), (44, 50), (58, 64), (82, 88), (96, 102), (110, 116), (134, 140), (148, 154))
#let tv = weeks.map(w => if tv-flights.any(((a, b)) => w >= a and w <= b) { 40 } else { 0 })
#let search = weeks.map(w => 18 * season(w))
#let social = weeks.map(w => if calc.rem(w, 9) < 2 { 25 } else { 0 })

// Carry-over (geometric adstock) then saturation, the two boxes of slide 10.
#let adstock(xs, decay) = {
  let out = ()
  let carry = 0.0
  for x in xs {
    carry = x + decay * carry
    out.push(carry)
  }
  out
}
#let saturate(xs, top, half) = xs.map(x => top * (1 - calc.exp(-x / half)))

#let c-tv = saturate(adstock(tv, 0.7), 30, 70)
#let c-search = saturate(search, 6, 40)
#let c-social = saturate(adstock(social, 0.3), 14, 30)

// A deterministic wobble so the sales line looks measured, not drawn.
#let noise(w) = 4 * calc.sin(w * 12.9898) * calc.cos(w * 4.1414)
#let sales = weeks.map(w => baseline.at(w) + c-tv.at(w) + c-search.at(w) + c-social.at(w) + noise(w))

// ---- drawing helpers -------------------------------------------------------

#let poly(xs, ys, sx, sy) = xs.zip(ys).map(((x, y)) => (sx(x), sy(y)))

// A filled band between two series.
// (`paint`, not `fill`: cetz.draw exports a `fill` function the import would shadow it with.)
#let band(lower, upper, sx, sy, paint) = {
  import cetz.draw: *
  let top = weeks.map(w => (sx(w), sy(upper.at(w))))
  let bottom = weeks.rev().map(w => (sx(w), sy(lower.at(w))))
  line(..top, ..bottom, close: true, fill: paint, stroke: none)
}

#let year-ticks(sx, y0) = {
  import cetz.draw: *
  for (i, label) in ("2023", "2024", "2025").enumerate() {
    content((sx(i * 52 + 26), y0), text(size: 14pt, fill: muted, label), anchor: "north")
  }
}

// ---- slide 3: the counterfactual -------------------------------------------

#let counterfactual = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let xs = range(0, 101).map(i => i / 10)
  let without = xs.map(x => 2 + 0.25 * x + 0.25 * calc.sin(1.3 * x))
  let gap = xs.map(x => if x < 3 { 0 } else { 2.4 * (1 - calc.exp(-(x - 3) / 1.5)) })
  let with = without.zip(gap).map(((a, g)) => a + g)
  let sx(x) = 2 * x
  let sy(y) = y

  let top = xs.zip(with).map(((x, y)) => (sx(x), sy(y)))
  let bottom = xs.zip(without).rev().map(((x, y)) => (sx(x), sy(y)))
  line(..top, ..bottom, close: true, fill: effect.lighten(75%), stroke: none)
  line(..top, stroke: 3pt + effect)
  line(..xs.zip(without).map(((x, y)) => (sx(x), sy(y))), stroke: (paint: base, thickness: 3pt, dash: "dashed"))

  line((0, 0), (20.5, 0), stroke: 1pt + muted, mark: (end: ">"))
  line((0, 0), (0, 7), stroke: 1pt + muted, mark: (end: ">"))
  content((20.5, -0.3), text(size: 15pt, fill: muted)[time], anchor: "north-east")
  content((-0.3, 7), text(size: 15pt, fill: muted)[sales], anchor: "north-east")
  line((sx(3), 0), (sx(3), 6.4), stroke: (paint: muted, dash: "dotted"))
  content((sx(3), 6.6), text(size: 15pt, fill: muted)[ads start], anchor: "south")

  content((sx(10) + 0.2, sy(with.last())), text(fill: effect, weight: "bold")[with ads], anchor: "west")
  content((sx(10) + 0.2, sy(without.last())), text(fill: base, weight: "bold")[without ads], anchor: "west")
  content((sx(7.6), sy(without.at(76) + gap.at(76) * 0.5)), text(size: 17pt, fill: effect.darken(30%), weight: "bold")[what the ads caused])
})

// ---- slides 7 and 8: three years of weekly data ----------------------------

#let weekly-data(traps: false, unit: 1cm) = cetz.canvas(length: unit, {
  import cetz.draw: *
  let sx(w) = w * 0.15
  let sy-sales(y) = 4.2 + (y - 80) * 0.045
  let sy-spend(y) = y * 0.045

  // Spend panel: stacked areas.
  let zero = weeks.map(_ => 0)
  let s1 = search
  let s2 = s1.zip(tv).map(((a, b)) => a + b)
  let s3 = s2.zip(social).map(((a, b)) => a + b)
  band(zero, s1, sx, sy-spend, channel-colors.search)
  band(s1, s2, sx, sy-spend, channel-colors.tv)
  band(s2, s3, sx, sy-spend, channel-colors.social)

  // Sales line above.
  line(..weeks.map(w => (sx(w), sy-sales(sales.at(w)))), stroke: 2.5pt + ink)

  content((sx(156) + 0.2, sy-sales(sales.last())), text(weight: "bold")[sales], anchor: "west")
  content((sx(156) + 0.2, 2.5), text(fill: channel-colors.social, weight: "bold", size: 15pt)[social], anchor: "west")
  content((sx(156) + 0.2, 1.6), text(fill: channel-colors.tv, weight: "bold", size: 15pt)[TV], anchor: "west")
  content((sx(156) + 0.2, 0.5), text(fill: channel-colors.search.darken(30%), weight: "bold", size: 15pt)[search], anchor: "west")
  year-ticks(sx, -0.2)

  if traps {
    let callout(at, label, n) = {
      circle(at, radius: 0.42, fill: effect, stroke: none)
      content(at, text(fill: white, weight: "bold", size: 15pt, str(n)))
      content((at.at(0) + 0.55, at.at(1)), text(fill: effect.darken(25%), weight: "bold", size: 15pt, label), anchor: "west")
    }
    // 1 delay: after the week-36 flight ends, sales are still elevated.
    callout((sx(37), sy-sales(sales.at(37)) + 0.9), [delay], 1)
    // 2 saturation: the social bursts barely move the line.
    callout((sx(63), 3.2), [saturation], 2)
    // 3 confounding: Christmas spend and Christmas sales peak together.
    callout((sx(98), sy-sales(sales.at(101)) + 0.6), [confounding], 3)
  }
})

// ---- slide 10: the story as boxes ------------------------------------------

#let mmm-diagram = cetz.canvas(length: 1.45cm, {
  import cetz.draw: *
  let box(at, w, label, fill: white, stroke: ink) = {
    rect((at.at(0) - w / 2, at.at(1) - 0.5), (at.at(0) + w / 2, at.at(1) + 0.5), radius: 0.15, fill: fill, stroke: 1.5pt + stroke)
    content(at, text(size: 17pt, label))
  }
  let arrow(a, b) = line(a, b, stroke: 1.5pt + muted, mark: (end: ">", fill: muted))

  box((2.5, 4.2), 4.6, [baseline: season, trend], fill: base.lighten(85%), stroke: base)
  for (i, ch) in ("TV", "search", "social").enumerate() {
    let y = 2.4 - i * 1.4
    box((1.2, y), 2.0, ch)
    box((5.2, y), 3.2, [carry-over], fill: effect.lighten(88%), stroke: effect)
    box((9.4, y), 3.2, [saturation], fill: effect.lighten(88%), stroke: effect)
    arrow((2.2, y), (3.6, y))
    arrow((6.8, y), (7.8, y))
    arrow((11.0, y), (13.4, 2.0))
  }
  arrow((4.8, 4.2), (13.4, 2.4))
  box((14.6, 2.2), 2.2, [*sales*], fill: ink.lighten(90%))

  content((2.5, 5.2), text(size: 14pt, fill: muted)[story line 1], anchor: "south")
  content((5.2, -1.2), align(center, text(size: 14pt, fill: muted)[line 2 \ delay]), anchor: "north")
  content((9.4, -1.2), align(center, text(size: 14pt, fill: muted)[line 3 \ diminishing returns]), anchor: "north")
})

// ---- slide 11: what the model hands back -----------------------------------

#let decomposition = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let sx(w) = w * 0.15
  let sy(y) = y * 0.03
  let zero = weeks.map(_ => 0)
  let l1 = baseline
  let l2 = l1.zip(c-search).map(((a, b)) => a + b)
  let l3 = l2.zip(c-tv).map(((a, b)) => a + b)
  let l4 = l3.zip(c-social).map(((a, b)) => a + b)
  band(zero, l1, sx, sy, base.lighten(70%))
  band(l1, l2, sx, sy, channel-colors.search)
  band(l2, l3, sx, sy, channel-colors.tv)
  band(l3, l4, sx, sy, channel-colors.social)
  line(..weeks.map(w => (sx(w), sy(sales.at(w)))), stroke: 1.2pt + ink)

  content((sx(156) + 0.2, sy(l4.last()) + 0.5), text(fill: channel-colors.social, weight: "bold", size: 15pt)[social], anchor: "west")
  content((sx(156) + 0.2, sy(l3.last()) - 0.1), text(fill: channel-colors.tv, weight: "bold", size: 15pt)[TV], anchor: "west")
  content((sx(156) + 0.2, sy(l2.last()) - 0.7), text(fill: channel-colors.search.darken(30%), weight: "bold", size: 15pt)[search], anchor: "west")
  content((sx(156) + 0.2, sy(l1.last()) / 2), text(fill: base, weight: "bold", size: 15pt)[baseline], anchor: "west")
  year-ticks(sx, -0.2)
})
