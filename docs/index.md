# shkit

shkit is a library of shell functions for bash and zsh scripts, with `rnfshk`, a
command that manages the installed library. These pages are for people who use
the library and people who work on it. To install it and try it, start with the
[README](https://github.com/rn-forge/shkit/blob/main/README.md).

## Where to look

- [Architecture](architecture/index.md): how the repository is put together, and
  how it works today.
- [Guides](guides/index.md): how to use it, and how to work on it.
- [Runbooks](runbooks/index.md): what to do, step by step, when a job needs your
  judgement or something has gone wrong.
- [Reference](reference/index.md): every function in each module, to look up.
- [Releases](releases/index.md): what shipped, and when.
- [Specs](specs/index.md): the work that is planned, under way and done.
- [Decisions](adr/index.md): why things are the way they are.

## Where these pages come from

kiln, a tool that sets up repositories to one standard, created these pages.
Most are yours to change. The page for each module under Reference is not:
`task format` generates it from the comments in `src/lib/`. A page, or part of
one, that kiln still looks after says so where it starts, and
[Development](guides/development.md#files-that-kiln-writes) says how to change
one of those. The standard itself is in `.rn-forge/kiln/standard.md`, at the
root of the repository. The reasons behind it are recorded in kiln's own
repository.
