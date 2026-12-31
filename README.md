# shkit

shkit is a library of shell functions for bash and zsh scripts: leveled logging,
input validation, prompts, styled output and git helpers. A script loads the
library instead of carrying its own copy of these functions.

You can load all of it as one file, called the bundle, or only the modules you
need. `rnfshk`, a command that comes with it, updates and cleans up the
installed copies.

## Quick start

Install the latest release:

```sh
curl -fsSL https://github.com/rn-forge/shkit/releases/latest/download/install.sh | bash
```

Then load the bundle in a script, or in your shell, and call a function:

```sh
. ~/.rn-forge/shkit/current/shkit.sh
log_info "deploying..."
log_success "done"
```

From here:

- To have `rnfshk` and the library in every new shell, see
  [Activate it in your shell](#activate-it-in-your-shell).
- To load the library on a machine where it may not be installed, see
  [Without a local installation](#without-a-local-installation).
- To see what each function does, read the
  [API reference](https://rn-forge.github.io/shkit/).
- For a runnable walkthrough, clone the repository, run `task build` and then
  [examples/demo.sh](examples/demo.sh).

## Modules

| Module | Dependencies | Description |
| -- | -- | -- |
| `console.sh` | — | Terminal detection, ANSI color configuration, and text utilities |
| `log.sh` | `console.sh` | Leveled logging (DEBUG–CRITICAL) with pretty stderr and logfmt file output |
| `core.sh` | — | Core utility functions — indirect variable lookup, dividers, timestamps |
| `validate.sh` | `log.sh`, `core.sh` | Input validation helpers — value lists, patterns, required vars |
| `proc.sh` | `log.sh` | Process and command utilities — return-code checks, waiting for background processes |
| `script.sh` | `log.sh`, `core.sh`, `console.sh` | Script helpers — help display, invalid-argument errors, variable dumps, interactive prompts |
| `print.sh` | `console.sh` | Styled stdout output for human-facing script UI |
| `git.sh` | `log.sh` | Git workflow helpers — branch management, commit, merge, squash, prune, repository summary |

## Installation

The command in [Quick start](#quick-start) downloads the release tarball and
installs it under `~/.rn-forge/`. Each version gets its own directory, and
`current` points to the active one:

```text
~/.rn-forge/
  env.sh
  bin/rnfshk -> ../shkit/current/rnfshk.sh
  completions/_rnfshk -> ../shkit/current/completions/_rnfshk
  shkit/
    current -> v<X.Y.Z>
    v<X.Y.Z>/{shkit.sh, shkit.sh.map, rnfshk.sh, install.sh, commands/, completions/, VERSION}
```

You run `install.sh` yourself only for the first install on a machine. After
that, `rnfshk update` moves you to a newer release.

### Activate it in your shell

The installer never edits your shell's rc file. It writes `~/.rn-forge/env.sh`
instead, which puts `~/.rn-forge/bin` on `PATH` and, in zsh, adds
`~/.rn-forge/completions` to `fpath`, the list of directories where zsh looks
for completions. Add these lines to your rc file:

```sh
source "$HOME/.rn-forge/env.sh"
source "$HOME/.rn-forge/shkit/current/shkit.sh"
```

In zsh, put them before `compinit`, the call that turns completion on, so that
it picks up the `rnfshk` completion.

`env.sh` is part of the
[rn-forge home contract](https://github.com/rn-forge/pykit/blob/main/packages/rn-forge-tooling/docs/guides/home.md),
which every rn-forge installer follows.

### Install from a clone

Do this when you develop shkit, or want to test the current working tree. You
need [go-task](https://taskfile.dev/), [uv](https://docs.astral.sh/uv/) and
[mise](https://mise.jdx.dev/):

```sh
task setup
task self:install
```

This builds the distribution from source and installs it into the same layout.

## Usage

Always source the library at the top level of your script, never inside a
function. Under zsh, the bundle's `readonly` constants would belong to that
function and be gone when it returns.

### From a local installation

**The installed bundle** is the common case, in your shell's rc file or in
scripts on any machine where the library is already installed, such as a laptop
or a provisioned server:

```sh
. ~/.rn-forge/shkit/current/shkit.sh
```

**The bundle in a clone** lets you try your changes to shkit without installing
them. Run `task build` first to generate it:

```sh
. /path/to/shkit/dist/shkit/shkit.sh
```

**Individual modules** suit a script that needs only a part of the library.
Source each module after the ones it depends on, which the [Modules](#modules)
table lists:

```sh
. /path/to/shkit/src/lib/console.sh
. /path/to/shkit/src/lib/log.sh
. /path/to/shkit/src/lib/print.sh
```

### Without a local installation

There are two ways to fetch the library from GitHub releases when your script
sources it:

|  | `source.sh` | Raw bundle |
| -- | -- | -- |
| **Use it for** | Scripts that run repeatedly on one machine, which may or may not have shkit yet: CI runners with a cached workspace, cron jobs, provisioning scripts | One-shot environments, such as a container that runs once and is destroyed |
| **Installs shkit** | On the first run | Never |
| **Downloads the library** | On the first run | Every time |

**`source.sh`** installs the library if it is missing, then sources the
installed bundle. You can manage that install with `rnfshk` and `RNF_VERSION`
like any other:

```sh
_rnf_tmp="$(mktemp)" &&
  curl -fsSL https://github.com/rn-forge/shkit/releases/latest/download/source.sh -o "$_rnf_tmp" &&
  . "$_rnf_tmp" || exit 1
rm -f "$_rnf_tmp"
log_info "works locally and on a fresh VM"
```

After the first run the library is not downloaded again, but these lines still
fetch the small `source.sh` script each time. To avoid that too, put a copy of
`dist/source.sh`, which `task build` generates, next to your script and source
it. Once the library is installed, no run needs the network:

```sh
. "$(dirname "$0")/source.sh"
```

**The raw bundle** is one file that you download, source and delete:

```sh
_rnf_tmp="$(mktemp)" &&
  curl -fsSL https://github.com/rn-forge/shkit/releases/latest/download/shkit.sh -o "$_rnf_tmp" &&
  . "$_rnf_tmp" || exit 1
rm -f "$_rnf_tmp"
```

Download either file first, as here, and not with `. <(curl ...)`. That form
hides curl's exit code, so after a failed download your script would source
nothing and carry on without the library. Here, `|| exit 1` stops the script.

To pin a version, replace `latest/download` in the URL with `download/v<X.Y.Z>`.
With `source.sh`, also set `RNF_VERSION`, because the URL pins only the script
and not the library it installs.

### Configuration

`install.sh`, `source.sh` and `rnfshk update` read these variables:

| Variable | Effect |
| -- | -- |
| `RNF_HOME` | Install root. Default: `~/.rn-forge` |
| `RNF_VERSION` | Pin a release (e.g. `0.2.0`) for reproducible runs. `source.sh` then sources `shkit/v<version>/` instead of `current` |
| `RNF_UPDATE_URL` | Override the tarball download URL entirely |
| `RNF_INSTALL_URL` | `source.sh` only: override the `install.sh` download URL itself |
| `RNF_GITHUB_ORG` | GitHub org/user for release downloads. Default: `rn-forge` |
| `RNF_INSTALL_LOCK_TIMEOUT` | Seconds to wait for another install to finish. Default: `30` |

## Logging

The functions below each write a timestamped line to stderr, unless their level
is below `RNF_LOG_LEVEL`. Set `RNF_LOG_FILE` to also append it to a file as
logfmt, lines of `key=value` pairs that a log aggregator can parse.

```sh
RNF_LOG_LEVEL=$RNF_LOG_LEVEL_DEBUG   # lowest level shown; default: INFO (20)
RNF_LOG_FILE=/var/log/app.log        # logfmt output; unset = disabled
RNF_LOG_CONTEXT="svc=deploy env=prod" # injected into every logfmt line

log_debug   "fine-grained detail"
log_verbose "more than info, less than debug"
log_info    "routine message"
log_notice  "noteworthy event"
log_warning "unexpected but recoverable"
log_success "operation completed"
log_error   "recoverable failure"
log_critical "unrecoverable — script should abort"
```

## Management commands

`rnfshk`, installed at `~/.rn-forge/bin/rnfshk`, manages the library itself.
Each sub-command runs the matching `commands/<cmd>.sh` of the installed version:

```sh
rnfshk version   # print the installed library version
rnfshk env       # print the current value of the RNF_* variables
rnfshk update    # update to the latest release (or RNF_VERSION pin)
rnfshk cleanup   # remove old installed versions, keeping current
rnfshk help      # list sub-commands
```

**`rnfshk update`** runs the installed `install.sh`, which installs the new
version beside the old ones and switches `current` to it. There is no
`rnfshk install`, because `install.sh` does the first install and `update` every
later one.

**`rnfshk cleanup`** deletes every version directory under `~/.rn-forge/shkit/`
except the one `current` points to. It asks for confirmation first, unless you
set `RNF_SKIP_CONFIRMATIONS=1`.

## Development

Every development command runs through `task`. You need
[go-task](https://taskfile.dev/), uv and mise, as for
[a clone install](#install-from-a-clone). `task setup` then installs the Python
tooling with uv, and with mise the shell tools that `.mise.toml` pins:
shellcheck, shfmt and shellspec. Install two more yourself:
[gawk](https://www.gnu.org/software/gawk/), which `task lint` and `task format`
use for the API docs, and, on Linux only,
[kcov](https://simonkagstrom.github.io/kcov/) for coverage.

```sh
task setup              # install the Python and shell tooling
task validate           # the gate: lint, docs build, ShellSpec under bash
task lint               # shellcheck, shfmt, stale API docs, Markdown/TOML/YAML, kiln doctor, workflows
task format             # shfmt, regenerate docs/reference/, Markdown/TOML/YAML
task build              # docs site, then dist/shkit/ tree, tarball, loose assets
task clean              # after asking, remove build outputs, coverage/, caches and installed environments
task self:test          # shellspec under bash (pass shellspec arguments after --)
task self:test:zsh      # shellspec under zsh
task self:test:coverage # shellspec under bash with kcov; reports in coverage/ (Linux only)
task self:install       # build + install to ~/.rn-forge
task self:version       # print VERSION, or bump it: -- patch|minor|major
```

A push to `main` releases `v<VERSION>`, unless that release already exists, so
bump `VERSION` in your pull request. The release waits for that push's
`validate` job, the shell tests and the build to pass.

[kiln](https://github.com/rn-forge/kiln), a tool that keeps repositories to one
standard, generates and checks this repository's layout, CI and docs. Agents
working here follow [AGENTS.md](AGENTS.md).

## Documentation

The docs are published at
**[rn-forge.github.io/shkit](https://rn-forge.github.io/shkit/)**:

- [API reference](docs/reference/): each module's functions, which `task format`
  generates from the comments in `src/lib/`.
- [Specs](docs/specs/index.md): the work planned and done, and why.
- [Decisions](docs/adr/index.md): the choices that shape the repository, with
  the alternatives rejected.
