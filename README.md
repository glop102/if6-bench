# if6-bench

Benchmarks for the `git` Glulx interpreter that ships inside
[garglk](https://github.com/garglk/garglk) (`terps/git/`). Built to answer one
question with numbers instead of guesses: **what do interpreter build-flag and
code changes actually cost or save, in real Gargoyle?**

The benchmark is a self-timing Glulx ROM written in raw Inform 6. It needs no
player input: it opens a window, times its workloads with `glk_current_time()`
from inside the VM (so Qt startup and window teardown never pollute the
numbers), prints a report, writes the same report to `benchresult.txt` next to
the game file, and exits.

Workloads:

| name | what it stresses |
|---|---|
| `alu` | arithmetic/branch opcode dispatch density |
| `call` | function call/return stubs (recursive fib) |
| `mem` | main-memory array load/store (`aload`/`astore`) |
| `string` | compressed (Huffman) string decoding, output to the null I/O system |
| `fillrect` | garglk rasterizer: `glk_window_fill_rect` (rate, ops/sec) |
| `imagedraw` | Blorb image blitting: `glk_image_draw` (rate) |
| `imgscaled` | image scaling: `glk_image_draw_scaled` (rate) |

The graphics workloads only run where the Glk library supports them (real
garglk); under CheapGlk they are skipped gracefully. They also need the Blorb
build of the ROM (`bench.gblorb`) — the bare `bench.ulx` has no image
resources.

## Layout

```
flake.nix, overlay.nix     nixos-unstable pkgs + overlay; sources are pinned
                           non-flake inputs passed generically into the overlay
pkgs/
  inform6.nix              Inform 6 compiler, from the DavidKinder/Inform6 repo
  bench-rom/               the benchmark ROM: bench.inf, blorb packer, builds
                           bench.ulx and bench.gblorb
  cheapglk.nix             Plotkin's minimal stdio Glk (headless harness)
  git-cheapglk.nix         the git terp from garglk's tree linked against
                           CheapGlk; `macros` selects build defines
  git-garglk-variants.nix  dispatch/tick configurations of git-garglk
  git-garglk.nix           full Gargoyle (Qt6, minimal, patchless) built from
                           garglk-src with only the git terp; also takes `macros`
tests/
  bench-results.nix        CLI variant matrix, results written to $out
  bench-garglk-variants.nix compares the git-garglk variants
  bench-garglk-run.nix     runner for real-garglk runs (gui/offscreen modes)
```

## Running benchmarks

### Against real garglk (the numbers that matter)

```sh
nix run .#bench-offscreen          # headless (QT_QPA_PLATFORM=offscreen)
nix run .#bench-gui                # watch it run in a real window
```

Both copy `bench.gblorb` into a temp dir (the ROM writes its results file next
to the game file, and the Nix store is read-only), drop a `garglk.ini` with
`wait_on_quit 0` so the run never blocks on a keypress, and save the report to
`./results/bench-<label>-<timestamp>.txt`. Pass an argument to set the label:

```sh
nix run .#bench-offscreen -- my-experiment
```

Offscreen and GUI runs produce the same file format, so results are directly
comparable. CPU numbers are essentially identical between the two modes;
garglk's drawing is software rasterization into internal buffers either way.

### Testing your local garglk tree

`garglk-src` is pinned to the latest garglk release tag. Point it at a working
tree (uncommitted changes included) with:

```sh
nix run .#bench-offscreen --override-input garglk-src path:$HOME/git/garglk -- my-patch
```

This rebuilds Gargoyle from that tree and benchmarks it. Compare the new file
in `results/` against a baseline run of the unpatched tree.

### Comparing dispatch variants

```sh
nix run .#bench-variants                 # 3 rounds
nix run .#bench-variants --override-input garglk-src path:$HOME/git/garglk -- 5
```

Builds real Gargoyle in each configuration below, runs them offscreen in
alternating rounds, and prints the median of each workload. The raw reports go
in `./results/variants-<timestamp>/`.

| variant | dispatch | `glk_tick` |
|---|---|---|
| `switch` | `switch` | on |
| `direct` | `USE_DIRECT_THREADING` | on, if the source ticks in that mode |
| `direct-notick` | `USE_DIRECT_THREADING` | off |

Each variant forces its macros on or off, whatever garglk's `CMakeLists.txt`
sets. They are defined in `pkgs/git-garglk-variants.nix`, and each is also a
package (`nix build .#git-garglk-direct`).

### Testing other build flags

Both interpreter packages take a `macros` list that becomes `-D` defines, so
flag variants need no source edits:

```sh
nix build --impure --expr \
  '(builtins.getFlake (toString ./.)).packages.x86_64-linux.git-garglk.override
     { macros = [ "USE_DIRECT_THREADING" ]; }'
BENCH_TERP=./result/libexec/gargoyle/git nix run .#bench-offscreen -- direct
```

The `BENCH_TERP` environment variable makes the runner use any git terp binary
you hand it, against the same ROM and config.

### Quick CLI iteration (CheapGlk, no GUI stack)

```sh
nix build .#if6-bench-results && cat result/*.txt
```

Builds the terp against CheapGlk in three variants — `baseline`
(`USE_INLINE`), `tick` (`+GIT_NEED_TICK`), `direct`
(`+USE_DIRECT_THREADING`) — and runs the ROM three times each. Fast and
headless, but remember CheapGlk's `glk_tick` is an empty function and there is
no graphics support, so this measures dispatch changes, not garglk itself.
Timing inside a Nix build is impure and the result is cached: re-run with
`nix build --rebuild`.

## Reading the results

Sample findings from 2026-07-10 (offscreen, same machine, stock garglk
2026.1.1 vs patched local tree):

| workload | stock (switch dispatch + per-instruction `glk_tick`) | `USE_DIRECT_THREADING` + tick every 1000 instructions |
|---|---|---|
| alu | 751 ms | 337 ms |
| call | 1255 ms | 616 ms |
| mem | 1878 ms | 578 ms |
| string | 602 ms | 640 ms |
| **total** | **4486 ms** | **2171 ms** |

Notes for interpretation:

- Run-to-run noise is roughly ±5% per workload (`string` swings the most).
  Run a few times before trusting small deltas.
- The graphics rates measure garglk's rasterizer, not the interpreter —
  don't expect dispatch changes to move them.
- Gargoyle's stock build calls `glk_tick()` before **every** VM instruction
  (needed by the Qt backend to pump UI events during long computations); that
  call is most of the stock build's overhead. Enabling `USE_DIRECT_THREADING`
  on unmodified sources silently *removes* the tick (the direct-threaded
  dispatch never reaches it), so flag-only builds are fast but leave the
  window unresponsive during long turns — fine for measurement, not for
  shipping. The shippable variant batches the tick (e.g. every 1000
  instructions), which costs ~5% versus no tick at all.

## Sizing the workloads

Iteration counts live at the top of `pkgs/bench-rom/bench.inf`
(`ALU_ITER`, `CALL_OUTER`, `MEM_ITER`, `STR_ITER`), sized for ~0.5–0.7 s per
workload on a fast interpreter build. The graphics workloads are
self-sizing (they run batches until ~500 ms has elapsed and report a rate).
If hardware or interpreter speed changes a lot, retune the constants so
workloads stay long enough to measure but short enough to iterate.
