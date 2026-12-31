# How the installer sets up the rn-forge home

rn-forge tools all install into one directory, the *rn-forge home*. It is
`$RNF_HOME`, or `~/.rn-forge` when that is unset or empty. For their commands to
work, your shell needs the home's `bin/` on `PATH`, and zsh needs its
`completions/` on `fpath`, the list of directories where it looks for
completions. One shared file, `env.sh`, does both, so one line in your shell's
rc file sets up all of them.

Every rn-forge installer can write that file, so they must agree on what it says
and on who owns what in the home. That agreement is a contract owned by pykit,
rn-forge's Python repository, and published as the guide
[The rn-forge home](https://github.com/rn-forge/pykit/blob/main/packages/rn-forge-tooling/docs/guides/home.md)
([ADR-0017](https://github.com/rn-forge/pykit/blob/main/docs/adr/ADR-0017.md)
and [ADR-0019](https://github.com/rn-forge/pykit/blob/main/docs/adr/ADR-0019.md)
record the decisions). There are two writers:

- `rn_forge.tooling.install.home.write_env` in pykit, for Python tools. It ships
  from `rn-forge-tooling` 0.4.0, in pykit Release 11.
- `write_env` in shkit's `src/install.sh`, for the shell. macsetup, another
  rn-forge repository, always runs this installer before it installs anything
  else, so it does not need a writer of its own.

Both must produce the same bytes and print the same messages. This page explains
how shkit's installer does its part.

## What the installer writes

```text
$RNF_HOME/
  env.sh                  PATH and fpath setup, shared by every tool
  bin/rnfshk              link into shkit/current
  completions/_rnfshk     link into shkit/current
  shkit/                  shkit's own directory
    v<version>/           one per installed version
    current               link to the active version
    .lock                 only while an install runs
    .work/                scratch copy, removed after a successful install
```

The contract lets the top level hold only `env.sh`, `bin/`, `completions/` and
one directory per product, the contract's word for an installed tool. So the
installer also removes `rn-forge.sh`, the single file that shkit versions before
0.2.0 left there. `bin`, `completions` and `env.sh` cannot be product names.
shkit's name is fixed, so the installer does not check for that.

Inside a product's directory, the contract gives the installer `versions/`,
`current`, `state.json`, `.work/` and `.lock`. Everything else belongs to the
product, and an uninstall keeps it. shkit keeps its versions directly in
`shkit/` instead, for the reason given under
[Differences from the contract](#differences-from-the-contract).

## When `env.sh` is written

The first line of `env.sh` names the version, or *schema*, of its format:

```text
# rn-forge home environment, schema <n>. Written by rn-forge installers; do not edit.
```

`write_env` writes schema 1. It reads that line first, so that it replaces an
outdated file but never a newer one, or one that you wrote yourself:

| `env.sh` | What `write_env` does |
| -- | -- |
| Missing | Writes it |
| Names a schema lower than 1 | Rewrites it |
| Names schema 1 or higher | Leaves it alone |
| First line is not a schema line, or the file is empty | Leaves it alone and warns `<path> has no rn-forge schema line; left it alone` |

A first line counts as a schema line when it matches the extended regex
`^# rn-forge home environment, schema [0-9]+\.`.

The file holds the home's absolute path. `write_env` gets it with `pwd` and not
`pwd -P`, which would resolve symlinks. On macOS that turns `/tmp` into
`/private/tmp`, and the file would no longer match the one pykit writes. The new
text goes to a temporary file in the home, which is then moved into place.

This happens on every install path: after an install has set its links, and also
when the installer finds that you already have the version it downloaded. If it
wrote the file only after an install, a machine that was already up to date
would not get it.

## The `PATH` hint

The installer never edits your rc file. When no `PATH` entry is the home's
`bin/`, ignoring a trailing `/`, its last output tells you what to add:

```text
<home>/bin is not on PATH. To use it in this shell, run:
  source "<home>/env.sh"
and add that line to your shell's rc file, before compinit.
```

These lines, and the warning above, normally go through shkit's own `log_*`
functions. When the installer stops because you are up to date, it has not
loaded the library, so it prints them with `echo` and an `install.sh:` prefix.

## Locking and the scratch copy

Two installs can run at once, such as parallel CI jobs that share a cached home.
The installer therefore holds a lock, the directory `shkit/.lock`, while it
works. A second install waits for it, by default for 30 seconds, and then fails
with `could not acquire install lock`. It does not delete the lock, because the
first install may only be slow.

The installer copies a new version to `shkit/.work/<version>-<pid>` first, then
removes any old copy of that version and moves the new one into place. A copy
that fails halfway leaves only the scratch directory broken. `.work/` is removed
once it is empty.

## Differences from the contract

- **Versions are in `shkit/v<version>/`, not `shkit/versions/`.** A script can
  carry its own copy of `source.sh` and pin `RNF_VERSION`, and that copy
  sources `shkit/v<version>/shkit.sh`. Moving the versions would break every
  such script, and `rnfshk cleanup` in versions already installed.
- **There is no uninstall**, so nothing in shkit removes the product's data. If
  one is ever added, the versions should move at the same time.

shkit also leaves these out:

- `rnfshk` has no command for `env.sh`. `install.sh` is shkit's only writer.
- shkit has no `doctor` command to check that your shell sources `env.sh`. The
  installer only looks for `bin/` on `PATH`, as above. pykit's `doctor`
  reports `home.env-missing`, `home.env-stale` and `home.not-on-path`.
- There is no bash completion, because the contract covers zsh only.

## Tests

`tests/install_spec.sh` tests when `env.sh` is written, the hint, the lock and
what an install leaves behind. `tests/fixtures/env.sh.expected` is the
contract's `env.sh`, copied byte for byte and rendered for the home
`/tmp/rnf-home`. The tests compare the installer's file with it.
