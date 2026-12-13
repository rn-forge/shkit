# Ideas

Ideas not yet agreed as this repository's work. An entry takes no ID and no
state, and does not authorize starting anything. An idea that needs more than
its row has a page in this folder, named after the row and linked from its
**Idea** cell. Promoting one moves its page, or its row's summary, into a new
epic or feature and deletes both; a dropped idea's row and page are deleted too.

[Back to the specs](../index.md)

| Idea | Summary | Source |
| -- | -- | -- |
| Prune merged branches | Extend `git_prune` to delete local branches already merged into a target branch (default `main`) even while their upstream exists, and optionally the matching branches on `origin`. Never deletes the current or target branch; deletion stays opt-in. `git_prune` already covers `git remote prune origin`, branches whose upstream is gone, and `--all` for never-pushed ones | GitHub issue #6 |
