# Release 1 — v1.1.0

|  |  |
| -- | -- |
| **Status** | in progress |
| **Start Date** | 2026-12-13 |

The first release cut under the kiln taxonomy, `v1.1.0`. It ships the
installer's rn-forge home `env.sh` (merged in PR #8, unreleased) and the
`rnfshk` zsh completion.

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
| — | `install.sh` writes the rn-forge home `env.sh`; install lock and scratch dir renamed to `shkit/.lock` and `shkit/.work` | 2026-12-12 |

## Decisions

None.

## Breaking changes

None.

## Progress

F1.1 is closed. Next: merge to `main`, so CI publishes `v1.1.0`.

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
