{ lib, stdenvNoCC, if6-bench-rom, git-cheapglk, runs ? 3 }:

# Runs the benchmark ROM against several build configurations of the git
# interpreter and writes the raw output to $out/<variant>.txt.
#
# Note: benchmark timing inside a Nix build is inherently impure — the
# result is cached, so use `nix build --rebuild` to re-run on demand.

let
  variants = {
    baseline = [ "USE_INLINE" ];
    tick     = [ "USE_INLINE" "GIT_NEED_TICK" ];
    direct   = [ "USE_INLINE" "USE_DIRECT_THREADING" ];
  };

  terps = lib.mapAttrs
    (name: macros: git-cheapglk.override { inherit macros; })
    variants;
in
stdenvNoCC.mkDerivation {
  name = "if6-bench-results";

  dontUnpack = true;

  buildCommand = ''
    mkdir -p "$out"
    ${lib.concatStringsSep "\n" (lib.mapAttrsToList (name: terp: ''
      echo "running variant: ${name} (${toString terp.macros})"
      {
        echo "# variant: ${name}"
        echo "# macros: ${toString terp.macros}"
        for i in $(seq 1 ${toString runs}); do
          echo "## run $i"
          ${terp}/bin/git-cheapglk ${if6-bench-rom}/bench.ulx
        done
      } > "$out/${name}.txt"
    '') terps)}
  '';
}
