{ git-garglk }:

# Configurations of the git terp to compare in real Gargoyle. Every macro
# that differs is forced on or off, so a variant means the same thing no
# matter what the garglk tree's CMakeLists sets.

{
  # What garglk has traditionally shipped: a tick before every instruction.
  switch = git-garglk.override {
    macros = [ "GIT_NEED_TICK" ];
    undefMacros = [ "USE_DIRECT_THREADING" ];
  };

  # Same as direct-notick unless terp.c ticks in the direct-threaded path.
  direct = git-garglk.override {
    macros = [ "GIT_NEED_TICK" "USE_DIRECT_THREADING" ];
  };

  # Upper bound: the gap between this and `direct` is the cost of the tick.
  direct-notick = git-garglk.override {
    macros = [ "USE_DIRECT_THREADING" ];
    undefMacros = [ "GIT_NEED_TICK" ];
  };
}
