{
  description = "Glulx interpreter benchmark ROM, built with Inform 6";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    inform6-src = {
      url = "github:DavidKinder/Inform6";
      flake = false;
    };
    cheapglk-src = {
      url = "github:erkyrath/cheapglk";
      flake = false;
    };
    # Latest garglk release tag. Override with your local tree to test
    # uncommitted changes:
    #   nix build .#git-garglk --override-input garglk-src path:$HOME/git/garglk
    garglk-src = {
      url = "github:garglk/garglk/2026.1.1";
      flake = false;
    };
  };

  outputs = inputs @ { self, nixpkgs, ... }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems f;
      pkgsFor = system: import nixpkgs {
        inherit system;
        overlays = [ self.overlays.default ];
      };
    in
    {
      overlays.default = import ./overlay.nix { inherit inputs; };

      packages = forAllSystems (system:
        let pkgs = pkgsFor system;
        in {
          inherit (pkgs) inform6 cheapglk git-cheapglk git-garglk if6-bench-rom
            if6-bench-results bench-garglk-gui bench-garglk-offscreen
            bench-garglk-variants;
          default = pkgs.if6-bench-rom;
        }
        // nixpkgs.lib.mapAttrs' (name: nixpkgs.lib.nameValuePair "git-garglk-${name}")
          pkgs.git-garglk-variants);

      apps = forAllSystems (system:
        let pkgs = pkgsFor system;
        in {
          bench-gui = {
            type = "app";
            program = nixpkgs.lib.getExe pkgs.bench-garglk-gui;
          };
          bench-offscreen = {
            type = "app";
            program = nixpkgs.lib.getExe pkgs.bench-garglk-offscreen;
          };
          bench-variants = {
            type = "app";
            program = nixpkgs.lib.getExe pkgs.bench-garglk-variants;
          };
        });

      devShells = forAllSystems (system:
        let pkgs = pkgsFor system;
        in {
          default = pkgs.mkShell {
            packages = [ pkgs.inform6 ];
          };
        });
    };
}
