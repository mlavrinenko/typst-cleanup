# The dev shell's own inputs. The root flake's `dev` partition reads them
# through flake-parts, so they live in this lock and never in the root one,
# which every flake that takes this repo as an input copies. Nothing here is
# built from this flake: update an input with
# `nix flake update --flake ./nix/dev <input>`.
{
  inputs = {
    # Own nixpkgs pin (no follows) so the published cache hits.
    cargo-crap-nix.url = "github:mlavrinenko/cargo-crap-nix";
    # QA tools direct from their own flakes, never through qahq: qahq would
    # pull every tool into the lock, including a copy of this repo itself.
    # These revs are the ones qahq locked and match the repo's config schema.
    ejectest.url = "github:mlavrinenko/ejectest/76353d5aab7948aa0e6ffefba5c0032da58d0de3";
    linecop.url = "github:mlavrinenko/linecop/e16b2e2ed4b91dca2193ebb394daf1565a4e148b";
    outdatty.url = "github:mlavrinenko/outdatty/215fb58c29fec5fe1fc6319d57f2a6f299705b9a";
  };

  outputs = _: { };
}
