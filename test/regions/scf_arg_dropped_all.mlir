// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_arg_dropped_all.egg %t && cp -r %S/../../src %t/src && cd %t && not %eggopt scf_arg_dropped_all.mlir --eq-sat --egg-file=scf_arg_dropped_all.egg 2>&1 | FileCheck %s

// A rule drops every `(Arg ...)` entry of the loop body block, but the body still uses the loop-carried argument %s: the pass cannot tell this from a use outside of the region, so the message names both causes.
func.func @f(%n: index, %x: i32) -> i32 {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %r = scf.for %i = %c0 to %n step %c1 iter_args(%s = %x) -> (i32) {
    %u = arith.addi %s, %s : i32
    scf.yield %u : i32
  }
  func.return %r : i32
}

// CHECK: or in a block whose (Arg ...) entries were all dropped. Check the egglog rewrite rules
// CHECK-NOT: does not dominate
