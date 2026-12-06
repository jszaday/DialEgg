// RUN: rm -rf %t && mkdir %t && cp %s %S/scf_region_cache_scope.egg %t && cp -r %S/../../src %t/src && cd %t && %eggopt scf_region_cache_scope.mlir --eq-sat --egg-file=scf_region_cache_scope.egg | FileCheck %s

// The scf.if condition and an operation in its branch are the same egglog term.
// The operation of the branch must stay in the branch: the condition must not be moved into it.
func.func @top(%p: i1, %q: i1, %x: i32, %y: i32) -> i32 {
  %c = arith.andi %p, %q : i1
  %r = scf.if %c -> (i32) {
    %d = arith.andi %p, %q : i1
    vector.print %d : i1
    scf.yield %x : i32
  } else {
    scf.yield %y : i32
  }
  func.return %r : i32
}

// The same, one block deeper: the condition belongs to the body of the loop, not to the top level.
func.func @loop(%n: index, %p: i1, %q: i1, %x: i32) -> i32 {
  %c0 = arith.constant 0 : index
  %c1 = arith.constant 1 : index
  %r = scf.for %i = %c0 to %n step %c1 iter_args(%s = %x) -> (i32) {
    %c = arith.andi %p, %q : i1
    %v = scf.if %c -> (i32) {
      %d = arith.andi %p, %q : i1
      vector.print %d : i1
      scf.yield %s : i32
    } else {
      scf.yield %s : i32
    }
    scf.yield %v : i32
  }
  func.return %r : i32
}

// CHECK-LABEL: func.func @top(
// CHECK-NEXT:   %[[C:.*]] = arith.andi %arg0, %arg1 : i1
// CHECK-NEXT:   %[[R:.*]] = scf.if %[[C]] -> (i32) {
// CHECK-NEXT:     %[[D:.*]] = arith.andi %arg0, %arg1 : i1
// CHECK-NEXT:     vector.print %[[D]] : i1
// CHECK-NEXT:     scf.yield %arg2 : i32
// CHECK-NEXT:   } else {
// CHECK-NEXT:     scf.yield %arg3 : i32
// CHECK-NEXT:   }
// CHECK-NEXT:   return %[[R]] : i32
// CHECK-NEXT: }

// CHECK-LABEL: func.func @loop(
// CHECK:        scf.for
// CHECK-NEXT:     %[[C2:.*]] = arith.andi %arg1, %arg2 : i1
// CHECK-NEXT:     %[[V:.*]] = scf.if %[[C2]] -> (i32) {
// CHECK-NEXT:       %[[D2:.*]] = arith.andi %arg1, %arg2 : i1
// CHECK-NEXT:       vector.print %[[D2]] : i1
// CHECK-NEXT:       scf.yield
