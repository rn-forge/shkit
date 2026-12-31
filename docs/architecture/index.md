# Architecture

How shkit is put together.

These pages are for someone about to change the repository, or trying to
understand what it does. They describe only what exists today. Work that is
planned goes in [the specs](../specs/index.md), and a choice between two designs
goes in [the decisions](../adr/index.md).

shkit has three parts:

- **The library** is the modules in `src/lib/`. `scripts/build.sh` joins them,
  in the order their dependencies need, into one file, the *bundle*
  `shkit.sh`. A script loads the library by sourcing the bundle, or single
  modules.
- **The installer**, `src/install.sh`, puts a built version under
  `~/.rn-forge/shkit/` and makes it the current one. It installs the files
  next to it when it is run from an unpacked release, and downloads the
  release first when it is not. `src/source.sh`, for scripts that cannot
  assume shkit is there, runs the installer when the library is missing and
  then sources the bundle.
- **`rnfshk`**, in `src/rnfshk.sh`, manages what is installed. Each sub-command
  is a script in `src/commands/`. `rnfshk update` hands over to the installed
  copy of the installer.

One page goes further:

- [How the installer sets up the rn-forge home](rn-forge-home.md): what the
  installer writes, and how it shares a directory with the other rn-forge
  tools.
