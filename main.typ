#import "@preview/touying:0.6.1": *
#import themes.metropolis: *
#import "@preview/fletcher:0.5.8": diagram, edge, node, shapes.diamond
#import "@preview/showybox:2.0.4": showybox
#import "@preview/plotsy-3d:0.2.1": *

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
  institution: [Advanced Machine Learning -- WS 2025 \ TU Wien],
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
    - Some History

    - Problems they tried to solve

    - The attention mechanism and multi-Head Attention

    - Encoder-Decoder structure of the Transformer
  ],
  [
    *Equivariant Transformers*
    - Double exchange model

    - Self Learning Monte Carlo

    - Invariance and Equivariance

    - Equivariant effective model

    - Results and scaling
  ],
)

#title-slide(
  title: text(size: 30pt)[
    Attention is all you need\
    #text(size: 12pt)[_Ashish Vaswan, Noam Shazeer and others_]
  ],
)

== Before the Transformer

#slide(
  composer: (1fr, 1fr),
  [
    *Goal:* Translate sequences (e.g., text).


    *Building Blocks:*
    - Mostly Recurrent Neural Networks (RNNs).

    - More modern versions used an Attention Mechanism in some places

    - Used to map connections between input and output tokens

    *Transformer innovation:*

    "What if we used *only* attention?"
  ],
  [
    #image("assets/attention-map.png", width: 100%)
  ],
)

== Problem 1: Long-Range Dependencies
#slide(
  composer: (1fr, 1fr),

  [
    *Long-Range Dependencies*
    - A key challenge for both RNNs and CNNs

    - Signal must traverse many steps

    - Path length grows with the distance

    - Hard to learn distant relationships

    - Limits model's context understanding
  ],
  [
    #image("assets/diagrams-long-range-dependencies.pdf", width: 100%)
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
    #image("assets/diagrams-sequential.pdf", width: 100%)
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

== Encoder-Decoder Architecture

#slide(
  composer: (1.5fr, 1fr),
  [
    *Goal:* Translate text sequences\

    English → German

    *Architecture:*
    - *Encoder:*
      - Process input sequence → representations

    - *Decoder:*
      - Generate output sequence autoregressively
      - While attending to the input through the encoder

  ],
  [#align(center)[#image("assets/diagrams-encoder-decoder.pdf", height: 100%)]],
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

== Results and Summary

== Summary: Attention is All You Need

#slide[
  #grid(
    columns: (1fr, 1fr),
    gutter: 2em,
    [
      === The Revolution

      *Before:* Sequential processing (RNNs)
      - Long-range dependencies: $O(n)$ steps
      - Cannot parallelize within examples
      - Slow training

      #v(1em)

      *After:* Pure attention (Transformer)
      - Long-range dependencies: $O(1)$ steps
      - Fully parallelizable
      - Fast, scalable training

      #v(1em)

    ],
    [
      === Key Results

      *Translation Quality*
      - BLEU 28.4 (EN→DE): +2.0 over previous SOTA
      - BLEU 41.8 (EN→FR): new record
      - Trained in 3.5 days vs weeks for RNNs

      *Legacy:* Foundation for GPT, BERT, and modern LLMs
    ],
  )
]

#title-slide(
  title: text(size: 30pt)[
    Self-learning Monte Carlo with equivariant Transformer \
    #text(size: 12pt)[_Yuki Nagai, Akio Tomiya_  ]
  ],
  subtitle: [
  ],
  authors: [Martin Kronberger],
  institution: [Advanced Machine Learning -- WS 2025 \ TU Wien],
  date: datetime.today().display("[month repr:long] [day], [year]"),
)

== Motivation: Why This Work?

#slide(
  composer: (1fr, 1fr),
  [
    === The Physics Question

    *Double Exchange Model:* electrons coupled to classical spins

    #v(1em)

    *What we want:* Physical observables
    - Magnetization, phase transitions, correlations
    - Requires sampling from Boltzmann distribution $W(\{bold(S)\})$

    #v(1em)

  ],
  [
    === The problem:
    Computing $W$ requires full diagonalization → *extremely expensive!*

    === The Goal
    *Accelerate Monte Carlo sampling while keeping results exact*
  ],
)

== The Double Exchange model

#slide(
  composer: (1fr, 1fr),
  [
    === Original Hamiltonian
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
    #align(center)[
      #image("assets/diagrams-double-exchange.pdf", height: 80%)
    ]
  ],
)

#slide(
  composer: (1fr, 1fr),
  [

    Partition function:

    #v(0.5em)

    $ Z = sum_({bold(S)}) W({bold(S)}) $

    Boltzmann weight:

    #box()[
      $ W({bold(S)}) = product_n [1 + e^(-beta(mu - E_n ({bold(S)})))] $
    ]

    #v(0.5em)

    where $E_n ({bold(S)})$ = eigenvalues for fixed spins

    #v(1em)
    *Problem:* Computing $W({bold(S)})$ requires full diagonalization!

  ],
  [
    #align(center)[
      #image("assets/diagrams-double-exchange-simple.pdf", height: 80%)
    ]
  ],
)

== Self-Learning Monte Carlo (SLMC)

#slide(
  composer: (1.5fr, 1fr),
  [
    *Build effective model*

    Train $H_"eff"$ to approximate:
    $ W({bold(S)}) approx W_"eff"({bold(S)}) = exp(-beta H_"eff") $

    *Proposal chain (run n-times)*

    - Use cheap $W_"eff"$ to generate proposals:

    - Accept/Reject using previous $W_"eff"$

    *Accept/Reject*

    $
      A({bold(S)'}, {bold(S)}) = min(1, W({bold(S)'}) / W({bold(S)}) dot.c (W_"eff" ({bold(S)}) ) / (W_"eff" ({bold(S)'})))
    $
  ],
  [
    #image("assets/diagrams-self-learning-monte-carlo.pdf", height: 100%)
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
    #image("assets/diagrams-hamiltonian-invariance.pdf", height: 100%)
  ],
)

== Invariance vs Equivariance: Key Concepts

#slide(
  composer: (1.5fr, 1fr),
  [
    #box()[

      A function $f$ is *invariant* under rotations \ if rotating the input doesn't change the output:

      $ f(R bold(x)) = f(bold(x)) $
    ]

    *Example:* Distance from origin
    $ f(bold(x)) = ||bold(x)|| $

    Rotate the point → distance stays the same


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
      A function $f$ is *equivariant* under rotations \ if rotating the input rotates the output:
      $ f(R bold(x)) = R f(bold(x)) $
    ]

    *Example:* Inverting Pictures

    $
      "Rotate" arrow "Invert" \ hat(=) \ "Invert" arrow "Rotate"
    $


    *For spins:* Effective spin field $bold(S)_"eff"$ is equivariant
    #v(1em)
    $ bold(S)_"eff" (R bold(S)) = R bold(S)_"eff" (bold(S)) $
  ],
  [
    #image("assets/diagrams-equivariance.pdf", width: 100%)
  ],
)


== Building an Effective Model

#slide(
  composer: (1fr, 1fr),
  [
    1. *Gram Matrix* (invariant):

    Represents the main building block
    #box[
      $ G(bold(S)) = bold(S) bold(S)^T $
    ]

    2. *Query, Key, Value* (equivariant):
    #box[
      $
        bold(S)^I = hat(W)^I bold(S) = sum_(chevron.l i, j chevron.r_n) A_n S_(j mu)
      $
      where $I = K, Q, V$ \
    ]
    and $hat(W)^I$ are learned parameters
  ],
  [
    #align(center)[
      #image("assets/diagrams-encoder-equivariant.pdf", height: 130%)
    ]
  ],
)

#slide(
  composer: (1fr, 1fr),
  [
    3. *Attention weights* (invariant):
    #box[
      $ M_(i j) = sigma(1/sqrt(3) sum_mu S^Q_(i mu) S^K_(j mu)) $
    ]

    4. *Effective Spin Field* (equivariant):
    #box[
      $ bold(S)_"eff" = M bold(S)^V $
    ]


    5. *Effective Hamiltonian*: (invariant)
    #box[
      $ H_"eff" = "Tr"[bold(S)_"eff" (hat(J) bold(S)_"eff")^T] + E_0 $
    ]
  ],
  [
    #align(center)[
      #image("assets/diagrams-attention-equivariant.pdf", height: 100%)
    ]
  ],
)
== Summary: Equivariant Transformers for Physics Simulations

#slide[
  #grid(
    columns: (1fr, 1fr),
    gutter: 2em,
    [
      *Work done:*
      - Transformer architecture (long-range correlations)

      - Equivariance constraints (physical symmetries)

      *Key Results:*
      - Acceptance ratio improves from ~21% (linear) to ~80% (6-layer Transformer)

      - Exhibits scaling law similar to large language models

      - Parameter count independent of system size $N$
    ],
    [
      *Accelerates Monte Carlo*
      - Fewer expensive diagonalizations needed

      - Self-improving during simulation

      *Generalizable approach:*
      - Works across temperature ranges

      - Reproduces antiferromagnetic phase transitions

      - Framework applies to other physics systems

    ],
  )
]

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
  institution: [Advanced Machine Learning -- WS 2025 \ TU Wien],
  date: datetime.today().display("[month repr:long] [day], [year]"),
)
== Full Transformer
#align(center)[#image("assets/diagrams-transformer.pdf", height: 120%)]
