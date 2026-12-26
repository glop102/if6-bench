{ inputs }:

final: prev: {
  inform6 = final.callPackage ./pkgs/inform6.nix { src = inputs.inform6-src; };
  cheapglk = final.callPackage ./pkgs/cheapglk.nix { src = inputs.cheapglk-src; };
  git-cheapglk = final.callPackage ./pkgs/git-cheapglk.nix { src = inputs.garglk-src; };
  git-garglk = final.callPackage ./pkgs/git-garglk.nix { src = inputs.garglk-src; };
  git-garglk-variants = import ./pkgs/git-garglk-variants.nix { inherit (final) git-garglk; };
  if6-bench-rom = final.callPackage ./pkgs/bench-rom { };
  if6-bench-results = final.callPackage ./tests/bench-results.nix { };
  bench-garglk-gui = final.callPackage ./tests/bench-garglk-run.nix { };
  bench-garglk-offscreen = final.callPackage ./tests/bench-garglk-run.nix { mode = "offscreen"; };
  bench-garglk-variants = final.callPackage ./tests/bench-garglk-variants.nix { };
}
