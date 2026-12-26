{ lib, writeShellApplication, coreutils, gawk, git-garglk-variants, if6-bench-rom }:

# Runs the benchmark ROM offscreen in every git-garglk variant and prints
# the median of each workload. Rounds alternate between variants so slow
# drift (thermals, background load) affects them all alike.
#
# Usage: bench-garglk-variants [rounds]

writeShellApplication {
  name = "bench-garglk-variants";
  runtimeInputs = [ coreutils gawk ];
  text = ''
    rounds="''${1:-3}"
    if ! [[ "$rounds" =~ ^[1-9][0-9]*$ ]]; then
      echo "usage: bench-garglk-variants [rounds]" >&2
      exit 2
    fi

    declare -A terps=(
      ${lib.concatStringsSep "\n      " (lib.mapAttrsToList
        (name: terp: ''["${name}"]="${terp}/libexec/gargoyle/git"'')
        git-garglk-variants)}
    )
    names=(${lib.concatStringsSep " " (lib.attrNames git-garglk-variants)})

    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    cp ${if6-bench-rom}/bench.gblorb "$tmp/"
    printf 'wait_on_quit 0\n' > "$tmp/garglk.ini"
    export QT_QPA_PLATFORM=offscreen

    out="results/variants-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$out"

    for ((round = 1; round <= rounds; round++)); do
      for name in "''${names[@]}"; do
        echo "round $round/$rounds: $name" >&2
        rm -f "$tmp/benchresult.txt"
        if ! (cd "$tmp" && timeout 60 "''${terps[$name]}" bench.gblorb) \
            || [ ! -f "$tmp/benchresult.txt" ]; then
          echo "error: $name failed or produced no benchresult.txt" >&2
          exit 1
        fi
        cp "$tmp/benchresult.txt" "$out/$name.$round.txt"
      done
    done

    # Timed workloads read "name : N ms"; the graphics ones are rates.
    for name in "''${names[@]}"; do
      for f in "$out/$name".[0-9]*.txt; do
        awk -v v="$name" -F'[: ]+' '$3 == "ms" { print v, $1, $2 }' "$f"
      done
    done | sort -k1,1 -k2,2 -k3,3n | awk -v names="''${names[*]}" '
      { k = $1 SUBSEP $2; val[k, ++n[k]] = $3 }
      function median(k,  c) {
        c = n[k]
        return c % 2 ? val[k, (c + 1) / 2] : (val[k, c / 2] + val[k, c / 2 + 1]) / 2
      }
      END {
        nv = split(names, vs, " "); nw = split("alu call mem string total", ws, " ")
        printf "%-14s", "median ms"
        for (w = 1; w <= nw; w++) printf "%8s", ws[w]
        print ""
        for (i = 1; i <= nv; i++) {
          printf "%-14s", vs[i]
          for (w = 1; w <= nw; w++) printf "%8.0f", median(vs[i] SUBSEP ws[w])
          print ""
        }
      }' | tee "$out/summary.txt"
    echo "raw reports in $out" >&2
  '';
}
