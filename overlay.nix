{ inputs }:

final: prev: {
  inform6 = final.callPackage ./inform6.nix { src = inputs.inform6-src; };
  cheapglk = final.callPackage ./cheapglk.nix { src = inputs.cheapglk-src; };
  git-cheapglk = final.callPackage ./git-cheapglk.nix { src = inputs.garglk-src; };
  if6-bench-rom = final.callPackage ./bench-rom.nix { };
  if6-bench-results = final.callPackage ./bench-results.nix { };
}
