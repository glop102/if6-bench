{ stdenvNoCC, inform6 }:

stdenvNoCC.mkDerivation {
  pname = "if6-bench-rom";
  version = "0.1";
  src = ./.;

  nativeBuildInputs = [ inform6 ];

  dontConfigure = true;

  # -G: compile to Glulx; -~S: strict mode off so array accesses compile
  # to raw aload/astore opcodes instead of veneer bounds-check routines.
  buildPhase = ''
    runHook preBuild
    inform6 -G '-~S' bench.inf
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 bench.ulx "$out/bench.ulx"
    runHook postInstall
  '';
}
