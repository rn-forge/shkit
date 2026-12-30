# Problems found in the docs review

[Back to the ideas](index.md)

The docs were rewritten in December 2026, and each page was compared with the
code. These problems were left as they were. The faults in `script.sh` and the
order of the CI release have [ideas of their own](index.md).

- **A failed download of `source.sh` goes unnoticed.** The README tells you to
  source it directly from curl through process substitution. That hides curl's
  exit code, so when the download fails the script carries on without the
  library. The README names the weakness, but still offers this form first.
- **`examples/demo.sh` names a command that is gone.** Its comment and its error
  message say `mise run build`. The command is `task build`.
- **`rnfshk env` leaves out three variables:** `RNF_GITHUB_ORG`,
  `RNF_INSTALL_URL` and `RNF_INSTALL_LOCK_TIMEOUT`.
- **`RNF_INSTALL_LOCK_TIMEOUT` is not in the README.** It sets how many seconds
  `install.sh` waits for another install, 30 by default.
- **Two comments are out of date.** `src/lib/core.sh` calls the bundle
  `dist/rn-forge.sh`, and it is `dist/shkit.sh`. `scripts/build.sh` says that
  the caller may set `VERSION`, but the script always reads the `VERSION`
  file.
- **Release 1 is not closed.** `v1.1.0` was published on 2026-12-13, and
  [its page](../../releases/R1-R10/release-1/index.md) still has the status
  `in progress` and an empty Shipped table. On 2026-12-29 two Dependabot pull
  requests, #10 and #11, were open, which its exit criteria do not allow
  unless the page lists them.
