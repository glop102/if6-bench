{ lib, writeShellApplication, python3, time, glulxe, inform6, inform6-llvm, inform6lib, inform6-testing }:

writeShellApplication {
  name = "if6-bench";
  runtimeInputs = [ python3 time glulxe ];
  runtimeEnv = {
    BENCHMARKS = ./benchmarks;
    INFORM6 = lib.getExe inform6;
    INFORM6_LLVM = lib.getExe inform6-llvm;
    INFORM6LIB = inform6lib;
    INFORM6_TESTING = inform6-testing;
  };
  text = ''exec python3 ${./bench.py} "$@"'';
}
