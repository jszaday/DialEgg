// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_arg_dropped_nested.egg %t && cp -r %S/../../src %t/src && cd %t && not %eggopt scf_arg_dropped_nested.mlir --eq-sat --egg-file=scf_arg_dropped_nested.egg 2>&1 | FileCheck %s

// Same as scf_arg_dropped, for the loop nested in the body of another loop: the rule drops the argument %t of the inner body only.
func.func @f(%n: index, %x: i32) -> i32 {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %r = scf.for %i = %c0 to %n step %c1 iter_args(%s = %x) -> (i32) {
    %k = arith.addi %s, %s : i32
    %q = scf.for %j = %c0 to %n step %c1 iter_args(%t = %k) -> (i32) {
      %u = arith.addi %t, %t : i32
      scf.yield %u : i32
    }
    scf.yield %q : i32
  }
  func.return %r : i32
}

// CHECK: is used by a rebuilt block, but the (Arg ...) entry that declares it is missing
