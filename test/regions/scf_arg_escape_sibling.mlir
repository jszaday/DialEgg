// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_arg_escape_sibling.egg %t && cp -r %S/../../src %t/src && cd %t && not %eggopt scf_arg_escape_sibling.mlir --eq-sat --egg-file=scf_arg_escape_sibling.egg 2>&1 | FileCheck %s

// An unsound rule makes the body term of the second loop equal to a term with the block argument of the first loop. The first loop is already rebuilt when the second one is: its block argument is used outside of its region, beside it, and the pass rejects it instead of leaving it to the MLIR verifier.
func.func @f(%n: index, %x: i32, %y: i32) -> (i32, i32) {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %r1 = scf.for %i = %c0 to %n step %c1 iter_args(%a = %x) -> (i32) {
    %t1 = arith.addi %a, %y : i32
    scf.yield %t1 : i32
  }
  %r2 = scf.for %j = %c0 to %n step %c1 iter_args(%b = %y) -> (i32) {
    %t2 = arith.muli %b, %y : i32
    scf.yield %t2 : i32
  }
  func.return %r1, %r2 : i32, i32
}

// CHECK: is used outside of the region that declares it, or in a block whose (Arg ...) entries were all dropped. Check the egglog rewrite rules
// CHECK-NOT: does not dominate
// CHECK-NOT: entry that declares it is missing
