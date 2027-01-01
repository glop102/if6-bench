{
  description = "Benchmark of upstream Inform 6 against inform6-llvm";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    inform6-llvm = {
      url = "git+ssh://git@github.com/glop102/inform6-llvm";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.inform6-upstream.follows = "inform6-src";
    };
    inform6-src = {
      url = "github:DavidKinder/Inform6";
      flake = false;
    };
    cheapglk-src = {
      url = "github:erkyrath/cheapglk";
      flake = false;
    };
    glulxe-src = {
      url = "github:erkyrath/glulxe";
      flake = false;
    };
    # Library for cloak.
    inform6lib = {
      url = "gitlab:DavidGriffith/inform6lib";
      flake = false;
    };
    # Source and library for advent, and the source for i7.
    inform6-testing = {
      url = "github:erkyrath/Inform6-Testing";
      flake = false;
    };
  };

  outputs = inputs:
    let
      system = "x86_64-linux";
      pkgs = inputs.nixpkgs.legacyPackages.${system};
    in {
      packages.${system}.default = pkgs.callPackage ./bench.nix {
        inherit (inputs) inform6lib inform6-testing;
        inform6 = pkgs.callPackage ./pkgs/inform6.nix { src = inputs.inform6-src; };
        inform6-llvm = inputs.inform6-llvm.packages.${system}.inform6-llvm;
        glulxe = pkgs.callPackage ./pkgs/glulxe.nix {
          src = inputs.glulxe-src;
          inherit (inputs) cheapglk-src;
        };
      };
    };
}
