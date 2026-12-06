// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_effects_dropped_user.egg %t && cp -r %S/../../src %t/src && cd %t && %eggopt scf_effects_dropped_user.mlir --eq-sat --egg-file=scf_effects_dropped_user.egg | FileCheck %s

// The rule `x * 0 -> 0` removes the loop from the term of its only user, but the loop and its store must stay, exactly once.
func.func @f(%n: index, %m: memref<4xi32>, %x: i32) -> i32 {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %zero = arith.constant 0 : i32
  %r = scf.for %i = %c0 to %n step %c1 iter_args(%s = %x) -> (i32) {
    memref.store %s, %m[%c0] : memref<4xi32>
    %u = arith.addi %s, %s : i32
    scf.yield %u : i32
  }
  %o = arith.muli %r, %zero : i32
  func.return %o : i32
}

// CHECK-LABEL: func.func @f(
// CHECK-NEXT:   %c0 = arith.constant 0 : index
// CHECK-NEXT:   %c1 = arith.constant 1 : index
// CHECK-NEXT:   %{{.*}} = scf.for
// CHECK-NEXT:     memref.store
// CHECK-NEXT:     %{{.*}} = arith.addi
// CHECK-NEXT:     scf.yield
// CHECK-NEXT:   }
// CHECK-NEXT:   %[[ZERO:.*]] = arith.constant 0 : i32
// CHECK-NEXT:   return %[[ZERO]] : i32
// CHECK-NEXT: }
