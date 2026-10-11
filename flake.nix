{
  inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    qahq.url = "github:mlavrinenko/qahq";
    naersk = {
      url = "github:nix-community/naersk";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    {
      qahq,
      flake-utils,
      naersk,
      nixpkgs,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = (import nixpkgs) {
          inherit system;
        };

        naersk' = pkgs.callPackage naersk { };

      in
      {
        # For `nix build` & `nix run`:
        packages.default = naersk'.buildPackage {
          src = ./.;
        };

        # For `nix develop`:
        devShells.default = pkgs.mkShell {
          nativeBuildInputs = [
            qahq.packages.${system}.ejectest
            qahq.packages.${system}.linecop
            qahq.packages.${system}.outdatty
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
      }
    );
}
