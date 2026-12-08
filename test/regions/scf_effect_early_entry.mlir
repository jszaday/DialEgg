// XFAIL: *
// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_effect_early_entry.egg %t && cp -r %S/../../src %t/src && cd %t && not %eggopt scf_effect_early_entry.mlir --eq-sat --egg-file=scf_effect_early_entry.egg 2>&1 | FileCheck %s

// TODO(block-effect-merge): like scf_toplevel_effect_early, inside a loop body, but not detected. The rule merges the e-class of `x + 0` with the load that comes after the store of %w, so the block lists the load twice (once at the entry of `x + 0`) and the load runs before the store of %w: it silently reorders the effect. Identical effectful entries are indistinguishable from this without the original position of each entry; the expected result (an error) is asserted so that this test starts passing when it is detected (XFAIL then fails: remove it).
func.func @f(%n: index, %m: memref<4xi32>, %x: i32, %y: i32, %w: i32) -> i32 {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %c2 = arith.constant 2 : index
  %z = arith.constant 0 : i32
  %r = scf.for %i = %c0 to %n step %c1 iter_args(%s = %x) -> (i32) {
    memref.store %y, %m[%c0] : memref<4xi32>
    %q = arith.addi %s, %z : i32
    memref.store %q, %m[%c1] : memref<4xi32>
    memref.store %w, %m[%c0] : memref<4xi32>
    %l = memref.load %m[%c0] : memref<4xi32>
    memref.store %l, %m[%c2] : memref<4xi32>
    scf.yield %s : i32
  }
  func.return %r : i32
}

// CHECK: which comes later in the same block. Check the egglog rewrite rules
// CHECK-NOT: does not dominate
