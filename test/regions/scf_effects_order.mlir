// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_effects_order.egg %t && cp -r %S/../../src %t/src && cd %t && %eggopt scf_effects_order.mlir --eq-sat --egg-file=scf_effects_order.egg | FileCheck %s

// Operations with memory effects keep their order: loop A, the load, loop B. Their results are only used by supported operations at the end.
func.func @f(%n: index, %m: memref<4xi32>, %x: i32) -> i32 {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %two = arith.constant 2 : i32
  %a = scf.for %i = %c0 to %n step %c1 iter_args(%s = %x) -> (i32) {
    memref.store %s, %m[%c0] : memref<4xi32>
    %u = arith.muli %s, %two : i32
    scf.yield %u : i32
  }
  %v = memref.load %m[%c0] : memref<4xi32>
  %b = scf.for %i = %c0 to %n step %c1 iter_args(%s = %x) -> (i32) {
    memref.store %s, %m[%c1] : memref<4xi32>
    %u = arith.muli %s, %two : i32
    scf.yield %u : i32
  }
  %o = arith.addi %a, %b : i32
  %p = arith.addi %o, %v : i32
  func.return %p : i32
}

// CHECK-LABEL: func.func @f(
// CHECK:        %[[A:.*]] = scf.for
// CHECK-NEXT:     memref.store %{{.*}}, %arg1[%c0]
// CHECK-NEXT:     %{{.*}} = arith.addi
// CHECK-NEXT:     scf.yield
// CHECK-NEXT:   }
// CHECK-NEXT:   %[[V:.*]] = memref.load %arg1[%c0]
// CHECK-NEXT:   %[[B:.*]] = scf.for
// CHECK-NEXT:     memref.store %{{.*}}, %arg1[%c1]
// CHECK-NEXT:     %{{.*}} = arith.addi
// CHECK-NEXT:     scf.yield
// CHECK-NEXT:   }
// CHECK-NEXT:   %[[O:.*]] = arith.addi %[[A]], %[[B]] : i32
// CHECK-NEXT:   %[[P:.*]] = arith.addi %[[O]], %[[V]] : i32
// CHECK-NEXT:   return %[[P]] : i32
// CHECK-NEXT: }
