# E1 — rnfshk zsh completion

|  |  |
| -- | -- |
| **State** | Closed |
| **Start Date** | 2026-12-13 |
| **Closed Date** | 2026-12-13 |

<!-- BEGIN derived features -->

| Feature | State | Iteration | Stories |
| -- | -- | -- | -- |
| [F1.1 — Install a zsh completion for rnfshk](F1.1-zsh-completion.md) | Closed | release-1 | 1 Closed |

<!-- END derived features -->

`rnfshk <Tab>` completes the sub-commands in zsh. The rn-forge home's `env.sh`
already puts `${RNF_HOME}/completions` on zsh's `fpath`. shkit ships nothing
there yet, so `rnfshk` gets no completions.
