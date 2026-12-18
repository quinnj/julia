; This file is a part of Julia. License is MIT: https://julialang.org/license

; RUN: opt --load-pass-plugin=libjulia-codegen%{shlibext} -passes='JuliaMultiVersioning' -S %s | FileCheck %s

@jl_fvars = global [2 x ptr] [ptr @wrapper, ptr @explicit], align 8
@jl_gvar_base = hidden constant i64 zeroinitializer, align 8
@jl_gvar_offsets = hidden constant [0 x i32] zeroinitializer, align 8
@jl_fvar_idxs = hidden constant [2 x i32] [i32 0, i32 1], align 8

; Keep optnone for the primary target. Only the generated wrapper may
; lose it on the min_size target.
; CHECK: define void @wrapper() #[[GEN:[0-9]+]]
; CHECK: define void @explicit() #[[GEN]]
; CHECK-DAG: define void @wrapper.1() #[[SMALL:[0-9]+]]
; CHECK-DAG: define void @explicit.1() #[[USER_SMALL:[0-9]+]]
; CHECK-DAG: attributes #[[GEN]] = { noinline optnone {{.*}}"target-cpu"="base"
; CHECK-DAG: attributes #[[SMALL]] = { minsize noinline {{.*}}"target-cpu"="small"
; CHECK-DAG: attributes #[[USER_SMALL]] = { noinline optnone {{.*}}"target-cpu"="small"
define void @wrapper() #0 {
    ret void
}

define void @explicit() #1 {
    ret void
}

attributes #0 = {noinline optnone "julia.mv.clones"="2" "julia.mv.wrapper"}
attributes #1 = {noinline optnone "julia.mv.clones"="2"}

!llvm.module.flags = !{!0, !1, !2}
!0 = !{i32 1, !"julia.mv.enable", i32 1}
!1 = !{i32 1, !"julia.mv.annotated", i32 1}
!2 = !{i32 1, !"julia.mv.specs", !3}
!3 = !{!4, !5}
!4 = !{!"base", !"", i32 0, i32 0}
!5 = !{!"small", !"", i32 0, i32 5}
