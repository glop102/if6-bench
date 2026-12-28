{ stdenv, src, cheapglk-src }:

# The reference Glulx interpreter linked against CheapGlk, with its profiler
# enabled to report how many instructions each routine ran.

let
  cheapglk = stdenv.mkDerivation {
    pname = "cheapglk";
    version = cheapglk-src.shortRev or "unstable";
    src = cheapglk-src;

    dontConfigure = true;

    installPhase = ''
      runHook preInstall
      install -Dm644 libcheapglk.a "$out/lib/libcheapglk.a"
      mkdir -p "$out/include"
      cp *.h "$out/include/"
      runHook postInstall
    '';
  };
in
stdenv.mkDerivation {
  pname = "glulxe";
  version = src.shortRev or "unstable";
  inherit src;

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
