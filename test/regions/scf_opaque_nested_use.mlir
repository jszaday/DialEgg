// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_opaque_nested_use.egg %t && cp -r %S/../../src %t/src && cd %t && %eggopt scf_opaque_nested_use.mlir --eq-sat --egg-file=scf_opaque_nested_use.egg | FileCheck %s

// An unsupported operation (arith.subi has no egglog function) of the outer loop body is used by the inner loop: it is placed in an enclosing rebuilt block, so the use stays valid.
func.func @f(%n: index, %x: i32, %y: i32) -> i32 {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %r = scf.for %i = %c0 to %n step %c1 iter_args(%a = %x) -> (i32) {
    %o = arith.subi %y, %y : i32
    %q = scf.for %j = %c0 to %n step %c1 iter_args(%b = %a) -> (i32) {
      %t = arith.muli %b, %o : i32
      scf.yield %t : i32
    }
    scf.yield %q : i32
  }
  func.return %r : i32
}

// CHECK-LABEL: func.func @f(
// CHECK:         %[[O:.*]] = arith.subi
// CHECK-NEXT:    scf.for
// CHECK-NEXT:      arith.addi %{{.*}}, %[[O]] : i32
