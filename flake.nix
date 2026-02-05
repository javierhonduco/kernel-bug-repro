{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    systems.url = "github:nix-systems/default";

  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      systems,
      treefmt-nix,
    }:
    flake-utils.lib.eachSystem [ "x86_64-linux" "aarch64-linux" ] (
      system:
      let
        treefmtEval = treefmt-nix.lib.evalModule pkgs ./treefmt.nix;

        eachSystem = f: nixpkgs.lib.genAttrs (import systems) (system: f nixpkgs.legacyPackages.${system});

        pkgs = import nixpkgs { inherit system; };
      in
      {
        formatter = treefmtEval.config.build.wrapper;
        devShells.default = pkgs.mkShell {
          nativeBuildInputs = with pkgs; [
            pkg-config
          ];
          buildInputs = with pkgs; [
            llvmPackages_19.clang
            bpftools
            libbpf
            elfutils
            zlib
          ];
          hardeningDisable = [ "all" ];
        };
      }
    );
}
