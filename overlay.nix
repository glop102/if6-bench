inputs: final: prev: {
  inform6 = final.callPackage ./pkgs/inform6.nix { src = inputs.inform6-src; };
  inform6-llvm = inputs.inform6-llvm.packages.${final.stdenv.hostPlatform.system}.inform6-llvm;
  cheapglk = final.callPackage ./pkgs/cheapglk.nix { src = inputs.cheapglk-src; };
  glulxe = final.callPackage ./pkgs/glulxe.nix { src = inputs.glulxe-src; };
  if6-bench = final.callPackage ./bench.nix { inherit (inputs) inform6lib inform6-testing; };
}
