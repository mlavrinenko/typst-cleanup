#import "@local/mindtape:0.2.0": *

#show: task.with(
  title: "Publish to crates.io through Trusted Publishing",
  status: proposed(2026, 10, 28),
)

== Summary

`release-lib.yml` publishes with `CARGO_REGISTRY_TOKEN: ${{ secrets.CARGO_REGISTRY_TOKEN }}`,
a repo secret that expires. On 2026-10-28 mindtape's release failed on its
expired token (set 2026-03-07): `error: failed to publish mindtape v0.3.0 to
registry at https://crates.io ... (status 403 Forbidden): authentication
failed`. This repo's secret breaks the same way when it expires. Trusted
Publishing trades the stored token for a short-lived one that GitHub's OIDC
identity mints per run.

== Scope

- Owner first, before the workflow change lands: on
  `https://crates.io/crates/typst-cleanup/settings`, open Trusted Publishing,
  choose Add, then GitHub, and enter owner `mlavrinenko`, repo
  `typst-cleanup`, workflow `release-lib.yml`, environment `crates-io`.
  `typst-cleanup` is the only crate this repo publishes.
- Give the `Publish to crates.io` job in `.github/workflows/release-lib.yml`
  `permissions: { contents: read, id-token: write }`. It already has
  `environment: crates-io`, which must match the environment registered on
  crates.io.
- After checkout and the toolchain, add a step that authenticates:
  `id: auth`, `uses: rust-lang/crates-io-auth-action@c6f97d42243bad5fab37ca0427f495c86d5b1a18 # v1.0.5`.
- Feed the publish step `CARGO_REGISTRY_TOKEN: ${{ steps.auth.outputs.token }}`
  and drop `secrets.CARGO_REGISTRY_TOKEN`.
- Follow the same change in nix-why-build (commit 9743ef71, "ci(release):
  publish to crates.io through Trusted Publishing") and mindtape (commit
  b958a586).
- After the first green publish, run
  `gh secret delete CARGO_REGISTRY_TOKEN -R mlavrinenko/typst-cleanup`, and
  optionally revoke the token on crates.io.
