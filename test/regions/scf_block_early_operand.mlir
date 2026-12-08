// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_block_early_operand.egg %t && cp -r %S/../../src %t/src && cd %t && not %eggopt scf_block_early_operand.mlir --eq-sat --egg-file=scf_block_early_operand.egg 2>&1 | FileCheck %s

// A rule rewrites an entry that comes before the entry of a loop to a term that uses result 1 of that loop as an operand: the store between them uses a result of an operation that comes after it.
// The rule is not sound for this block (a use before its definition): the entry is rejected with an error that names the cause and the action, instead of an MLIR verifier failure.
func.func @f(%n: index, %m: memref<4xi32>, %x: i32, %y: i32) -> i32 {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %z = arith.constant 0 : i32
  %r = scf.for %i = %c0 to %n step %c1 iter_args(%s = %x) -> (i32) {
    %q = arith.addi %s, %z : i32
    memref.store %q, %m[%c0] : memref<4xi32>
    %p:2 = scf.for %j = %c0 to %n step %c1 iter_args(%a = %s, %b = %y) -> (i32, i32) {
      scf.yield %b, %a : i32, i32
    }
    scf.yield %s : i32
  }
  func.return %r : i32
}

// CHECK: which comes later in the same block. Check the egglog rewrite rules
// CHECK-NOT: does not dominate
