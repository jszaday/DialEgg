// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_arg_dropped.egg %t && cp -r %S/../../src %t/src && cd %t && not %eggopt scf_arg_dropped.mlir --eq-sat --egg-file=scf_arg_dropped.egg 2>&1 | FileCheck %s

// A rule drops the `(Arg ...)` entry of the loop-carried argument %s from the body block, but the body still uses it: the rebuilt block must be rejected, not use the argument of the erased original block.
func.func @f(%n: index, %x: i32) -> i32 {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %r = scf.for %i = %c0 to %n step %c1 iter_args(%s = %x) -> (i32) {
    %u = arith.addi %s, %s : i32
    scf.yield %u : i32
  }
  func.return %r : i32
}

// CHECK: is used by a rebuilt block, but the (Arg ...) entry that declares it is missing
