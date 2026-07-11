{ lib, stdenv, src }:

stdenv.mkDerivation {
  pname = "inform6";
  version = src.shortRev or "unstable";
  inherit src;

  dontConfigure = true;

  # Upstream ships no build system; the documented build is to
  # compile every .c file in the repository root together.
  buildPhase = ''
    runHook preBuild
    $CC -O2 -o inform *.c -lm
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 inform "$out/bin/inform6"
    runHook postInstall
  '';

  meta = {
    description = "Inform 6 compiler for the Z-machine and Glulx";
    homepage = "https://github.com/DavidKinder/Inform6";
    license = lib.licenses.artistic2;
    mainProgram = "inform6";
  };
}
