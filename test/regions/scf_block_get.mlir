// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_block_get.egg %t && cp -r %S/../../src %t/src && cd %t && %eggopt scf_block_get.mlir --eq-sat --egg-file=scf_block_get.egg | FileCheck %s

// The rule `x + 0 -> result 1 of the swap loop` makes an operation listed in the block a projection `(Get <loop> 1)` of another operation.
func.func @f(%n: index, %x: i32, %y: i32) -> i32 {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %z = arith.constant 0 : i32
  %r = scf.for %i = %c0 to %n step %c1 iter_args(%s = %x) -> (i32) {
    %p:2 = scf.for %j = %c0 to %n step %c1 iter_args(%a = %s, %b = %y) -> (i32, i32) {
      scf.yield %b, %a : i32, i32
    }
    %q = arith.addi %s, %z : i32
    scf.yield %q : i32
  }
  func.return %r : i32
}

// CHECK-LABEL: func.func @f(
// CHECK:        scf.for
// CHECK:          %[[P:.*]]:2 = scf.for
// CHECK:          scf.yield %[[P]]#1
