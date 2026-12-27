// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_multi_nested_fewer_results.egg %t && cp -r %S/../../src %t/src && cd %t && not %eggopt scf_multi_nested_fewer_results.mlir --eq-sat --egg-file=scf_multi_nested_fewer_results.egg 2>&1 | FileCheck %s

// A rule makes the two-result scf.if nested in the loop equal to a constant, which has one result, while an unsupported operation (vector.print) uses its second result: the pass rejects the rewrite instead of asking for a result that the replacement does not have.
func.func @f(%n: index, %c: i1, %x: i32, %y: i32) -> i32 {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %r = scf.for %i = %c0 to %n step %c1 iter_args(%s = %x) -> (i32) {
    %v:2 = scf.if %c -> (i32, i32) {
      scf.yield %s, %y : i32, i32
    } else {
      scf.yield %y, %s : i32, i32
    }
    vector.print %v#1 : i32
    scf.yield %s : i32
  }
  func.return %r : i32
}

// CHECK: Cannot repoint a user of result 1 of operation 'scf.if' to '(arith_constant
// CHECK-SAME: the replacement has 1 results. Check that the egglog rewrite rules keep the number of results of multi-result operations.
// CHECK-NOT: PLEASE submit a bug report
