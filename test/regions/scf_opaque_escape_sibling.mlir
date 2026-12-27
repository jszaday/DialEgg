// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_opaque_escape_sibling.egg %t && cp -r %S/../../src %t/src && cd %t && not %eggopt scf_opaque_escape_sibling.mlir --eq-sat --egg-file=scf_opaque_escape_sibling.egg 2>&1 | FileCheck %s

// An unsupported operation (arith.subi has no egglog function) of the first loop body is moved into the rebuilt body of that loop. A rule makes the body term of the second loop use its result: the use is beside the region that holds the operation, and the pass rejects it instead of leaving it to the MLIR verifier.
func.func @f(%n: index, %x: i32, %y: i32) -> (i32, i32) {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %r1 = scf.for %i = %c0 to %n step %c1 iter_args(%a = %x) -> (i32) {
    %o = arith.subi %y, %y : i32
    %t1 = arith.addi %a, %o : i32
    scf.yield %t1 : i32
  }
  %r2 = scf.for %j = %c0 to %n step %c1 iter_args(%b = %y) -> (i32) {
    %t2 = arith.muli %b, %y : i32
    scf.yield %t2 : i32
  }
  func.return %r1, %r2 : i32, i32
}

// CHECK: Result '(Value 9 (I32))' of the unsupported operation 'arith.subi' is used where that operation is not placed
// CHECK-SAME: Check the egglog rewrite rules
// CHECK-NOT: does not dominate
