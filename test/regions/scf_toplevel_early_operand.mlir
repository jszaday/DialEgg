// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_toplevel_early_operand.egg %t && cp -r %S/../../src %t/src && cd %t && not %eggopt scf_toplevel_early_operand.mlir --eq-sat --egg-file=scf_toplevel_early_operand.egg 2>&1 | FileCheck %s

// The rule `x + 0 -> y - x` makes the first store (a top-level root) use the result of the unsupported `arith.subi` that comes after it. The rebuilt block is rejected with an error that names the cause and the action, instead of an MLIR verifier failure.
func.func @f(%m: memref<4xi32>, %x: i32, %y: i32) {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %z = arith.constant 0 : i32
  %q = arith.addi %x, %z : i32
  memref.store %q, %m[%c0] : memref<4xi32>
  %u = arith.subi %y, %x : i32
  memref.store %u, %m[%c1] : memref<4xi32>
  func.return
}

// CHECK: which comes later in the same block. Check the egglog rewrite rules
// CHECK-NOT: does not dominate
