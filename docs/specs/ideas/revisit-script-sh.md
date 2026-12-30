# Revisit script.sh

[Back to the ideas](index.md)

`script.sh` is the module with a script's help text, error handling for invalid
arguments, and prompts. It has two faults, and one open question about its
scope.

- **`show_help` prints color codes as text.** In a terminal, the usage line
  reads `\033[1;33mUsage: …\033[0m`. The function passes the color to `printf`
  as a `%s` argument, and `printf` does not turn `\033` into an escape
  character there. `handle_invalid_args` calls `show_help`, so it does the
  same. The tests miss it because they run without a terminal, where color is
  off.
- **The documentation of `print_vars` names a function that does not exist.**
  Its example uses `log_warn`, and the function is `log_warning`. Copying the
  example fails with `log_warn: command not found`. The fix is in the comments
  in `src/lib/script.sh`, from which `docs/reference/script.md` is generated.
- **Should it parse arguments and set exit traps?** The README described the
  module that way until 2026-12-29, but it does neither. Either add them, or
  settle that they are out of scope.
