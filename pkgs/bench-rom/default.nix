{ stdenvNoCC, inform6, python3
, showProgress ? true  # redraw the window as each result comes in
, saveReport ? false   # write benchresult.txt next to the game file
}:

stdenvNoCC.mkDerivation {
  pname = "if6-bench-rom";
  version = "0.1";
  src = ./.;

  nativeBuildInputs = [ inform6 python3 ];

  dontConfigure = true;

  # -G: compile to Glulx; -~S: strict mode off so array accesses compile
  # to raw aload/astore opcodes instead of veneer bounds-check routines.
  # The .gblorb wraps the same executable with image resources for the
  # graphics workloads (which the ROM skips when run as a bare .ulx or
  # under a Glk library without graphics support).
  buildPhase = ''
    runHook preBuild
    inform6 -G '-~S' '$#SHOW_PROGRESS=${if showProgress then "1" else "0"}' \
      '$#SAVE_REPORT=${if saveReport then "1" else "0"}' bench.inf
    python3 mkblorb.py bench.ulx bench.gblorb
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 bench.ulx "$out/bench.ulx"
    install -Dm644 bench.gblorb "$out/bench.gblorb"
    runHook postInstall
  '';
}
