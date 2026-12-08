// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_arg_dropped_while.egg %t && cp -r %S/../../src %t/src && cd %t && not %eggopt scf_arg_dropped_while.mlir --eq-sat --egg-file=scf_arg_dropped_while.egg 2>&1 | FileCheck %s

// Same as scf_arg_dropped, for the second region of a loop with two regions: the rule drops the argument %t of the `do` block.
func.func @f(%n: i32, %x: i32) -> i32 {
  %c0 = arith.constant 0 : i32
  %c1 = arith.constant 1 : i32
  %r:2 = scf.while (%i = %c0, %s = %x) : (i32, i32) -> (i32, i32) {
    %c = arith.cmpi slt, %i, %n : i32
    scf.condition(%c) %i, %s : i32, i32
  } do {
  ^bb0(%j: i32, %t: i32):
    %m = arith.addi %t, %t : i32
    %j1 = arith.addi %j, %c1 : i32
    scf.yield %j1, %m : i32, i32
  }
  func.return %r#1 : i32
}

// CHECK: is used by a rebuilt block, but the (Arg ...) entry that declares it is missing
