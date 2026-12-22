; Testrahmen für das Rechenwerk: fmath.inc und fmt.inc allein übersetzen;
; test/emu.py springt über die Tabelle unten in die Routinen.
; Kernelaufrufe gibt es hier nicht (KCALL = int3).
[map symbols harness.map]
BITS 16
CPU 8086
ORG 0
; Sprungtabelle für den Test (je 3 Bytes jmp near)
 jmp near t_fadd
 jmp near t_fsub
 jmp near t_fmul
 jmp near t_fdiv
 jmp near t_generic
%macro KCALL 1
 int3
%endmacro
t_fadd: call fadd
 jmp done
t_fsub: call fsub
 jmp done
t_fmul: call fmul
 jmp done
t_fdiv: call fdiv
 jmp done
t_generic: call bp
done: hlt
%include "fmath.inc"
%define DEC_CH ','
%define GRP_CH '.'
%include "fmt.inc"
%include "consts.inc"
