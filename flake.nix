{
  description = "Benchmark of upstream Inform 6 against inform6-llvm";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    inform6-llvm = {
      url = "git+ssh://git@github.com/glop102/inform6-llvm";
      inputs.nixpkgs.follows = "nixpkgs";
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
    # Source and library for advent.
    inform6-testing = {
      url = "github:erkyrath/Inform6-Testing";
      flake = false;
    };
  };

  outputs = inputs: {
    packages.x86_64-linux.default =
      (inputs.nixpkgs.legacyPackages.x86_64-linux.extend (import ./overlay.nix inputs)).if6-bench;
  };
}
