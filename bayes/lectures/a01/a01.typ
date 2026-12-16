#import "../../../lib/style.typ": *
#import "figures.typ": *

#show: course-slides.with(
  title: [The Bayesian workflow and HMC],
  subtitle: [A1 · Workflow and HMC],
  course: [Applied Bayesian Statistics],
  lecture: [Lecture 1 of 6],
)

#let pct(x) = str(calc.round(x, digits: 2))
#let k(x) = {
  let v = calc.round(x / 1000, digits: 1)
  if v > 0 { "+" + str(v) + "k" } else { "−" + str(calc.abs(v)) + "k" }
}

#title-slide()

// ---- 1 ----------------------------------------------------------------- 0:00
== Six questions your ML toolbox can't answer

#set text(size: 21pt)
#grid(
  columns: (auto, 1fr),
  column-gutter: 22pt,
  row-gutter: 13pt,
  text(fill: effect, weight: "bold")[A1], [What is the probability that variant B beats A by more than 2 points?],
  text(fill: effect, weight: "bold")[A2], [What happens to sales if we raise the price by 5%?],
  text(fill: effect, weight: "bold")[A3], [What will store \#41 sell? It opened three weeks ago.],
  text(fill: effect, weight: "bold")[A4], [50 predictors, 120 rows: which matter, and how much can they explain together?],
  text(fill: effect, weight: "bold")[A5], [How likely is demand to exceed capacity next quarter?],
  text(fill: effect, weight: "bold")[A6], [Which model's probabilities can we act on?],
)

#speaker-note[~4 min. Every question needs an explicit model of how the data arise: the white-box end of the spectrum.]

// ---- 2 ----------------------------------------------------------------- 0:04
== Flexible and explicit

#v(1fr)
#align(center, map-2x2)
#v(1fr)

#speaker-note[~5 min. "Your ML courses lived in the bottom right. This course is the top right, a corner most of you have not been told exists."]

// ---- 3 ----------------------------------------------------------------- 0:09
== What does p = 0.09 mean?

#grid(
  columns: (1fr, 1fr),
  column-gutter: 30pt,
  [
    Variant A: 39 of 300 converted (13.0%) \
    Variant B: 54 of 300 converted (18.0%)

    #v(8pt)
    lift +5.0 points \
    95% CI [−0.8, 10.8] \
    *p = 0.09*
  ],
  [
    p = 0.09 means:
    #v(6pt)
    #only("1")[
      (a) a 9% chance B is not better \
      (b) a 91% chance B is better \
      (c) if A and B were equal, data this extreme would appear 9% of the time
    ]
    #only("2-")[
      #text(fill: muted)[(a) a 9% chance B is not better] \
      #text(fill: muted)[(b) a 91% chance B is better] \
      #text(fill: effect, weight: "bold")[(c) if A and B were equal, data this extreme would appear 9% of the time]
    ]
  ],
)

#v(1fr)
#activity(2)[Vote: (a), (b) or (c)?]

#speaker-note[~8 min. Only (c) is right. "The product manager asked for (b). Your toolbox can only say (c)." Two-proportion z-test: z = 1.70.]

// ---- 4 ----------------------------------------------------------------- 0:17
== The answer she asked for

#align(center, lift-posterior)
#align(center)[P(B better at all) = #pct(ab.flat.p_lift_gt_0)]

#speaker-note[~4 min. "This is the number she asked for. Now: where did it come from?"]

// ---- 5 ----------------------------------------------------------------- 0:21
== Where 0.84 came from

$ p(p_B | y) prop "Bin"(54 | 300, p_B) dot "Beta"(p_B | 1, 1) quad => quad p_B | y tilde "Beta"(55, 247) $

#align(center, bayes-panels)

#pause
#v(1fr)
#text(fill: effect, weight: "bold")[Flat: as if +1000% were as plausible as +3%. Don't you know anything before the experiment?]

#speaker-note[~5 min. With a flat prior the posterior is the likelihood, renormalised.]

// ---- 6 ----------------------------------------------------------------- 0:26
== Before the test, what did you believe?

#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 16pt,
  [+1000% lift? \ #text(fill: muted)[very sure no]],
  [+10%? \ #text(fill: muted)[unlikely]],
  [±3%? \ #text(fill: muted)[maybe]],
)
#text(size: 16pt, fill: muted)[Say whether the change is relative or absolute.]

#pause
$ kappa = (mu (1 - mu)) / sigma^2 - 1, quad alpha = mu kappa, quad beta = (1 - mu) kappa $
History: $mu = 13%$, $sigma = 2$ points $=>$ Beta(#calc.round(ab.informed.alpha, digits: 1), #calc.round(ab.informed.beta, digits: 1)) for each arm.

#pause
#v(6pt)
Same data: #text(fill: effect, weight: "bold", size: 26pt)[P(lift > 2) = #pct(ab.informed.p_lift_gt_2pts)] #h(12pt) #text(fill: muted)[(flat: #pct(ab.flat.p_lift_gt_2pts))]

#speaker-note[~7 min. "What you knew before is part of the answer. State it, and you can defend it."]

// ---- 7 ----------------------------------------------------------------- 0:33
== She doesn't care about lift. She cares about money.

$ "profit" = #ab.profit.value dot #ab.profit.users dot (p_B - p_A) - #ab.profit.cost $

#align(center, profit-posterior)
#align(center)[
  E[profit] = #k(ab.profit.mean) #h(16pt)
  P(profit > 0) = #pct(ab.profit.p_positive) #h(16pt)
  90%: [#k(ab.profit.q05), #k(ab.profit.q95)]
]

#speaker-note[~5 min. "Positive on average, and a 39% chance of losing money. Whether to ship is now a business question with honest odds." Money figures are illustrative.]

// ---- 8 ----------------------------------------------------------------- 0:38
== The workflow, and the box we open next

#v(1fr)
#only("1")[#align(center, workflow())]
#only("2-")[#align(center, workflow(fit-open: true))]
#v(1fr)
#only("2-")[#text(fill: effect, weight: "bold")[Today "fit" was a formula: Beta(55, 247). Luck. Add one covariate and the formula is gone.]]

#speaker-note[~3 min. The next 45 minutes open the fit box.]

// ---- 9 ----------------------------------------------------------------- 0:41
== Every answer is an average over samples

#v(1fr)
$ EE[f(theta) | y] approx 1/S sum_(s=1)^S f(theta_s), quad "error" approx "sd"(f) / sqrt("ESS") $
#v(1fr)
#align(center, text(size: 26pt, weight: "bold")[How do we get $theta_s tilde p(theta | y)$?])
#v(1fr)

#speaker-note[~4 min. Depth for the HMC half: the lecturer's practical-bayes lecture 2.]

// ---- 10 ---------------------------------------------------------------- 0:45
== Blind steps vs a skateboard

#grid(
  columns: (1fr, 1fr),
  column-gutter: 20pt,
  [
    #align(center, sampler-panel("rw"))
    #align(center, text(size: 17pt)[random walk: blind, it never knows which way is downhill])
  ],
  [
    #pause
    #align(center, sampler-panel("hmc"))
    #align(center, text(size: 17pt)[HMC: a skateboard in the bowl $-log p(theta | y)$])
  ],
)

#speaker-note[~6 min. Same start, same posterior (correlation 0.95). HMC needs physics, gradients and numerical integration.]

// ---- 11 ---------------------------------------------------------------- 0:51
== Position, momentum, energy

$Theta in RR^d$: position, the parameters. #h(18pt) $Delta in RR^d$: momentum, $Delta tilde "Normal"(0, M)$.

#v(1fr)
$ H(Delta, Theta) = -log p(Delta | Theta) - log p(Theta | y) = underbrace(K(Delta), "kinetic") + underbrace(V(Theta), "potential: the bowl") $
#v(1fr)

#speaker-note[~7 min. "The bowl is the posterior turned upside down. Deep where the posterior is high."]

// ---- 12 ---------------------------------------------------------------- 0:58
== How the skateboard moves

#v(1fr)
$ (d Theta) / (d t) = (partial H) / (partial Delta), quad (d Delta) / (d t) = - (partial H) / (partial Theta) $
#v(1fr)
#align(center, text(fill: effect, weight: "bold")[$H$ is conserved along the path.])
#v(1fr)

#speaker-note[~6 min. "It neither stops nor flies off. It travels far, and the proposal is almost always accepted."]

// ---- 13 ---------------------------------------------------------------- 1:04
== Leapfrog, and one HMC draw

#grid(
  columns: (1.1fr, 1fr),
  column-gutter: 24pt,
  align(center + horizon, leapfrog-figure),
  [
    + *kick:* a fresh momentum $Delta tilde "Normal"(0, M)$
    + *roll:* $L$ leapfrog steps of size $epsilon$
    + *accept* if the energy error is small

    #v(12pt)
    #text(size: 16pt, fill: muted)[NUTS chooses $L$ for you (Hoffman & Gelman).]
  ],
)

#speaker-note[~7 min. Students write this in Seminar 1.]

// ---- 14 ---------------------------------------------------------------- 1:11
== When the skateboard flies off

#grid(
  columns: (1fr, 1fr),
  column-gutter: 24pt,
  [
    A *divergence*: the energy error explodes, the leapfrog path leaves the true one.

    #v(8pt)
    Bad geometry:
    - strong correlations
    - narrow funnels
    - a strong likelihood
    - uneven posteriors
  ],
  [
    #align(center, funnel-figure)
    #align(center, text(size: 15pt, fill: muted)[Neal's funnel: #fnl.n_divergent divergent transitions in #fnl.draws, all in the neck])
  ],
)

#speaker-note[~6 min. "Not a bug. Your model talking. We fix this funnel in A3."]

// ---- 15 ---------------------------------------------------------------- 1:17
== Reading the diagnostics

#set text(size: 19pt)
#table(
  columns: (auto, auto, 1fr),
  stroke: (x, y) => if y == 0 { (bottom: 1pt + ink) } else { (bottom: 0.5pt + rule) },
  inset: (x: 10pt, y: 8pt),
  [*Diagnostic*], [*Worry when*], [*It means*],
  [Divergences], [any], [bad geometry somewhere: look where they cluster],
  [R-hat], [above 1.01], [chains disagree: not the same posterior],
  [ESS (bulk, tail)], [below ~400], [too few effectively independent draws],
  [Trace plot], [trends, stuck stretches], [poor mixing; healthy chains overlap like caterpillars],
)

#speaker-note[~5 min. The thresholds students apply from Seminar 1 on.]

// ---- 16 ---------------------------------------------------------------- 1:22
== One down, five to go

#set text(size: 21pt)
#grid(
  columns: (auto, auto, 1fr),
  column-gutter: 18pt,
  row-gutter: 13pt,
  text(fill: effect)[✓], text(weight: "bold")[A1], [P(B beats A by more than 2 points)? #text(fill: effect, weight: "bold")[#pct(ab.informed.p_lift_gt_2pts)]],
  [], text(fill: effect, weight: "bold")[A2], text(fill: effect, weight: "bold")[What happens to sales if we raise the price by 5%?],
  [], text(fill: muted)[A3], text(fill: muted)[What will store \#41 sell?],
  [], text(fill: muted)[A4], text(fill: muted)[Which of 50 predictors matter?],
  [], text(fill: muted)[A5], text(fill: muted)[P(demand > capacity)?],
  [], text(fill: muted)[A6], text(fill: muted)[Which model can we bet on?],
)

#v(1fr)
#text(weight: "bold")[Your gradient boosting will answer A2 confidently. Next week: why it is wrong.]

#speaker-note[~2 min, then questions until 1:30.]
