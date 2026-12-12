# Plan: shkit's installer writes the rn-forge home's `env.sh`

**Status:** built (2026-12-12), revised for pykit F50.1 / ADR-0019.

**Audience:** the implementing agent. Read
[AGENTS.md](https://github.com/rn-forge/shkit/blob/main/AGENTS.md) first. Its
bash and zsh constraints override anything here that contradicts them.

## Why this exists

`$RNF_HOME` is now a written contract, owned by pykit
([ADR-0017](https://github.com/rn-forge/pykit/blob/main/docs/adr/ADR-0017.md)).
It is published as `rn-forge-tooling`'s guide
[The rn-forge home](https://github.com/rn-forge/pykit/blob/main/packages/rn-forge-tooling/docs/guides/home.md),
which ships with pykit Release 11 (`rn-forge-tooling` 0.4.0). pykit's writer is
`rn_forge.tooling.install.home.write_env`; shkit's must produce the same bytes
and the same messages.

The home owns one shell file, `$RNF_HOME/env.sh`, which puts `bin/` on `PATH`
and `completions/` on zsh's `fpath`. Every rn-forge installer writes it. pykit's
`install` writes it for Python tools. shkit's `install.sh` is the shell writer:
macsetup always runs it first, so macsetup's products get the file without
writing it themselves.

pykit's
[F50.1](https://github.com/rn-forge/pykit/blob/main/docs/specs/epics/E41-E50/E50-products-keep-to-their-directory/F50.1-product-data-under-the-product.md)
([ADR-0019](https://github.com/rn-forge/pykit/blob/main/docs/adr/ADR-0019.md))
refined the contract after this plan was written:

- The top level of the home holds only `env.sh`, `bin/`, `completions/` and one
  directory per product. `bin`, `completions` and `env.sh` cannot be product
  names.
- Inside `<product>/`, the installer owns `versions/`, `current`, `state.json`,
  `.work/` and `.lock`; the product owns everything else, and `uninstall`
  keeps it.

shkit's product name is the constant `shkit`, which is not reserved, so there is
no name to check. `install.sh` already writes only `bin/rnfshk` and `shkit/` at
the top level (plus `env.sh` from this plan). `migrate_legacy` removes the old
top-level `rn-forge.sh`, which keeps the top level clean. Inside `shkit/`, two
of the installer's own entries use names the contract does not have:
`.install.lock` and the scratch copy `.tmp-<version>-<pid>`. Step 3 renames
them. The `v<version>/` directories stay where they are (see Out of scope).

## What to do

1. **Add `write_env` to `src/install.sh`.** It writes `${RNF_HOME}/env.sh` from
   the contract's text, with `<home>` replaced by `${RNF_HOME}` as an absolute
   path. Make it absolute the way pykit does, without resolving symlinks:
   `(cd "${RNF_HOME}" && pwd)`, never `pwd -P` (on macOS `-P` turns `/tmp`
   into `/private/tmp`, and the two writers' bytes would differ). `RNF_HOME`
   defaults to `~/.rn-forge` when it is unset or empty. Apply the contract's
   rule:

    - a missing file, or one whose first line names a lower schema than `1`, is
      written;
    - a file naming schema `1` or higher is left alone;
    - a file whose first line is not a schema line is left alone, with
      `log_warning "<path> has no rn-forge schema line; left it alone"`, the
      message pykit prints.

    The schema line is
    `# rn-forge home environment, schema <n>. Written by rn-forge installers; do not edit.`.
    A first line is a schema line when it matches the extended regex
    `^# rn-forge home environment, schema [0-9]+\.` (pykit's
    `^# rn-forge home environment, schema (\d+)\.`). An empty file is not one.
    Read the number with `sed` or parameter expansion, not zsh-only syntax.
    Write to a temp file in `${RNF_HOME}`, then `mv` it into place.

1. **Call it on every install path.** Call it from `install_dist`, after the
   links are in place. Call it from `fetch_and_install` before its "already up
   to date" `return 0`, so that a machine already on the current shkit still
   gets the file the first time this version of `install.sh` runs. The bundle
   (and so `log_*`) is not sourced on that path. There, print the warning and
   the hint with `echo ... >&2`, prefixed with `install.sh:` like the path's
   other messages. Do not source the bundle from inside a function (see
   CLAUDE.md).

1. **Use the contract's installer-owned names inside `shkit/`.** The install
   lock becomes `${RNF_HOME}/shkit/.lock` (was `.install.lock`). The scratch
   copy in `install_dist` goes under `${RNF_HOME}/shkit/.work/` (was
   `${PRODUCT_HOME}/.tmp-<version>-<pid>`). Keep the scratch dir unique per
   run (`.work/<version>-$$`), keep the rm+mv swap, and remove `.work/` once
   it is empty. Update the comments that name the old paths. Nothing else in
   `shkit/` changes.

1. **Print the hint.** When no `PATH` entry equals `<home>/bin` (compare entries
   split on `:`, ignoring a trailing `/`), the install's last output is
   pykit's hint, as `log_notice` lines with `<home>` as in step 1:

    ```text
    <home>/bin is not on PATH. To use it in this shell, run:
      source "<home>/env.sh"
    and add that line to your shell's rc file, before compinit.
    ```

    Never edit an rc file.

1. **Docs.** In the README's install section, replace any advice to add
   `~/.rn-forge/bin` to `PATH` by hand with the `env.sh` line, and link the
   contract. Show `.lock` in the README's layout tree only if the tree already
   lists hidden entries; it does not today, so leave the tree alone. `docs/`
   is generated, so this page is the only hand-written one there.

## Tests (shellspec, `tests/install_spec.sh`)

- `tests/fixtures/env.sh.expected` is the contract's code block rendered for
  `/tmp/rnf-home`, copied byte for byte from the contract page. A comment at
  the top of the spec names the page as its source. `write_env` into an empty
  home produces exactly that file.
- A schema-0 file is rewritten. Schema-1 and schema-2 files are unchanged. A
  file without a schema line is unchanged, and the run warns.
- The already-up-to-date path writes `env.sh` into a home that has none.
- With `${RNF_HOME}/bin` on `PATH`, the hint does not print. Without it, the
  hint's three lines are the last output, exactly as in step 3.
- The existing lock tests use `${RNF_HOME}/shkit/.lock`: a concurrent install
  leaves no `.lock` behind, and a held `.lock` makes the install fail with
  `could not acquire install lock`. After a successful install, no `.work/`
  and no `.tmp-*` entry is left in `${RNF_HOME}/shkit/`.
- After an install, the top level of `${RNF_HOME}` holds only `bin`, `env.sh`
  and `shkit` (use `find -mindepth 1 -maxdepth 1`, not a glob).
- Under both bash and zsh (`test-all`), sourcing the written file twice leaves
  `${RNF_HOME}/bin` on `PATH` exactly once.

Run `mise run verify-local`. Do not commit or push; the reviewer does.

## Out of scope

- A `rnfshk` command for `env.sh`: `install.sh` is the only writer.
- A `doctor` check for the hookup. pykit's `doctor` reports `home.env-missing`,
  `home.env-stale` and `home.not-on-path`; a shkit equivalent is its own plan.
- Bash completion. The contract covers zsh only.
- Moving `shkit/v<version>/` under `shkit/versions/`. The contract's `versions/`
  is pykit's layout. Moving shkit's would break every vendored `source.sh`
  that pins `RNF_VERSION` (it sources `shkit/v<version>/shkit.sh`), and
  `rnfshk cleanup` from older dists. shkit has no `uninstall`, so nothing
  removes the product's data. If shkit ever adds one, move the versions in
  that plan.
- An `uninstall` command or a reserved-name check. shkit installs only itself,
  under a fixed name.
- macsetup's own changes, which are planned in macsetup's
  `docs/specs/rn-forge-home.md`.
