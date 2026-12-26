{ lib
, stdenv
, cmake
, pkg-config
, qt6
, freetype
, fontconfig
, libpng
, libjpeg_turbo
, zlib
, libGL
, src
, macros ? [ ]
, undefMacros ? [ ]
}:

# Full Gargoyle (Qt6) built directly from the garglk-src input, with only
# the git interpreter enabled. This is the real benchmark target: the git
# terp linked against the actual garglk display library, tick and all.
# Intentionally minimal — no distro patches, sound disabled, bundled fmt —
# so the build works against any reasonably recent garglk tree.
#
# `macros` injects extra -D defines (e.g. [ "USE_DIRECT_THREADING" ])
# without patching the garglk CMakeLists. Only terps/git inspects these
# macros, so applying them globally is harmless. `undefMacros` does the
# opposite with -U, overriding anything the CMakeLists itself defines.
#
# Run the benchmark with:
#   result/bin/gargoyle bench.gblorb          (via the launcher)
#   result/libexec/gargoyle/git bench.gblorb  (terp directly)

stdenv.mkDerivation {
  pname = "git-garglk";
  version = src.shortRev or "local";
  inherit src;

  nativeBuildInputs = [ cmake pkg-config qt6.wrapQtAppsHook ];

  buildInputs = [
    qt6.qtbase
    qt6.qtwayland
    freetype
    fontconfig
    libpng
    libjpeg_turbo
    zlib
    libGL
  ];

  cmakeFlags = [
    "-DSOUND=NONE"
    "-DWITH_BUNDLED_FMT=ON"
    # Only build the interpreter under test.
    "-DWITH_ADVSYS=OFF"
    "-DWITH_AGILITY=OFF"
    "-DWITH_ALAN2=OFF"
    "-DWITH_ALAN3=OFF"
    "-DWITH_BOCFEL=OFF"
    "-DWITH_GLULXE=OFF"
    "-DWITH_HUGO=OFF"
    "-DWITH_JACL=OFF"
    "-DWITH_LEVEL9=OFF"
    "-DWITH_MAGNETIC=OFF"
    "-DWITH_PLUS=OFF"
    "-DWITH_SCARE=OFF"
    "-DWITH_SCARIER=OFF"
    "-DWITH_SCOTT=OFF"
    "-DWITH_TADS=OFF"
    "-DWITH_TAYLOR=OFF"
  ];

  env = lib.optionalAttrs (macros != [ ] || undefMacros != [ ]) {
    NIX_CFLAGS_COMPILE = toString (map (m: "-D${m}") macros ++ map (m: "-U${m}") undefMacros);
  };

  passthru = { inherit macros undefMacros; };

  meta = {
    description = "Gargoyle with only the git Glulx interpreter, for benchmarking";
    homepage = "https://github.com/garglk/garglk";
    mainProgram = "gargoyle";
  };
}
