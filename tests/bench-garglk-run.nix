{ lib, writeShellApplication, coreutils, git-garglk, if6-bench-rom, mode ? "gui" }:

# Runs the benchmark ROM in real garglk and collects the results file
# into ./results/ in the invoking directory. Two modes:
#   gui       — opens the normal Gargoyle window on your display
#   offscreen — QT_QPA_PLATFORM=offscreen, fully headless
#
# Both produce identical result files, named by mode (or a custom label
# passed as $1). The ROM is copied to a temp dir first because it writes
# benchresult.txt next to the game file, and the Nix store is read-only;
# the temp dir also carries a garglk.ini so the run doesn't hang on the
# "press any key to exit" prompt.
#
# Set BENCH_TERP to an alternate git interpreter binary to test variant
# builds against the same ROM.

writeShellApplication {
  name = "bench-garglk-${mode}";
  runtimeInputs = [ coreutils ];
  text = ''
    label="''${1:-${mode}}"

    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT

    cp ${if6-bench-rom}/bench.gblorb "$tmp/"
    printf 'wait_on_quit 0\n' > "$tmp/garglk.ini"

    terp="''${BENCH_TERP:-${git-garglk}/libexec/gargoyle/git}"

    ${lib.optionalString (mode == "offscreen") ''export QT_QPA_PLATFORM=offscreen''}
    (cd "$tmp" && "$terp" bench.gblorb)

    if [ ! -f "$tmp/benchresult.txt" ]; then
      echo "error: run produced no benchresult.txt" >&2
      exit 1
    fi

    mkdir -p results
    out="results/bench-$label-$(date +%Y%m%d-%H%M%S).txt"
    cp "$tmp/benchresult.txt" "$out"
    echo "results saved to $out:"
    cat "$out"
  '';
}
