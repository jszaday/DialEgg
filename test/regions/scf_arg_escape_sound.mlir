// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_arg_escape_sound.egg %t && cp -r %S/../../src %t/src && cd %t && not %eggopt scf_arg_escape_sound.mlir --eq-sat --egg-file=scf_arg_escape_sound.egg 2>&1 | FileCheck %s

// The rule is sound: the loop yields its iter_arg unchanged, so the block argument equals the init value %k on every iteration. A valid output exists (%k outside of the loop), but the equality is not scoped to the loop, so extraction may pick the block argument for the use of %k after it. Only a scope-aware extractor can find the valid output; refusing with this error is intended for now.
// This test is expected to change (pass with valid output) once extraction is region-aware: update it then.
func.func @f(%n: index, %y: i32) -> (i32, i32) {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %k = arith.constant 7 : i32
  %r = scf.for %i = %c0 to %n step %c1 iter_args(%a = %k) -> (i32) {
    scf.yield %a : i32
  }
  %o = arith.addi %k, %y : i32
  func.return %o, %r : i32, i32
}

// CHECK: is used outside of the region that declares it, or in a block whose (Arg ...) entries were all dropped. Check the egglog rewrite rules
// CHECK-NOT: does not dominate
// CHECK-NOT: entry that declares it is missing
