// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_opaque_entry_dropped.egg %t && cp -r %S/../../src %t/src && cd %t && not %eggopt scf_opaque_entry_dropped.mlir --eq-sat --egg-file=scf_opaque_entry_dropped.egg 2>&1 | FileCheck %s

// A rule drops the `(Value ...)` entry of the unsupported operation %o from the loop body, but the addi that is still listed uses its result: the operation would be left in the erased original region, so the pass rejects the block.
func.func @f(%n: index, %x: i32, %y: i32) -> i32 {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %r = scf.for %i = %c0 to %n step %c1 iter_args(%a = %x) -> (i32) {
    %o = arith.subi %y, %y : i32
    %t = arith.addi %a, %o : i32
    scf.yield %t : i32
  }
  func.return %r : i32
}

// CHECK: Result '(Value 9 (I32))' of the unsupported operation 'arith.subi' is used where that operation is not placed
// CHECK-SAME: Check the egglog rewrite rules
// CHECK-NOT: PLEASE submit a bug report
