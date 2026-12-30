# Ideas

These are things this repository could do that nobody has agreed to build. They
are kept here so that they are not lost. An idea has no ID and no state, and
being on this list is not permission to start it.

Each idea is a row in the table below, which says what it is and where it came
from, with the date.

An idea that needs more than its row has a page in this folder, named after the
row and linked from its **Idea** column. A page that is not linked here fails
`task lint`.

When an idea becomes agreed work, its page or its row's summary moves into a new
epic or feature, and both the row and the page are deleted here. They are also
deleted when an idea is dropped.

[Back to the specs](../index.md)

| Idea | Summary | Source |
| -- | -- | -- |
| Prune merged branches | Extend `git_prune` to delete local branches already merged into a target branch (default `main`) even while their upstream exists, and optionally the matching branches on `origin`. Never deletes the current or target branch; deletion stays opt-in. `git_prune` already covers `git remote prune origin`, branches whose upstream is gone, and `--all` for never-pushed ones | GitHub issue #6, 2026-07-08 |
| [Revisit script.sh](revisit-script-sh.md) | Fix two faults in `script.sh`, and decide whether it should parse arguments and set exit traps, as the README used to say. Script authors would get readable help text and an example that works | Owner request, 2026-12-29 |
| [Problems found in the docs review](problems-found-in-the-docs-review.md) | Fix the mismatches between code, comments and docs that turned up while the docs were rewritten. The first can make a script run without the library | Owner request, 2026-12-29 |
| [Release after the secret scan](release-after-the-secret-scan.md) | Revisit why the CI release does not wait for `secret-scan` and `dependency-review`: make it wait, or record why it need not. Today a version can be published although the scan of the same push fails | Owner request, 2026-12-29 |
