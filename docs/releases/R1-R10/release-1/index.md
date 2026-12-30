# Release 1 — v1.1.0

After you update to `v1.1.0`, zsh completes the sub-commands of `rnfshk`, the
command that manages an installed shkit, when you press Tab. For that, your
shell's rc file must source `env.sh` before `compinit`, the call that turns
completion on.

`env.sh` is new in this release too. The installer writes it, and it puts the
commands and completions of every rn-forge tool within reach of your shell. It
was merged in PR #8, after `v1.0.2`.

This is the first release planned as epics, features and stories.

|  |  |
| -- | -- |
| **Status** | in progress |
| **Start Date** | 2026-12-13 |

## Entry criteria

- `v1.0.2` is the latest GitHub release.

## Scope

<!-- BEGIN derived scope -->

| Feature | Epic | State |
| -- | -- | -- |
| [F1.1 — Install a zsh completion for rnfshk](../../../specs/epics/E1-E10/E1-rnfshk-completion/F1.1-zsh-completion.md) | E1 | Closed |

<!-- END derived scope -->

### Done before this release

| Epic | Delivered | Closed |
| -- | -- | -- |
| — | `install.sh` writes `env.sh` in the rn-forge home, the directory all rn-forge tools share; install lock and scratch dir renamed to `shkit/.lock` and `shkit/.work` | 2026-12-12 |

## Decisions

None.

## Breaking changes

None.

## Progress

F1.1 is closed and merged to `main`, and CI published `v1.1.0` on 2026-12-13.
Next: check the exit criteria below and record the release under Shipped.

## Commits

`git log --oneline -E --grep='E1|F1\.1|S1\.1\.'`

## Exit criteria

- `VERSION` reads `1.1.0`, so CI's release step publishes `v1.1.0`.
- After `rnfshk update`, `rnfshk <Tab>` completes the sub-commands in a new zsh.
- No Dependabot pull request is open against the default branch, or each open
  one is listed here under `## Deferred Dependabot pull requests`, with its
  reason.

## Shipped

| Deliverable | Version | Tag | Commit | Verification |
| -- | -- | -- | -- | -- |
