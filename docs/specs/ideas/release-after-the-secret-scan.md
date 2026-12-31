# Release after the secret scan

[Back to the ideas](index.md)

A push to `main` that raises `VERSION` publishes a release when `validate`, the
shell tests and the build have passed. It does not wait for `secret-scan`, which
looks for leaked secrets in the git history, or for `dependency-review`, which
looks for added dependencies with known vulnerabilities. So a version can be
published although the scan of the same push fails.

The cause is where the release runs. It is a step of the `shell` job, and kiln,
which generates the CI workflow, starts that job after `validate` alone. The
docs site does wait: it is deployed only after `checks-ok`, the job that needs
all the checks. [ADR-0001](../../adr/ADR-0001.md) records the order as a
consequence, without a reason for accepting it.

- **The gap is `secret-scan`.** `dependency-review` runs only on pull requests,
  so on the push that releases it is skipped, and there is nothing to wait
  for.
- **The fix belongs in kiln,** decided on 2026-12-30: the `shell` job will wait
  for `secret-scan` as well as `validate`. `ci.yml` is generated, so shkit
  cannot reorder its jobs by hand. Once kiln supports this, shkit raises its
  kiln version and corrects the consequence in ADR-0001.
