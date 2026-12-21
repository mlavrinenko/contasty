# The dev shell. The root flake's `dev` partition loads this module with the
# inputs of nix/dev/flake.nix beside its own, so none of those inputs reach
# the lock of a flake that takes contasty as an input.
{ inputs, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    {
      # For `nix develop`:
      devShells.default = pkgs.mkShell {
        nativeBuildInputs = [
          inputs.ejectest.packages.${system}.default
          inputs.linecop.packages.${system}.default
          inputs.mindtape.packages.${system}.default
          inputs.outdatty.packages.${system}.default
        ] ++ (with pkgs; [
          rustc
          cargo
          cargo-machete
          cargo-tarpaulin
          clippy
          rustfmt
          just
          worktrunk
          moreutils
          nixd
          pretty-php
          rust-analyzer
        ]);
        shellHook = ''
          # Wire the tracked commit-msg hook (.githooks/) on every shell
          # entry, so a fresh clone's first `nix develop` installs it.
          # Quiet: log noise would print on every shell a contributor opens.
          just install-hooks > /dev/null 2>&1
        '';
      };
    };
}
