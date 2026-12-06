// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_effects_identical.egg %t && cp -r %S/../../src %t/src && cd %t && %eggopt scf_effects_identical.mlir --eq-sat --egg-file=scf_effects_identical.egg | FileCheck %s

// The first and the last store are the same egglog term, but both must run, around the store between them: the cell ends up holding %x.
func.func @f(%m: memref<4xi32>, %x: i32, %y: i32) {
  %c0 = arith.constant 0 : index
  memref.store %x, %m[%c0] : memref<4xi32>
  memref.store %y, %m[%c0] : memref<4xi32>
  memref.store %x, %m[%c0] : memref<4xi32>
  func.return
}

// CHECK-LABEL: func.func @f(
// CHECK-NEXT:   %c0 = arith.constant 0 : index
// CHECK-NEXT:   memref.store %arg1, %arg0[%c0]
// CHECK-NEXT:   memref.store %arg2, %arg0[%c0]
// CHECK-NEXT:   memref.store %arg1, %arg0[%c0]
// CHECK-NEXT:   return
// CHECK-NEXT: }
