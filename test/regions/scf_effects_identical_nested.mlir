// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_effects_identical_nested.egg %t && cp -r %S/../../src %t/src && cd %t && %eggopt scf_effects_identical_nested.mlir --eq-sat --egg-file=scf_effects_identical_nested.egg | FileCheck %s

// Like scf_effects_identical, inside a loop body: the first and the last store are the same egglog term, but both must run, around the store between them.
func.func @f(%n: index, %m: memref<4xi32>, %x: i32, %y: i32) -> i32 {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %r = scf.for %i = %c0 to %n step %c1 iter_args(%s = %x) -> (i32) {
    memref.store %x, %m[%c0] : memref<4xi32>
    memref.store %y, %m[%c0] : memref<4xi32>
    memref.store %x, %m[%c0] : memref<4xi32>
    scf.yield %s : i32
  }
  func.return %r : i32
}

// CHECK-LABEL: func.func @f(
// CHECK:        scf.for
// CHECK-NEXT:     memref.store %arg2, %arg1[%c0]
// CHECK-NEXT:     memref.store %arg3, %arg1[%c0]
// CHECK-NEXT:     memref.store %arg2, %arg1[%c0]
// CHECK-NEXT:     scf.yield
// CHECK-NEXT:   }

// The repeated store also uses an effectful operand (the load, a block entry and an operand at once): the load stays once, both stores stay.
func.func @g(%n: index, %m: memref<4xi32>, %x: i32) -> i32 {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %r = scf.for %i = %c0 to %n step %c1 iter_args(%s = %x) -> (i32) {
    %v = memref.load %m[%c0] : memref<4xi32>
    memref.store %v, %m[%c1] : memref<4xi32>
    memref.store %v, %m[%c1] : memref<4xi32>
    scf.yield %s : i32
  }
  func.return %r : i32
}

// CHECK-LABEL: func.func @g(
// CHECK:        scf.for
// CHECK-NEXT:     %[[V:.*]] = memref.load %arg1[%c0]
// CHECK-NEXT:     memref.store %[[V]], %arg1[%c1]
// CHECK-NEXT:     memref.store %[[V]], %arg1[%c1]
// CHECK-NEXT:     scf.yield
// CHECK-NEXT:   }

// Guard: identical stores in different blocks are not clones of each other, each branch keeps its own.
func.func @h(%c: i1, %m: memref<4xi32>, %x: i32) -> i32 {
  %c0 = arith.constant 0 : index
  %r = scf.if %c -> (i32) {
    memref.store %x, %m[%c0] : memref<4xi32>
    scf.yield %x : i32
  } else {
    memref.store %x, %m[%c0] : memref<4xi32>
    scf.yield %x : i32
  }
  func.return %r : i32
}

// CHECK-LABEL: func.func @h(
// CHECK:        scf.if
// CHECK-NEXT:     memref.store %arg2, %arg1[%c0{{.*}}]
// CHECK-NEXT:     scf.yield
// CHECK-NEXT:   } else {
// CHECK-NEXT:     memref.store %arg2, %arg1[%c0{{.*}}]
// CHECK-NEXT:     scf.yield
// CHECK-NEXT:   }
