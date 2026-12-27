{ stdenv, cheapglk, src }:

# The reference Glulx interpreter linked against CheapGlk, with its profiler
# enabled and patched to report how many instructions it ran.

stdenv.mkDerivation {
  pname = "glulxe";
  version = src.shortRev or "unstable";
  inherit src;

  patches = [ ./glulxe-instruction-count.patch ];

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild
    $CC -O2 -DOS_UNIX -DVM_PROFILING=1 -I${cheapglk}/include \
      main.c files.c vm.c exec.c float.c funcs.c gestalt.c heap.c \
      operand.c osdepend.c profile.c search.c serial.c string.c \
      glkop.c accel.c unixstrt.c unixautosave.c \
      -L${cheapglk}/lib -lcheapglk -lm \
      -o glulxe
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 glulxe "$out/bin/glulxe"
    runHook postInstall
  '';
}
