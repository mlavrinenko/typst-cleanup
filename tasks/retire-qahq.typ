#import "@local/mindtape:0.4.0": *

#show: task.with(
  title: "Retire qahq",
  status: done(
    2026,
    12,
    18,
  )[Separated the package and QA inputs and wired shared Nix cache CI.],
)

== Summary

`flake.nix` takes `qahq` as an input, so the root lock copies the whole QA
bundle and the dev shell gets its tools only through qahq. This repo should
consume the tools directly and keep dev-only inputs out of the root lock.

== Scope

- Replace the root flake with flake-parts and a `dev` partition, leaving only
  `flake-parts`, `naersk` and `nixpkgs` in the root lock.
- Move the dev shell to `nix/dev/flake.nix` and `nix/dev/shell.nix` with its own
  lock. Use direct `github:mlavrinenko/<tool>` inputs: `cargo-crap-nix`,
  `ejectest`, `linecop` and `outdatty`.
- Keep the compatible locked tool revisions: `ejectest`
  `76353d5aab7948aa0e6ffefba5c0032da58d0de3`, `linecop`
  `e16b2e2ed4b91dca2193ebb394daf1565a4e148b` and `outdatty`
  `215fb58c29fec5fe1fc6319d57f2a6f299705b9a`. They predate the qahq input, so
  no `inputs.qahq.follows` cut is needed.
- Use `cargo-crap-nix`'s default package and guard it where the input publishes
  no package for the system (x86_64-darwin is missing).
- Update `.github/workflows/*.yml` so Nix installer steps trust
  `mlavrinenko.cachix.org`, and add `.github/workflows/nix-cache.yml` calling
  the shared workflow at `v1`.
- Add `flake.lock`, `nix/dev/flake.nix`, `nix/dev/flake.lock` and
  `nix/dev/shell.nix` to the `dev-docs` group in `outdatty.yaml` and refresh
  `outdatty.lock`.

== Done when

- The root lock no longer contains `qahq` or `flake-utils`.
- The root and `nix/dev` locks are fresh and evaluate the default package and
  dev shell.
- `mt check` and `outdatty check` pass.
