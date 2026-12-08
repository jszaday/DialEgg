// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_arg_escape_outer.egg %t && cp -r %S/../../src %t/src && cd %t && not %eggopt scf_arg_escape_outer.mlir --eq-sat --egg-file=scf_arg_escape_outer.egg 2>&1 | FileCheck %s

// An unsound rule makes the term of an operation after the loop equal to the loop's block argument. The block argument is used outside of its region (before the loop is rebuilt): the pass rejects it, naming the escape and not a missing (Arg ...) entry.
func.func @f(%n: index, %x: i32) -> (i32, i32) {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %r = scf.for %i = %c0 to %n step %c1 iter_args(%a = %x) -> (i32) {
    %t = arith.addi %a, %x : i32
    scf.yield %t : i32
  }
  %o = arith.addi %r, %x : i32
  func.return %o, %r : i32, i32
}

// The rule is unsound, so the pass must reject it with its own cause-and-action message (not the MLIR verifier, a crash, or a silently invalid result).

// CHECK: is used outside of the region that declares it, or in a block whose (Arg ...) entries were all dropped. Check the egglog rewrite rules
// CHECK-NOT: does not dominate
// CHECK-NOT: entry that declares it is missing
