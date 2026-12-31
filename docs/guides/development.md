# Development

This guide takes you through one change to this repository, from a fresh clone
to a pull request, and then through what to do when a check fails.

You run everything through `task`, and never the tools behind it (`uv`, `mkdocs`
and `kiln`, which generates this repository's standard files), so that you and
CI run the same checks with the same settings. This holds for people, for agents
and for CI, and `task lint` fails when a workflow step calls one of the tools
directly.

## The everyday loop

```bash
task setup       # once, after you clone: install the docs and shell tools
task docs:serve  # see the pages as you write, on http://127.0.0.1:8080
task format      # tidy the shell, Markdown, TOML and YAML, in place
task validate    # the gate: lint, the docs build, then the tests under bash
task self:test:zsh  # the same tests under zsh
```

1. **Set up once.** `task setup` installs the docs tools inside the repository,
   and the shell tools that `.mise.toml` pins with mise. The
   [README](https://github.com/rn-forge/shkit/blob/main/README.md#development)
   lists what you install yourself. When you pull changes later, run
   `task sync` to match the lock files, or `task setup` again if `.mise.toml`
   changed.
1. **Write.** The library is in `src/lib/`, and its tests are in `tests/`. For
   the docs, leave `task docs:serve` running, and the page reloads each time
   you save. `docs/_structure.md` says where a new page belongs.
1. **Format.** `task format` rewrites files in place, so do it before you look
   at your own diff.
1. **Check.** `task validate` is the gate, the set of checks a change must pass.
   It runs the tests under bash only, so run `task self:test:zsh` too when you
   change shell code.
1. **Commit and open a pull request.** Include the lock files when they changed,
   because CI installs what they list.

## When a check fails

`task validate` stops at the first step that fails, and its last lines name it.
Fix that, then run it again: a later step may fail too. To repeat only one part,
run `task lint`, `task docs:build` or `task self:test`.

| The step that failed | What it checks | What to do |
| -- | -- | -- |
| `quality:lint:markdown`, `quality:lint:toml`, `quality:lint:yaml` | the layout of those files | `task format` |
| `kiln:doctor` | the files kiln writes, the workflows and the docs | see the next table |
| `ci:lint:workflows` | mistakes and security risks in the CI workflows | correct the workflow the message names |
| `self:lint` | shellcheck, the shell layout, and that `docs/reference/` matches the comments in `src/lib/` | correct the script shellcheck names; `task format` does the other two |
| `docs:build` | the docs site builds without a warning | correct the page or the link the message names |
| `self:test` | the ShellSpec tests, under bash | correct the code or the test |

`kiln:doctor` prints one line for each thing it found. These are the common
ones:

| The message says | What happened | What to do |
| -- | -- | -- |
| "has drifted from the committed state" | someone edited a file that kiln writes | see [Files that kiln writes](#files-that-kiln-writes) |
| "the derived … is stale" | a page was added or renamed, or a piece of work changed state | `task docs:generate` |
| "not reachable from mkdocs.yml nav" | no page links to this one | `task docs:generate`. If the message comes back, link it from its area's `index.md` |
| "step invokes … directly" | a workflow step calls a tool and not `task` | call the `task` command that does the job |

CI asks one more question: would kiln write anything different from what you
committed? To ask it here, run `task lint KILN_DOCTOR_FULL=1`.

## Every command

These seven exist in every repository of this kind. Here, all but `task sync`
also run shkit's own shell tasks:

| Command | What it does |
| -- | -- |
| `task setup` | Prepares a fresh clone |
| `task sync` | Installs exactly what the lock files list, and trims the caches in the repository |
| `task validate` | Runs the gate |
| `task lint` | Runs every check of style, safety and the repository's own rules |
| `task format` | Formats the shell sources, Markdown, TOML and YAML, in place, and regenerates `docs/reference/` |
| `task build` | Builds the docs site, then the shkit distribution in `dist/` |
| `task clean` | Removes build outputs, caches and the installed environments. It asks first, and `--yes` skips the question. Run `task setup` after it |

The commands for tests, coverage, installing a local build and the version start
with `self:`, and the
[README](https://github.com/rn-forge/shkit/blob/main/README.md#development)
lists them. These are the commands for the docs:

| Command | What it does |
| -- | -- |
| `task docs:serve` | Shows the docs on `http://127.0.0.1:8080`, and reloads them as you write |
| `task docs:build` | Builds the docs site, and fails on a broken link |
| `task docs:generate` | Rebuilds the parts of the docs that come from other pages, such as the navigation |

`task --list` prints every command you can run. A name you cannot run yourself,
such as `quality:lint:yaml`, is a step that belongs to one of the commands
above.

## Files that kiln writes

Some files, such as `Taskfile.yml` and `.github/workflows/ci.yml`, are the same
in every repository that kiln generates, apart from your settings. kiln writes
them again when it runs, so it keeps them to itself: `task lint` fails when one
has been edited, and names the file. Such a file says in its first line that it
was generated.

To change one, edit the settings in `.rn-forge/kiln/config.toml` and run
`task kiln:apply`. Then commit the settings together with the files that
changed. If you have already edited one by hand,
[Recovering from drift](../runbooks/recovering-from-drift.md) says how to keep
or undo the edit.

## After adding a docs page

Run `task docs:generate`, which adds the page to the navigation. Until you do,
`task lint` fails because the navigation is out of date. Decisions and releases
are not in the navigation one by one, so link a new one from its area's
`index.md`. `docs/_structure.md` says which folder a page belongs in, and how it
should read.
