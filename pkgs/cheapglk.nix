{ lib, stdenv, src }:

stdenv.mkDerivation {
  pname = "cheapglk";
  version = src.shortRev or "unstable";
  inherit src;

  dontConfigure = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 libcheapglk.a "$out/lib/libcheapglk.a"
    mkdir -p "$out/include"
    cp *.h "$out/include/"
    runHook postInstall
  '';

  meta = {
    description = "Minimal stdio reference implementation of the Glk API";
    homepage = "https://github.com/erkyrath/cheapglk";
  };
}
