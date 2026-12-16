#import "../../../lib/style.typ": *
#import "figures.typ": counterfactual, weekly-data, mmm-diagram, decomposition

#show: course-slides.with(
  title: [What did my marketing money actually do?],
  subtitle: [B1 · Why measure],
  course: [Advanced Bayesian MMM],
  lecture: [Lecture 1 of 6],
)

#title-slide()

// ---- 1 · hook --------------------------------------------------------- 0:00
== eBay turned off its ads. Nothing happened.

#v(1fr)
#grid(
  columns: (auto, 1fr),
  column-gutter: 28pt,
  row-gutter: 18pt,
  text(fill: muted)[Brand-keyword search ads], [*paused*],
  text(fill: muted)[Clicks from those ads], [*gone*],
  text(fill: muted)[Sales], text(fill: effect, weight: "bold")[almost unchanged],
)
#v(1fr)
#source[Blake, Nosko & Tadelis (2015). Consumer heterogeneity and paid search effectiveness. _Econometrica_ 83(1).]

#speaker-note[~4 min. "Those clicks were customers who were coming anyway." Do not name any concept yet.]

// ---- 2 · why did the clicks lie --------------------------------------- 0:04
== Why did the clicks lie?

A person types *"ebay"* into Google. #linebreak()
They click the ad at the top. #linebreak()
They buy.

#v(12pt)
#text(size: 28pt, weight: "bold")[Did the ad cause the purchase?]

#v(1fr)
#activity(2)[Discuss with your neighbour.]

#pause
#v(10pt)
#text(fill: effect, weight: "bold")[They were already on their way. The ad only stood in the doorway.]

#speaker-note[~7 min including collecting answers. Students should reach "they were searching for eBay anyway" themselves: selection, before it has a name.]

// ---- 3 · counterfactual ----------------------------------------------- 0:11
== The only question that matters

#align(center, counterfactual)
#align(center, text(fill: muted)[We only ever see #text(fill: effect, weight: "bold")[one] of the two lines.])

#speaker-note[~5 min. "eBay could see the top line. The question was always the bottom one."]

// ---- 4 · two questions ------------------------------------------------ 0:16
== Two different questions

#grid(
  columns: (1fr, 1fr),
  column-gutter: 36pt,
  block(inset: 18pt, stroke: (top: 4pt + muted), width: 100%)[
    #text(fill: muted, weight: "bold", size: 18pt)[ATTRIBUTION] \
    #v(4pt)
    Who touched the customer before the sale?
  ],
  block(inset: 18pt, stroke: (top: 4pt + effect), width: 100%)[
    #text(fill: effect, weight: "bold", size: 18pt)[INCREMENTALITY] \
    #v(4pt)
    Which sales would not exist without the ad? \
    #text(fill: muted, size: 17pt)[the shaded gap]
  ],
)

#v(1fr)
#pause
eBay's ads scored *high* on the first and *near zero* on the second.

#speaker-note[~4 min. This course answers the second question.]

// ---- 5 · how would you measure it ------------------------------------- 0:20
== You are eBay's analyst. How do you see the bottom line?

#v(1fr)
#activity(3)[Ideas from the room. We write them on the board.]
#v(1fr)

#pause
#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 20pt,
  [*Switch it off* \ #text(fill: muted)[experiment]],
  [*Compare regions* \ #text(fill: muted)[geo test]],
  [*Compare periods* \ #text(fill: muted)[time series]],
)

#speaker-note[~8 min. Each answer becomes a later slide; the last one becomes MMM.]

// ---- 6 · experiments -------------------------------------------------- 0:28
== Experiments see the gap. Once.

#grid(
  columns: (1fr, 1fr),
  column-gutter: 36pt,
  [
    Ads *on* group #h(1fr) sales A \
    Ads *off* group #h(1fr) sales B \
    #line(length: 100%, stroke: 1pt + rule)
    #text(fill: effect, weight: "bold")[effect = A − B]
  ],
  [
    #pause
    But each test covers
    - one channel, one spend level, one period
    - costs revenue while ads are off
    - national TV cannot be switched off
  ],
)

#v(1fr)
#pause
#align(center, text(size: 26pt, weight: "bold")[An experiment is a photograph. The budget needs a film.])

#speaker-note[~7 min. Experiments come back in L9 as calibration.]

// ---- 7 · the film ----------------------------------------------------- 0:35
== The film you already own

#align(center, weekly-data())
#align(center, text(fill: muted)[Weekly. Every channel. Years of it. No tracking needed.])

#speaker-note[~4 min. Ask: "Can we read the gap from this?"]

// ---- 8 · room spots the traps ----------------------------------------- 0:39
== What do you see?

#only(1)[
  #align(center, weekly-data(unit: 0.8cm))
  #activity(2)[Point at anything suspicious.]
]
#only(2)[
  #align(center, weekly-data(traps: true, unit: 0.8cm))
  #grid(
    columns: (1fr, 1fr, 1fr),
    column-gutter: 16pt,
    text(size: 17pt)[*1 Delay* \ sales keep rising after a flight ends],
    text(size: 17pt)[*2 Saturation* \ double the spend, not double the sales],
    text(size: 17pt)[*3 Confounding* \ spend and sales both peak at Christmas],
  )
]

#speaker-note[~8 min. Reveal the callouts only after the room has spoken. Seeds L2 (confounding) and L4 (delay, saturation).]

// ---- 9 · a model is a story ------------------------------------------- 0:47
== A model is a story about how sales happen

+ A baseline moves with season and trend.
+ Ads add to it, with delay.
+ Each extra dollar adds a little less.

#v(1fr)
#pause
#text(weight: "bold")[Write the story. Then let the data say how strong each part is.]

#speaker-note[~6 min. "Each line of the story answers one trap you just found." L3 turns this into Bayesian inference.]

// ---- 10 · MMM ----------------------------------------------------------- 0:53
== The story has a name: Marketing Mix Modelling

#v(1fr)
#align(center, mmm-diagram)
#v(1fr)

#speaker-note[~6 min. "MMM is this story, fitted to the film." The orange boxes are L4.]

// ---- 11 · what the model hands back ----------------------------------- 0:59
== What the model hands back

#align(center, decomposition)
#v(6pt)
#grid(
  columns: (auto, auto, auto, 1fr),
  column-gutter: 32pt,
  text(fill: muted)[ROAS],
  [TV *1.8*], [search *0.9*], [social *1.3*],
)
#source[Illustrative numbers on a synthetic brand.]

#speaker-note[~6 min. "The baseline band is the without-ads line from slide 3, estimated."]

// ---- 12 · limits ------------------------------------------------------ 1:05
== What the model cannot see

- individual customers: MMM sees totals only
- a channel whose spend never changed
- two channels that always move together
- spend levels it has never seen

#v(1fr)
#pause
#text(fill: effect, weight: "bold")[Half of this course is about these four.]

#speaker-note[~6 min. Seeds L5 (identifiability), L9 (experiments), L10 (extrapolation).]

// ---- 13 · why now + tools --------------------------------------------- 1:11
== Why everyone is building MMM again

Cookies are fading and phones ask before tracking: user-level attribution goes dark. #linebreak()
MMM needs only aggregate spend and sales.

#v(12pt)
Open source: Google Meridian · Meta Robyn · PyMC-Marketing

#v(1fr)
#grid(
  columns: (1fr, 1fr),
  column-gutter: 36pt,
  block(inset: 16pt, stroke: (left: 4pt + base))[*PyMC-Marketing* \ #text(fill: muted)[you build the model]],
  block(inset: 16pt, stroke: (left: 4pt + effect))[*Nash Lab* \ #text(fill: muted)[it runs in production]],
)

#speaker-note[~5 min. "The industry is coming back to this, and you will learn the version it is coming back to."]

// ---- 14 · cliffhanger ------------------------------------------------- 1:16
== Isn't this just a regression?

#v(1fr)
#align(center, text(size: 30pt)[`sales ~ TV + search + social + season`])
#v(1fr)

#pause
Try it in the seminar.
#pause
You will get an answer.
#pause
#text(fill: effect, weight: "bold", size: 30pt)[It will be wrong.]

#speaker-note[~2 min, then questions until 1:30. Leads into Seminar 1 (scikit-learn) and L2.]
