---
theme:
    name: terminal-light
    override:
        typst:
            colors:
                background: 202020
                foreground: ffffff
---

Attention mechanism
===================

<!-- column_layout: [2, 1] -->

<!-- column: 0 -->

This is some code I like:

<!-- column: 1 -->

```typst +render
$ "Attention"[] = (Q dot K) / sqrt(d_k) $
```

<!-- reset_layout -->

Because we just reset the layout, this text is now below both of the columns.
