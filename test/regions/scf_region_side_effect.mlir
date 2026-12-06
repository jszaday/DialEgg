// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_region_side_effect.egg %t && cp -r %S/../../src %t/src && cd %t && %eggopt scf_region_side_effect.mlir --eq-sat --egg-file=scf_region_side_effect.egg | FileCheck %s

// The loop result is used by a supported operation, so the loop is rebuilt inside the term of that user.
// The original loop and its supported side-effecting memref.store must not stay behind: the store runs once per iteration.
func.func @f(%n: index, %m: memref<4xi32>, %x: i32) -> i32 {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %two = arith.constant 2 : i32
  %r = scf.for %i = %c0 to %n step %c1 iter_args(%s = %x) -> (i32) {
    memref.store %s, %m[%c0] : memref<4xi32>
    %u = arith.addi %s, %s : i32
    scf.yield %u : i32
  }
  %o = arith.muli %r, %two : i32
  func.return %o : i32
}

// CHECK-LABEL: func.func @f(
// CHECK-NEXT:   %c0 = arith.constant 0 : index
// CHECK-NEXT:   %c1 = arith.constant 1 : index
// CHECK-NEXT:   %0 = scf.for
// CHECK-NEXT:     memref.store
// CHECK-NEXT:     %{{.*}} = arith.addi
// CHECK-NEXT:     scf.yield
// CHECK-NEXT:   }
// CHECK-NEXT:   %{{.*}} = arith.addi %0, %0 : i32
// CHECK-NEXT:   return
// CHECK-NEXT: }
