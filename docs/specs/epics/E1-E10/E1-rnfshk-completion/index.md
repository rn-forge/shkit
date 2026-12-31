# E1 — rnfshk zsh completion

`rnfshk` is the command that manages an installed shkit: it updates it, prints
its version and removes old copies. This epic lets zsh complete its sub-commands
when you press Tab.

Half of this was already in place. `env.sh`, the file that rn-forge installers
write and your shell's rc file sources, puts `${RNF_HOME}/completions` on
`fpath`, the list of directories where zsh looks for completions. But shkit put
nothing in that directory, so `rnfshk` had none. The epic adds the missing file.
It covers zsh only.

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
