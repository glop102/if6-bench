{ writeShellApplication, coreutils, git-garglk, if6-bench-rom, mode ? "gui" }:

# Runs the benchmark ROM in real garglk and prints the results. Two modes:
#   gui       — a normal Gargoyle window, with no settings changed
#   offscreen — headless; exits by itself instead of waiting for a key
#
# The ROM runs from a temp dir because it reports its results through a
# file next to the game file, and the Nix store is read-only. Results are
# only kept, in ./results/, if a name is given as $1.

let
  offscreen = mode == "offscreen";
  rom = if6-bench-rom.override { saveReport = true; showProgress = !offscreen; };
in
writeShellApplication {
  name = "bench-garglk-${mode}";
  runtimeInputs = [ coreutils ];
  text = ''
    name="''${1:-}"

    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    cp ${rom}/bench.gblorb "$tmp/"

    echo "gargoyle: ${git-garglk} (source: ${git-garglk.version})"
    ${if offscreen then ''
      printf 'wait_on_quit 0\n' > "$tmp/garglk.ini"
      export QT_QPA_PLATFORM=offscreen
      echo "changed settings: wait_on_quit 0, QT_QPA_PLATFORM=offscreen"
    '' else ''
      echo "changed settings: none; press a key in the window when it's done"
    ''}
    (cd "$tmp" && ${git-garglk}/libexec/gargoyle/git bench.gblorb)

    if [ ! -f "$tmp/benchresult.txt" ]; then
      echo "error: run produced no benchresult.txt" >&2
      exit 1
    fi

    cat "$tmp/benchresult.txt"

    if [ -n "$name" ]; then
      mkdir -p results
      out="results/bench-$name-$(date +%Y%m%d-%H%M%S).txt"
      cp "$tmp/benchresult.txt" "$out"
      echo "saved to $out"
    fi
  '';
}
