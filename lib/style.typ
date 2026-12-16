// Shared look of every lecture: touying's Metropolis theme on a white page,
// Fira Sans for text, Fira Math for formulas, Fira Mono for code.
#import "@preview/touying:0.7.4": *
#import themes.metropolis: *
#import "@preview/cetz:0.5.2"

// One palette for slides and figures. Ink and paper carry the text; the two
// accents carry meaning and are used for nothing else: `effect` is what
// marketing caused, `base` is what would have happened anyway.
#let ink = rgb("#1f2a30")
#let muted = rgb("#6b7780")
#let rule = rgb("#d7dde1")
#let effect = rgb("#e0701b")
#let base = rgb("#2f6f8f")
#let channel-colors = (
  tv: rgb("#2f6f8f"),
  search: rgb("#8fb8cc"),
  social: rgb("#c9a227"),
)

#let course-slides(title: [], subtitle: [], lecture: [], body) = {
  show: metropolis-theme.with(
    aspect-ratio: "16-9",
    footer: self => self.info.subtitle,
    config-info(
      title: title,
      subtitle: subtitle,
      author: [Advanced Marketing Mix Modelling],
      date: lecture,
    ),
    config-colors(
      primary: effect,
      primary-light: effect.lighten(60%),
      secondary: ink,
      neutral-lightest: white,
      neutral-dark: ink,
      neutral-darkest: ink,
    ),
  )
  set text(font: "Fira Sans", size: 22pt, fill: ink)
  show math.equation: set text(font: "Fira Math")
  show raw: set text(font: "Fira Mono")
  body
}

// A room activity: what students do and for how long.
#let activity(minutes, body) = block(
  width: 100%,
  inset: (x: 18pt, y: 12pt),
  radius: 4pt,
  fill: effect.lighten(88%),
  stroke: (left: 4pt + effect),
)[#text(fill: effect, weight: "bold")[Your turn · #minutes min] #h(10pt) #body]

// A source line at the foot of a slide.
#let source(body) = place(bottom + left, dy: -4pt, text(size: 13pt, fill: muted, body))
