#import "@preview/touying:0.6.1": *
#import themes.university: *

#show: university-theme.with(
  aspect-ratio: "16-9",
  config-colors(
    primary: rgb("#006699"),
    secondary: rgb("#006699"),
  ),
  header-right: image("assets/TU-Signet.png", height: 2em),
  progress-bar: true,
)


#title-slide(
  title: [Attention Is All You Need],
  subtitle: [The Transformer Architecture \ A usage example in physics],
  authors: [Martin Kronberger],
  institution: [Advanced Machine Learning \ Technical Wien],
  date: datetime.today().display("[month repr:long] [day], [year]"),
)


== The Problem: Sequential Computation

#grid(
  columns: (1fr, 1fr),
  gutter: 2em,
  [
    #align(center + horizon)[
      #stack(
        dir: ltr,
        spacing: 1em,
        $x_1$,
        $arrow.r$,
        box(fill: rgb("#006699").lighten(70%), outset: 0.3em)[$h_1$],
        $arrow.r$,
        box(fill: rgb("#006699").lighten(70%), outset: 0.3em)[$h_2$],
        $arrow.r$,
        box(fill: rgb("#006699").lighten(70%), outset: 0.3em)[$h_3$],
        $arrow.r$,
        $dots.h$,
      )

      #v(2em)

      #text(size: 14pt, fill: red)[
        ✗ Must compute sequentially
      ]

      #v(1em)

      #text(size: 14pt)[
        Time complexity: $O(n)$ steps
      ]
    ]
  ],
  [
    *The Sequential Bottleneck*
    - Each hidden state depends on the previous one
    - Cannot parallelize within training examples
    - Becomes critical at longer sequences
    - GPU parallelization wasted
    - Training time scales poorly
  ],
)

== The Problem: Long-Range Dependencies

#grid(
  columns: (1fr, 1fr),
  gutter: 2em,
  [
    #align(center + horizon)[
      #v(1em)
      #text(size: 12pt)[
        "The *cat* that lived in the big house *was* hungry"
      ]

      #v(2em)

      #stack(
        dir: ltr,
        spacing: 0.5em,
        box(fill: rgb("#006699"), outset: 0.2em, radius: 3pt)[#text(
          fill: white,
        )[cat]],
        $arrow.r$,
        $arrow.r$,
        $arrow.r$,
        $arrow.r$,
        $arrow.r$,
        $arrow.r$,
        $arrow.r$,
        box(fill: rgb("#006699"), outset: 0.2em, radius: 3pt)[#text(
          fill: white,
        )[was]],
      )

      #v(2em)

      #text(size: 14pt, fill: red)[
        Path length: 7 steps
      ]

      #v(1em)

      #text(size: 12pt)[
        Information degrades over distance
      ]
    ]
  ],
  [
    *Long-Range Dependencies*
    - Signal must traverse many steps
    - Path length = $O(n)$ for distance $n$
    - Gradient flow becomes difficult
    - Hard to learn distant relationships
    - Limits model's context understanding
  ],
)

== The Encoder-Decoder Structure

#grid(
  columns: (1fr, 1fr),
  gutter: 2em,
  [
    - First bullet point
    - Second bullet point
  ],
  [
    #image("assets/ModalNet-21.png", width: 50%)
  ],
)

== The Attention Mechanism

Thank you for your attention!
