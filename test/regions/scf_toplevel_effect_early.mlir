// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_toplevel_effect_early.egg %t && cp -r %S/../../src %t/src && cd %t && not %eggopt scf_toplevel_effect_early.mlir --eq-sat --egg-file=scf_toplevel_effect_early.egg 2>&1 | FileCheck %s

// The rule `x + 0 -> (the load)` makes the first store use the result of the load, which comes after the store of %w.
// The load has a side effect, so it must not move before that store: the rewrite is rejected instead of silently reordered (before the check, the load was rebuilt before the store of %w and the last store saw %y).
func.func @f(%m: memref<4xi32>, %x: i32, %y: i32, %w: i32) {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %c2 = arith.constant 2 : index
  %z = arith.constant 0 : i32
  memref.store %y, %m[%c0] : memref<4xi32>
  %q = arith.addi %x, %z : i32
  memref.store %q, %m[%c1] : memref<4xi32>
  memref.store %w, %m[%c0] : memref<4xi32>
  %l = memref.load %m[%c0] : memref<4xi32>
  memref.store %l, %m[%c2] : memref<4xi32>
  func.return
}

// CHECK: has side effects, so it cannot move before the earlier operation that uses its result: it comes later in the same block. Check the egglog rewrite rules
