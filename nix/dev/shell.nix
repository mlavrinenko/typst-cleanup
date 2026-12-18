# The dev shell. The root flake's `dev` partition loads this module with the
# inputs of nix/dev/flake.nix beside its own, so none of those inputs reach
# the lock of a flake that takes this repo as an input.
{ inputs, ... }:
{
  perSystem =
    { lib, pkgs, system, ... }:
    {
      # For nix develop:
      devShells.default = pkgs.mkShell {
        # RUSTC_WRAPPER comes from the host session (e.g. a system-wide build
        # cache like kache); the dev shell inherits it and it never reaches the
        # nix build sandbox. No wrapper pinned here.
        nativeBuildInputs =
          # cargo-crap-nix publishes no x86_64-darwin package yet.
          lib.optionals (builtins.hasAttr system inputs.cargo-crap-nix.packages) [
            inputs.cargo-crap-nix.packages.${system}.default
          ]
          ++ [
            inputs.ejectest.packages.${system}.default
            inputs.linecop.packages.${system}.default
            inputs.outdatty.packages.${system}.default
          ]
          ++ (with pkgs; [
            rustc
            cargo
            cargo-machete
            cargo-tarpaulin
            clippy
            rustfmt
            just
            moreutils
            nixd
            rust-analyzer
          ]);
      };
    };
}
