#import "@preview/touying:0.6.1": *
#import themes.metropolis: *
#import "@preview/fletcher:0.5.8": diagram, edge, node, shapes.diamond
#import "@preview/showybox:2.0.4": showybox

#let blue = blue.darken(30%)
#show: metropolis-theme.with(
  aspect-ratio: "16-9",
  config-colors(
    primary: blue,
    secondary: blue,
  ),
  progress-bar: true,
)

#title-slide(
  title: text(size: 30pt)[
    Attention is all you need\
    #text(size: 12pt)[_Ashish Vaswan, Noam Shazeer and others_]
    #line(length: 90%, stroke: 1pt + blue)
    Self-learning Monte Carlo with equivariant Transformer \
    #text(size: 12pt)[_Yuki Nagai, Akio Tomiya_  ]
  ],
  subtitle: [
  ],
  authors: [Martin Kronberger],
  institution: [Advanced Machine Learning \ Technical Wien],
  date: datetime.today().display("[month repr:long] [day], [year]"),
)

#let box(body, ..opts) = {
  showybox(
    frame: (
      border-color: blue,
      title-color: blue,
      thickness: 1pt,
    ),
    ..opts,
    [
      #align(center)[#body]
    ],
  )
}

== Overview:

#slide(
  composer: (1fr, 1fr),
  [
    *Transformer Architecture*
    - Problems they tried to solve

    - The attention mechanism and multi-Head Attention

    - Encoder-Decoder structure of the Transformer
  ],
  [
    *Equivariant Transformers*
    - What is Invariance and Equivariance

    - Introducing the double exchange model

    -
  ],
)

#title-slide(
  title: text(size: 30pt)[
    Attention is all you need\
    #text(size: 12pt)[_Ashish Vaswan, Noam Shazeer and others_]
  ],
)

== Problem 1: Long-Range Dependencies
#slide(
  composer: (1fr, 1fr),

  [
    *Long-Range Dependencies*
    - Signal must traverse many steps

    - Path length = $O(n)$ for distance $n$

    - Gradient flow becomes difficult

    - Hard to learn distant relationships

    - Limits model's context understanding
  ],
  [
  ],
)

== Problem 2: Sequential Computation

#grid(
  columns: (1fr, 1fr),
  gutter: 2em,
  [
    *The Sequential Bottleneck*
    - Each hidden state depends on the previous one

    - Cannot parallelize within training examples

    - Becomes critical at longer sequences

    - GPU parallelization wasted

    - Training time scales poorly
  ],
  [
  ],
)


== Attention Mechanism

#slide(
  composer: (1.5fr, 1fr),
  [
    #box[
      $
        "Attention"(Q, V, K)
        equiv
        "softmax"( (Q K^T) / sqrt(d_k) ) V
      $
    ]
    *Database analogy:*\
    Queries: what is the token looking for?

    Keys: how relevant is the token?

    Values: which tokens should be aggregated?
  ],
  [
    #image("assets/diagrams-attention.pdf", width: 100%)
  ],
)

== Multi Head Attention

#slide(
  composer: (1.5fr, 1fr),
  [
    #box[
      $
        "MultiHead"(Q, V, K)
        equiv
        "Concat" (h_1, dots, h_h) W^O
      $
      where
      $ "h"_i = "Attention"(Q W^Q_i, K W^K_i, V W^V_i ) $
    ]
    #v(0.5em)

    *Advantage:*

    Each head can focus on different aspects:
    - Syntactic relationships

    - Semantic meaning

    - Positional patterns
  ],
  [

    #align(center)[#image(
      "assets/diagrams-multi-head-attention.pdf",
      height: 100%,
    )]
  ],
)

== Basic Encoder-Decoder Architecture

#slide(
  composer: (1.5fr, 1fr),
  [
    *Goal:* Translate text sequences\

    English → German

    *Transformer innovation:*

    "What if we used *only* attention?"

    *Architecture:*
    - *Encoder:*
    Process input sequence → representations

    - *Decoder:*
      - Generate output sequence autoregressively
      - While attending to the input through the encoder

  ],
  [#align(center)[#image("assets/encoder-decoder.pdf", height: 100%)]],
)
== Encoder

#slide(
  composer: (1.5fr, 1fr),
  [
    *Role:* Process entire input sequence in parallel

    1. *Self-attention:*
      - Every position attends to every other position

    2. *Feed-forward:*
      - Independent processing per position

      - $d_"model" = 512 arrow.r d_"ff" = 2048 arrow.r 512$

    *Output:* Rich contextual representations

    Each position encodes information about itself *and* its relationship to all other positions
  ],
  [#align(center)[#image("assets/diagrams-encoder.pdf", height: 150%)]],
)

== Decoder

#slide(
  composer: (1.5fr, 1fr),
  [
    *Purpose:* Generate output sequence one token at a time

    1. *Masked self-attention*
      - Prevents "looking ahead" during generation

    2. *Cross-attention (encoder-decoder attention)*
      - Queries from decoder

      - Keys & Values from encoder output

      - Allows attending to input sequence

    3. *Feed-forward network*
    *Generation:* Predict next token given previous tokens + input

  ],
  [#align(center)[#image("assets/diagrams-decoder.pdf", height: 140%)]],
)

#title-slide(
  title: text(size: 30pt)[
    Self-learning Monte Carlo with equivariant Transformer \
    #text(size: 12pt)[_Yuki Nagai, Akio Tomiya_  ]
  ],
)

== The Double Exchange model

#slide(
  composer: (1fr, 1fr),
  [
    #v(0.5em)
    #box()[$ H = H_F + H_"ex" $]
    #v(0.5em)

    *Fermionic part:*
    - Electrons hop between sites
    - Independent of the spin configuration

    #v(0.5em)

    *Spin coupling:*

    #v(0.5em)

    $ H_"ex" = J/2 sum_i bold(S)_i dot.c hat(bold(sigma))_i $

    #v(0.5em)

    - Classical spins $bold(S)_i$ couple to electron spins
  ],
  [
    === Effective Spin Problem
    Partition function:
    $ Z = sum_({bold(S)}) W({bold(S)}) $

    #v(0.5em)

    #box()[

      Boltzmann weight:
      $ W({bold(S)}) = product_n [1 + e^(-beta(mu - E_n ({bold(S)})))] $
    ]

    #v(0.5em)

    where $E_n ({bold(S)})$ = eigenvalues for fixed spins

    #v(1em)

    *Result:* Sample spin configurations only, \
    fermions encoded in $W({bold(S)})$
  ],
)

== Self-Learning Monte Carlo (SLMC)

=== The Challenge

Want to sample spin configurations with probability:
$ W({bold(S)}) = product_n [1 + e^(-beta(mu - E_n({bold(S)})))] $

*Problem:* Computing $W({bold(S)})$ requires full diagonalization!

→ Expensive for each Monte Carlo step

#slide(
  composer: (1fr, 1fr),
  [
    *Step 1: Build effective model*

    Train $H_"eff"$ to approximate:
    $ W_"eff"({bold(S)}) approx W({bold(S)}) $

    *Step 2: Proposal chain*

    Use cheap $W_"eff"$ to generate proposals:
    $ {bold(S)} arrow.r {bold(S)'} $

    *Step 3: Accept/Reject*

    $
      A({bold(S)'}, {bold(S)}) = min(1, W({bold(S)'}) / W({bold(S)}) dot.c W_"eff"({bold(S)}) / W_"eff"({bold(S)'}))
    $

    Only compute expensive $W$ here!
  ],
  [
    *The Magic:*

    - Generate many proposals with $W_"eff"$ (cheap)
    - Only evaluate $W$ once per accepted config (expensive)
    - Self-improve: train $H_"eff"$ on generated samples

    #v(1em)

    *Result:* Drastically reduced autocorrelation time
  ],
)

== Invariance vs Equivariance: Key Concepts

#slide(
  composer: (1.5fr, 1fr),
  [
    #box()[

      A function $f$ is *invariant* if rotating the input doesn't change the output:

      $ f(R bold(x)) = f(bold(x)) $
    ]

    #v(1em)

    *Example:* Distance from origin
    $ f(bold(x)) = ||bold(x)|| $

    Rotate the point → distance stays the same

    #v(1em)

    *For spins:* Energy $H({bold(S)})$ should be invariant

    $ H({R bold(S)}) = H({bold(S)}) $
  ],
  [
    #only(1)[
      #align(center)[
        #image(
          "assets/diagrams-invariance-before.pdf",
          height: 100%,
        )]

    ]

    #only(2)[
      #align(center)[#image(
        "assets/diagrams-invariance-after.pdf",
        height: 100%,
      )]
    ]
  ],
)

== Equivariance
#slide(
  composer: (1.5fr, 1fr),
  [
    #box()[
      A function $f$ is *equivariant* if rotating the input rotates the output:
      $ f(R bold(x)) = R f(bold(x)) $
    ]

    #v(1em)

    *Example:* Gradient field
    $ f(bold(x)) = nabla phi(bold(x)) $

    Rotate the input → output rotates the same way

    #v(1em)

    *For spins:* Effective spin field $bold(S)_"eff"$ is equivariant
    #v(1em)
    $ bold(S)_"eff"(R bold(S)) = R bold(S)_"eff"(bold(S)) $
  ],
  [
    Some

  ],
)


== Symmetry of the Original Hamiltonian

#slide(
  composer: (1fr, 1fr),
  [
    === Physical Symmetry

    The original Hamiltonian has

    *O(3) symmetry*:

    $ H(bold(S)) = H(R bold(S)) $

    for any rotation $R$ in spin space.

    #v(1em)

    *Why?*
    - Hopping $H_F$: no spin dependence
    - Coupling $H_"ex" = J/2 sum_i bold(S)_i dot.c hat(bold(sigma))_i$: \
      dot product invariant under joint rotation

    #v(1em)

    *No preferred direction in spin space!*

  ],
  [
    === Effective Model Must Respect This

    Boltzmann weight is symmetric:
    $ W({bold(S)}) = W({R bold(S)}) $

    #v(1em)

    Since $W_"eff" = e^(-beta H_"eff")$, we need:
    $ H_"eff" (bold(S)) = H_"eff" (R bold(S)) $

    #v(1em)

    *Solution:* Build $H_"eff"$ from rotationally \
    invariant quantities (dot products, Gram matrix)
  ],
)
