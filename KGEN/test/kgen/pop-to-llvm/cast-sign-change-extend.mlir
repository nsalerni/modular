// RUN: kgen-opt %s -pass-pipeline='builtin.module(canonicalize,kgen.func(legalize-pop-operations,lower-pop-to-llvm),lower-kgen-to-llvm,canonicalize)' | FileCheck %s

// Same-width sign change then widen must not fold into a single cast: the
// extension uses the intermediate dtype's signedness. After canonicalize,
// si32->ui32 is a no-op in LLVM (signless) and ui32->ui64 is zext.

module attributes {M.target_info = #M.target<triple="", arch="", features="", data_layout="", simd_bit_width=128>} {

// CHECK-LABEL: @zext_of_sint_to_uint
// CHECK-SAME: %[[ARG:[a-z0-9]+]]:
kgen.func @zext_of_sint_to_uint(%v0 : !kgen.scalar<si32>) -> !kgen.scalar<ui64> {
  // CHECK: llvm.zext %[[ARG]]
  // CHECK-NOT: llvm.sext
  %v1 = pop.cast %v0 : !kgen.scalar<si32> to !kgen.scalar<ui32>
  %v2 = pop.cast %v1 : !kgen.scalar<ui32> to !kgen.scalar<ui64>
  kgen.return %v2 : !kgen.scalar<ui64>
}

// CHECK-LABEL: @sext_of_uint_to_sint
// CHECK-SAME: %[[ARG:[a-z0-9]+]]:
kgen.func @sext_of_uint_to_sint(%v0 : !kgen.scalar<ui32>) -> !kgen.scalar<si64> {
  // CHECK: llvm.sext %[[ARG]]
  // CHECK-NOT: llvm.zext
  %v1 = pop.cast %v0 : !kgen.scalar<ui32> to !kgen.scalar<si32>
  %v2 = pop.cast %v1 : !kgen.scalar<si32> to !kgen.scalar<si64>
  kgen.return %v2 : !kgen.scalar<si64>
}

}
