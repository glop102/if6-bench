{ lib, stdenv, cheapglk, src, macros ? [ "USE_INLINE" ] }:

# The git Glulx interpreter from the garglk tree, linked against CheapGlk
# for headless CLI runs. `macros` selects the build configuration under
# test, e.g. [ "USE_INLINE" "USE_DIRECT_THREADING" ].

stdenv.mkDerivation {
  pname = "git-cheapglk";
  version = src.shortRev or "unstable";
  inherit src;

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild
    $CC -O2 ${lib.concatMapStringsSep " " (m: "-D${m}") macros} \
      -I${cheapglk}/include \
      terps/git/git.c terps/git/memory.c terps/git/compiler.c \
      terps/git/opcodes.c terps/git/operands.c terps/git/peephole.c \
      terps/git/terp.c terps/git/glkop.c terps/git/search.c \
      terps/git/git_unix.c terps/git/savefile.c terps/git/saveundo.c \
      terps/git/gestalt.c terps/git/heap.c terps/git/accel.c \
      -L${cheapglk}/lib -lcheapglk -lm \
      -o git-cheapglk
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 git-cheapglk "$out/bin/git-cheapglk"
    runHook postInstall
  '';

  passthru = { inherit macros; };
}
