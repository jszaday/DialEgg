// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_block_get_early.egg %t && cp -r %S/../../src %t/src && cd %t && not %eggopt scf_block_get_early.mlir --eq-sat --egg-file=scf_block_get_early.egg 2>&1 | FileCheck %s

// Like scf_block_get, but the entry rewritten to `(Get <loop> 1)` comes before the entry of the loop: the store between them uses a result of an operation that comes after it.
// The rule is not sound for this block (a use before its definition), so the rebuilt block is invalid: the MLIR verifier rejects it, as it does for any other rule that makes a value equal to a later one. Guard: this stays an error, not a crash or a silent reorder of the effect.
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

// CHECK: operand #0 does not dominate this use
