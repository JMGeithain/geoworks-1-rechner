; SPDX-License-Identifier: Apache-2.0
; Copyright 2026 Johannes Möller, Syhra
; fmath.inc - Gleitkomma-Rechenwerk für den Rechner (reiner 8086-Code, kein
; Koprozessor nötig).
;
; Zahlformat FN (12 Bytes):
;   +0..+7  Mantisse m0..m3 (m3 = höchstes Wort, normiert: Bit 15 von m3 = 1)
;   +8      Exponent (int16), Wert = Mantisse/2^64 * 2^Exponent
;   +10     Vorzeichen (Byte, 0 oder 80h), +11 frei
; Null: Mantisse 0, Exponent 0, Vorzeichen 0.
;
; Aufrufkonvention: DS = ES = Zustandsblock, Richtungsflag gelöscht.
; Zweistellig: SI = a, DI = b, BX = Ergebnis (darf a oder b sein).
; Einstellig:  SI = x, BX = Ergebnis.  Alle Register bleiben erhalten.
; Fehler (Überlauf, Definitionsbereich) setzen das Byte [S_ERR].
; Konstanten liegen im Codesegment und werden mit cload geholt.
;
; Beispiel: 1,0 hat Mantisse 8000 0000 0000 0000h und Exponent 1
; (0,5 * 2^1); 3,0 = C000...h mit Exponent 2.
;
; Zum Rechnen werden die Zahlen in "Arbeitsblöcke" (WA, WB) geladen: wie FN,
; aber mit einem zusätzlichen Schutzwort unterhalb der Mantisse (+0), das
; die Bits hält, die beim Schieben herausfallen. st_work rundet damit auf
; 64 Bit. Aufbau Arbeitsblock: +0 Schutz, +2..+9 m0..m3, +10 Exponent,
; +12 Vorzeichen.
;
; Die höheren Funktionen (exp, ln, sin ...) nutzen Zwischenspeicher T(n)
; im Zustandsblock; jede Funktion hat eigene Nummern, damit sie sich
; gegenseitig aufrufen können, ohne sich zu überschreiben.
; Reihen brechen ab, sobald das neue Glied 68 Zweierpotenzen kleiner als
; die Summe ist (mehr als die 64 Bit der Mantisse).

%define WA    0x00          ; Arbeitsblock A: Schutzwort, m0..m3, Exp, Vz
%define WB    0x10          ; Arbeitsblock B
%define WP    0x20          ; 8-Wort-Produkt / Quotient
%define DR    0x30          ; Divisionsrest (5 Wörter)
%define S_ERR 0x3E
%define S_DEG 0x3F          ; 1 = Grad, 0 = Bogenmaß
%define T(n)  (0x50+(n)*12)    ; T(0)..T(66), Ende 0x374
%define V_EXPK  0x40         ; int: k bei exp
%define V_SCN   0x42         ; int: Quadrant bei sin/cos
%define V_ATS   0x44         ; Byte: Vorzeichen atan
%define V_ATF   0x45         ; Byte: Flags atan
%define V_HYS   0x46         ; Byte: Vorzeichen Hyperbelfunktionen
%define V_POW   0x48         ; Byte: Flags pow
%define V_GAM   0x4A         ; Byte: Flags Gamma
%define V_SEED  0x4C         ; Dword: Zufallszahl

%define FN_EXP 8              ; Lage des Exponenten in einer FN-Zahl
%define FN_SGN 10             ; Lage des Vorzeichens

; Kurzschreibweisen für Aufrufe:
;  F2 f,a,b,e   e := f(a, b)      (zweistellig, z. B. F2 fmul,X,TX1,X)
;  F1 f,a,e     e := f(a)         (einstellig)
;  FC k,e       e := Konstante k aus dem Codesegment
;  FI n,e       e := ganze Zahl n
;  FCPY a,e     e := a
%macro F2 4
 mov si,%2
 mov di,%3
 mov bx,%4
 call %1
%endmacro
%macro F1 3
 mov si,%2
 mov bx,%3
 call %1
%endmacro
%macro FC 2
 mov si,%1
 mov bx,%2
 call cload
%endmacro
%macro FI 2
 mov ax,%1
 cwd
 mov bx,%2
 call fromi32
%endmacro
%macro FCPY 2
 mov si,%1
 mov bx,%2
 call fcopy
%endmacro

; alle Register sichern / wiederherstellen (die Rechenroutinen verändern
; nach außen kein Register)
%macro PUSHALL 0
 push ax
 push bx
 push cx
 push dx
 push si
 push di
 push bp
%endmacro
%macro POPALL 0
 pop bp
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 pop ax
%endmacro

; ------------------------------------------------------------------ Grundlagen
; Konstante CS:SI -> DS:BX
cload:
 push cx
 push si
 push di
 mov di,bx
 mov cx,6
.l:
 mov ax,[cs:si]
 mov [di],ax
 inc si
 inc si
 inc di
 inc di
 loop .l
 pop di
 pop si
 pop cx
 ret

; FN SI -> BX kopieren (6 Wörter)
fcopy:
 cmp si,bx
 je .same
 push cx
 push si
 push di
 mov di,bx
 mov cx,6
 rep movsw
 pop di
 pop si
 pop cx
.same:
 ret

fzero:                          ; BX := 0
 push ax
 xor ax,ax
 mov [bx],ax
 mov [bx+2],ax
 mov [bx+4],ax
 mov [bx+6],ax
 mov [bx+8],ax
 mov [bx+10],ax
 pop ax
 ret

fneg:                           ; SI -> BX = -x (0 bleibt ohne Vorzeichen)
 call fcopy
 cmp word [bx+6],0
 je .z
 xor byte [bx+10],0x80
.z:
 ret

; Betrag: SI -> BX = |x|
fabs:
 call fcopy
 mov byte [bx+10],0
 ret

; FN an SI in Arbeitsblock DI laden (Schutzwort 0)
ld_work:
 mov word [di],0
 mov ax,[si]
 mov [di+2],ax
 mov ax,[si+2]
 mov [di+4],ax
 mov ax,[si+4]
 mov [di+6],ax
 mov ax,[si+6]
 mov [di+8],ax
 mov ax,[si+8]
 mov [di+10],ax
 mov al,[si+10]
 mov [di+12],al
 ret

; Arbeitsblock SI gerundet nach FN BX speichern: ist das oberste Bit des
; Schutzworts gesetzt (Rest >= 1/2), wird aufgerundet; läuft die Mantisse
; dabei über, wird sie 8000...h und der Exponent wächst. Exponent über
; 16000 -> Überlauf (Fehler), unter -16000 -> 0 (zu klein).
st_work:
 cmp word [si+8],0
 je .zero
 test word [si],0x8000
 jz .nor
 add word [si+2],1
 adc word [si+4],0
 adc word [si+6],0
 adc word [si+8],0
 jnc .nor
 mov word [si+8],0x8000
 inc word [si+10]
.nor:
 mov ax,[si+10]
 cmp ax,16000
 jg .ovf
 cmp ax,-16000
 jl .zero
 mov ax,[si+2]
 mov [bx],ax
 mov ax,[si+4]
 mov [bx+2],ax
 mov ax,[si+6]
 mov [bx+4],ax
 mov ax,[si+8]
 mov [bx+6],ax
 mov ax,[si+10]
 mov [bx+8],ax
 mov al,[si+12]
 xor ah,ah
 mov [bx+10],ax
 ret
.ovf:
 mov byte [S_ERR],1
.zero:
 jmp fzero

; Arbeitsblock DI um CX Bits nach rechts schieben (erst ganze Wörter,
; dann einzelne Bits); ab 80 Bits bleibt nichts übrig
shr_work:
 cmp cx,80
 jb .w
 xor ax,ax
 mov [di],ax
 mov [di+2],ax
 mov [di+4],ax
 mov [di+6],ax
 mov [di+8],ax
 ret
.w:
 cmp cx,16
 jb .b
 mov ax,[di+2]
 mov [di],ax
 mov ax,[di+4]
 mov [di+2],ax
 mov ax,[di+6]
 mov [di+4],ax
 mov ax,[di+8]
 mov [di+6],ax
 mov word [di+8],0
 sub cx,16
 jmp .w
.b:
 jcxz .d
.bl:
 shr word [di+8],1
 rcr word [di+6],1
 rcr word [di+4],1
 rcr word [di+2],1
 rcr word [di],1
 loop .bl
.d:
 ret

; Arbeitsblock SI normieren: so weit nach links schieben, bis das oberste
; Bit der Mantisse gesetzt ist (Exponent entsprechend kleiner).
; Ganz 0 -> Exponent 0.
norm_work:
 mov ax,[si]
 or ax,[si+2]
 or ax,[si+4]
 or ax,[si+6]
 or ax,[si+8]
 jnz .w
 mov word [si+10],0
 ret
.w:
 cmp word [si+8],0
 jne .b
 mov ax,[si+6]
 mov [si+8],ax
 mov ax,[si+4]
 mov [si+6],ax
 mov ax,[si+2]
 mov [si+4],ax
 mov ax,[si]
 mov [si+2],ax
 mov word [si],0
 sub word [si+10],16
 jmp .w
.b:
 test word [si+8],0x8000
 jnz .d
 shl word [si],1
 rcl word [si+2],1
 rcl word [si+4],1
 rcl word [si+6],1
 rcl word [si+8],1
 dec word [si+10]
 jmp .b
.d:
 ret

; ------------------------------------------------------------- Addition
; a + b: beide in WA/WB laden, die Zahl mit dem kleineren Exponenten so
; weit nach rechts schieben, bis die Exponenten gleich sind. Gleiche
; Vorzeichen: Mantissen addieren (Übertrag -> 1 Bit nach rechts,
; Exponent +1). Ungleiche: abziehen; wird es negativ, Zweierkomplement
; bilden und das Vorzeichen des anderen Werts nehmen; dann normieren.
; fsub ist fadd mit umgedrehtem Vorzeichen von b.
fsub:
 PUSHALL
 push di
 mov di,WA
 call ld_work
 pop si
 mov di,WB
 call ld_work
 xor byte [WB+12],0x80
 jmp fadd_core
fadd:
 PUSHALL
 push di
 mov di,WA
 call ld_work
 pop si
 mov di,WB
 call ld_work
fadd_core:
 cmp word [WA+8],0               ; a = 0? Ergebnis b
 jne .anz
 mov si,WB
 jmp .store
.anz:
 cmp word [WB+8],0               ; b = 0? Ergebnis a
 jne .both
 mov si,WA
 jmp .store
.both:
 mov si,WA
 mov di,WB
 mov ax,[WA+10]
 cmp ax,[WB+10]
 jge .ord
 xchg si,di                      ; SI = größerer Exponent
.ord:
 mov cx,[si+10]
 sub cx,[di+10]                  ; CX = Exponentenunterschied
 push si
 call shr_work                   ; kleinere Zahl angleichen
 pop si
 mov al,[si+12]
 cmp al,[di+12]                  ; gleiches Vorzeichen?
 jne .sub
 mov ax,[di]
 add [si],ax
 mov ax,[di+2]
 adc [si+2],ax
 mov ax,[di+4]
 adc [si+4],ax
 mov ax,[di+6]
 adc [si+6],ax
 mov ax,[di+8]
 adc [si+8],ax
 jnc .store
 rcr word [si+8],1               ; Übertrag oben wieder einschieben
 rcr word [si+6],1
 rcr word [si+4],1
 rcr word [si+2],1
 rcr word [si],1
 inc word [si+10]
 jmp .store
.sub:
 mov ax,[di]
 sub [si],ax
 mov ax,[di+2]
 sbb [si+2],ax
 mov ax,[di+4]
 sbb [si+4],ax
 mov ax,[di+6]
 sbb [si+6],ax
 mov ax,[di+8]
 sbb [si+8],ax
 jnc .subok                      ; kein Unterlauf: fertig
 not word [si]
 not word [si+2]
 not word [si+4]
 not word [si+6]
 not word [si+8]
 add word [si],1
 adc word [si+2],0
 adc word [si+4],0
 adc word [si+6],0
 adc word [si+8],0
 mov al,[di+12]
 mov [si+12],al
.subok:
 call norm_work
.store:
 call st_work
 POPALL
 ret

; ------------------------------------------------------------ Multiplikation
; a * b: die beiden 64-Bit-Mantissen (je 4 Wörter) Wort für Wort
; miteinander multiplizieren ("Schulmethode", 16 Teilprodukte mit MUL) und
; in das 128-Bit-Produkt WP (8 Wörter) addieren. Die oberen 4 Wörter sind
; die neue Mantisse, das Wort darunter das Schutzwort. Exponenten werden
; addiert, Vorzeichen XOR. Ist das oberste Bit nicht gesetzt (Produkt
; < 1/2), wird um ein Bit nachgeschoben.
fmul:
 PUSHALL
 push di
 mov di,WA
 call ld_work
 pop si
 mov di,WB
 call ld_work
 cmp word [WA+8],0
 je .zero
 cmp word [WB+8],0
 jne .go
.zero:
 call fzero
 POPALL
 ret
.go:
 push bx
 xor ax,ax
 mov di,WP
 mov cx,8
 rep stosw                       ; WP (Produkt) auf 0
 xor si,si                      ; i*2
.li:
 xor di,di                      ; j*2
.lj:
 mov ax,[WA+2+si]
 mul word [WB+2+di]              ; DX:AX = a[i] * b[j]
 mov bx,si
 add bx,di
 add [WP+bx],ax                  ; an Stelle i+j addieren
 adc [WP+2+bx],dx
 jnc .nc
.pr:
 inc bx
 inc bx
 add word [WP+2+bx],1            ; Übertrag weiterreichen
 jc .pr
.nc:
 add di,2
 cmp di,8
 jb .lj
 add si,2
 cmp si,8
 jb .li
 pop bx
 ; Ergebnis: Schutz = p3, Mantisse = p4..p7
 mov ax,[WP+6]
 mov [WA],ax
 mov ax,[WP+8]
 mov [WA+2],ax
 mov ax,[WP+10]
 mov [WA+4],ax
 mov ax,[WP+12]
 mov [WA+6],ax
 mov ax,[WP+14]
 mov [WA+8],ax
 mov ax,[WB+10]
 add [WA+10],ax
 mov al,[WB+12]
 xor [WA+12],al
 test word [WA+8],0x8000
 jnz .st
 shl word [WP+4],1               ; ein Bit aus p2 nachziehen
 rcl word [WA],1
 rcl word [WA+2],1
 rcl word [WA+4],1
 rcl word [WA+6],1
 rcl word [WA+8],1
 dec word [WA+10]
.st:
 mov si,WA
 call st_work
 POPALL
 ret

; ------------------------------------------------------------------ Division
; a / b: schriftliche Division im Zweiersystem ("Schieben und
; Abziehen"), 80 Schritte: der Rest DR startet mit der Mantisse von a; in
; jedem Schritt wird der Quotient WP um ein Bit nach links geschoben;
; passt b in den Rest, wird b abgezogen und das neue Quotientenbit 1.
; Dann der Rest nach links. Exponent = Exp(a) - Exp(b) + 1, danach ggf.
; um ein Bit normieren. b = 0 -> Fehler.
fdiv:
 PUSHALL
 push di
 mov di,WA
 call ld_work
 pop si
 mov di,WB
 call ld_work
 cmp word [WB+8],0
 jne .bnz
 mov byte [S_ERR],1
 call fzero
 POPALL
 ret
.bnz:
 cmp word [WA+8],0
 jne .go
 call fzero
 POPALL
 ret
.go:
 mov ax,[WA+2]
 mov [DR],ax
 mov ax,[WA+4]
 mov [DR+2],ax
 mov ax,[WA+6]
 mov [DR+4],ax
 mov ax,[WA+8]
 mov [DR+6],ax
 xor ax,ax
 mov [DR+8],ax
 mov [WP],ax
 mov [WP+2],ax
 mov [WP+4],ax
 mov [WP+6],ax
 mov [WP+8],ax
 mov cx,80                       ; 64 Bit Mantisse + 16 Schutzbits
.loop:
 shl word [WP],1
 rcl word [WP+2],1
 rcl word [WP+4],1
 rcl word [WP+6],1
 rcl word [WP+8],1
 cmp word [DR+8],0
 jne .ge
 mov ax,[DR+6]
 cmp ax,[WB+8]
 ja .ge
 jb .lt
 mov ax,[DR+4]
 cmp ax,[WB+6]
 ja .ge
 jb .lt
 mov ax,[DR+2]
 cmp ax,[WB+4]
 ja .ge
 jb .lt
 mov ax,[DR]
 cmp ax,[WB+2]
 jb .lt
.ge:
 mov ax,[WB+2]
 sub [DR],ax
 mov ax,[WB+4]
 sbb [DR+2],ax
 mov ax,[WB+6]
 sbb [DR+4],ax
 mov ax,[WB+8]
 sbb [DR+6],ax
 sbb word [DR+8],0
 or word [WP],1                  ; Quotientenbit = 1
.lt:
 shl word [DR],1
 rcl word [DR+2],1
 rcl word [DR+4],1
 rcl word [DR+6],1
 rcl word [DR+8],1
 dec cx
 jz .ldone
 jmp .loop
.ldone:
 mov ax,[WP]
 mov [WA],ax
 mov ax,[WP+2]
 mov [WA+2],ax
 mov ax,[WP+4]
 mov [WA+4],ax
 mov ax,[WP+6]
 mov [WA+6],ax
 mov ax,[WP+8]
 mov [WA+8],ax
 mov ax,[WB+10]
 sub [WA+10],ax
 inc word [WA+10]
 mov al,[WB+12]
 xor [WA+12],al
 test word [WA+8],0x8000
 jnz .st
 shl word [WA],1
 rcl word [WA+2],1
 rcl word [WA+4],1
 rcl word [WA+6],1
 rcl word [WA+8],1
 dec word [WA+10]
.st:
 mov si,WA
 call st_work
 POPALL
 ret

; ----------------------------------------------------------------- Vergleich
; SI = a, DI = b -> AX = -1 / 0 / 1 (a<b, a=b, a>b)
fcmp:
 push bx
 push cx
 push si
 push di
 cmp word [si+6],0
 jne .anz
 cmp word [di+6],0
 je .eq
 test byte [di+10],0x80
 jnz .gt
 jmp .lt
.anz:
 cmp word [di+6],0
 jne .both
 test byte [si+10],0x80
 jnz .lt
 jmp .gt
.both:
 mov al,[si+10]
 cmp al,[di+10]
 je .same
 test al,0x80
 jnz .lt
 jmp .gt
.same:
 mov cl,al                       ; Vorzeichen merken
 mov ax,[si+8]
 cmp ax,[di+8]
 jg .mgt
 jl .mlt
 mov bx,6
.m:
 mov ax,[si+bx]
 cmp ax,[di+bx]
 ja .mgt
 jb .mlt
 sub bx,2
 jnc .m
.eq:
 xor ax,ax
 jmp .out
.mgt:
 test cl,0x80
 jnz .lt
.gt:
 mov ax,1
 jmp .out
.mlt:
 test cl,0x80
 jnz .gt
.lt:
 mov ax,-1
.out:
 pop di
 pop si
 pop cx
 pop bx
 ret

; |a| mit |b| vergleichen -> AX
fcmpabs:
 push bx
 push si
 push di
 mov bx,T(49)
 call fabs
 mov si,di
 mov bx,T(48)
 call fabs
 mov si,T(49)
 mov di,T(48)
 call fcmp
 pop di
 pop si
 pop bx
 ret

; ------------------------------------------------------------- Ganzzahlen
; DX:AX (vorzeichenbehaftet) -> FN BX
fromi32:
 PUSHALL
 mov byte [WA+12],0
 test dx,0x8000
 jz .pos
 mov byte [WA+12],0x80
 neg ax
 adc dx,0
 neg dx
.pos:
 mov [WA+8],dx
 mov [WA+6],ax
 xor ax,ax
 mov [WA],ax
 mov [WA+2],ax
 mov [WA+4],ax
 mov word [WA+10],32
 mov si,WA
 call norm_work
 call st_work
 POPALL
 ret

; DX:AX (vorzeichenlos) -> FN BX
fromu32:
 PUSHALL
 mov byte [WA+12],0
 jmp fromi32.pos

; FN SI -> DX:AX abgeschnitten, CF = Überlauf (|x| >= 2^31)
ftoi32:
 push bx
 push cx
 xor ax,ax
 xor dx,dx
 cmp word [si+6],0
 je .ok
 mov cx,[si+8]
 cmp cx,0
 jle .ok
 cmp cx,31
 jg .ovf
 mov dx,[si+6]
 mov ax,[si+4]
 neg cx
 add cx,32
 jcxz .sg
.sh:
 shr dx,1
 rcr ax,1
 loop .sh
.sg:
 test byte [si+10],0x80
 jz .ok
 neg ax
 adc dx,0
 neg dx
.ok:
 clc
 pop cx
 pop bx
 ret
.ovf:
 stc
 pop cx
 pop bx
 ret

; Nachkommastellen abschneiden (Richtung 0): SI -> BX
ftrunc:
 call fcopy
 push ax
 push cx
 push di
 cmp word [bx+6],0
 je .d
 mov cx,[bx+8]
 cmp cx,0
 jg .p
 call fzero
 jmp .d
.p:
 cmp cx,64
 jge .d
 neg cx
 add cx,64                      ; zu löschende Bits
 mov di,bx
.w:
 cmp cx,16
 jb .b
 mov word [di],0
 inc di
 inc di
 sub cx,16
 jmp .w
.b:
 mov ax,0xffff
 shl ax,cl
 and [di],ax
.d:
 pop di
 pop cx
 pop ax
 ret

; auf ganze Zahl runden (halbe weg von 0): SI -> BX
fround:
 push ax
 push si
 push di
 push bx
 push si
 FC c_half,T(47)
 pop si
 mov al,[si+10]
 mov [T(47)+10],al
 mov di,T(47)
 pop bx
 call fadd
 mov si,bx
 call ftrunc
 pop di
 pop si
 pop ax
 ret

; ZF=1, wenn SI ganzzahlig ist
fisint:
 push ax
 push bx
 push di
 mov bx,T(46)
 call ftrunc
 mov di,bx
 call fcmp
 or ax,ax
 pop di
 pop bx
 pop ax
 ret

; ZF=1, wenn x = 0
fiszero:
 cmp word [si+6],0
 ret

; Exponent von BX um AX erhöhen (Multiplikation mit 2^AX)
fldexp:
 cmp word [bx+6],0
 je .d
 add [bx+8],ax
 cmp word [bx+8],16000
 jle .lo
 mov byte [S_ERR],1
 ret
.lo:
 cmp word [bx+8],-16000
 jge .d
 call fzero
.d:
 ret

; BX = BX * 10^CX  (CX vorzeichenbehaftet). Wie Potenzieren durch
; Quadrieren: c_p10 enthält 10^1, 10^2, 10^4, 10^8 ...; für jedes gesetzte
; Bit von |CX| wird mit dem passenden Eintrag multipliziert (bzw. bei
; negativem CX geteilt).
fscale10:
 PUSHALL
 or cx,cx
 jz .d
 mov bp,fmul
 jns .p
 neg cx
 mov bp,fdiv
.p:
 cmp cx,8192
 jb .ok
 cmp bp,fmul
 je .ov
 call fzero
 jmp .d
.ov:
 mov byte [S_ERR],1
 jmp .d
.ok:
 mov si,c_p10
.l:
 shr cx,1
 jnc .n
 push bx
 push si
 mov bx,T(45)
 call cload
 pop si
 pop bx
 push si
 mov si,bx
 mov di,T(45)
 call bp
 pop si
.n:
 add si,12
 or cx,cx
 jnz .l
.d:
 POPALL
 ret

; Ende einer höheren Funktion: Register zurück, Ergebnis aus dem
; Zwischenspeicher nach BX kopieren
%macro FRET 1
 POPALL
 push si
 mov si,%1
 call fcopy
 pop si
 ret
%endmacro
; Fehler melden und 0 liefern
%macro FERR 0
 mov byte [S_ERR],1
 mov bx,T(63)
 call fzero
 FRET T(63)
%endmacro
; ------------------------------------------------------------- Wurzel
; Quadratwurzel nach Heron/Newton: Startwert = x mit halbiertem Exponent,
; dann 7-mal  w := (x/w + w) / 2. Jeder Schritt verdoppelt die richtigen
; Stellen; 7 Schritte reichen für 64 Bit. x < 0 -> Fehler.
fsqrt:
 PUSHALL
 mov bx,T(0)
 call fcopy
 cmp word [T(0)+6],0
 jne .nz
 FRET T(0)
.nz:
 test byte [T(0)+10],0x80
 jz .pos
 FERR
.pos:
 FCPY T(0),T(1)
 mov ax,[T(1)+8]
 inc ax
 sar ax,1
 mov [T(1)+8],ax
 mov cx,7
.l:
 F2 fdiv,T(0),T(1),T(2)
 F2 fadd,T(2),T(1),T(2)
 dec word [T(2)+8]               ; /2 = Exponent - 1
 FCPY T(2),T(1)
 loop .l
 FRET T(1)

; ------------------------------------------------------------- e^x
; e^x = 2^k * e^r: k = round(x / ln 2), r = x - k*ln 2 (ln 2 in zwei
; Teilen hi+lo, damit nichts verloren geht), |r| <= 0,35. e^r über die
; Reihe 1 + r + r²/2! + r³/3! + ..., dann Exponent + k (fldexp).
; |x| zu groß: Überlauf (Fehler) bzw. 0 bei großem negativem x.
fexp:
 PUSHALL
 mov bx,T(3)
 call fcopy
 cmp word [T(3)+6],0
 jne .nz
 FC c_one,T(6)
 FRET T(6)
.nz:
 FC c_expmax,T(4)
 mov si,T(3)
 mov di,T(4)
 call fcmpabs
 cmp ax,0
 jle .rng
 test byte [T(3)+10],0x80
 jz .ovf
 mov bx,T(6)
 call fzero
 FRET T(6)
.ovf:
 FERR
.rng:
 FC c_invln2,T(4)
 F2 fmul,T(3),T(4),T(4)
 F1 fround,T(4),T(4)
 mov si,T(4)
 call ftoi32                     ; k
 mov [V_EXPK],ax
 FC c_ln2hi,T(5)
 F2 fmul,T(4),T(5),T(5)
 F2 fsub,T(3),T(5),T(3)
 FC c_ln2lo,T(5)
 F2 fmul,T(4),T(5),T(5)
 F2 fsub,T(3),T(5),T(3)
 FC c_one,T(6)
 FC c_one,T(7)
 mov cx,1
.l:
 F2 fmul,T(7),T(3),T(7)
 mov ax,cx
 cwd
 mov bx,T(8)
 call fromi32
 F2 fdiv,T(7),T(8),T(7)
 F2 fadd,T(6),T(7),T(6)
 cmp word [T(7)+6],0
 je .done
 mov ax,[T(6)+8]
 sub ax,[T(7)+8]
 cmp ax,68
 jg .done
 inc cx
 cmp cx,40
 jb .l
.done:
 mov ax,[V_EXPK]
 mov bx,T(6)
 call fldexp
 FRET T(6)

; ---------------------------------------- s + s^3/3 + s^5/5 + ... (|s| klein)
; Reihe für artanh(s) = ln((1+s)/(1-s))/2; Grundlage für ln
ser_atanh:
 PUSHALL
 mov bx,T(9)
 call fcopy
 F2 fmul,T(9),T(9),T(10)
 FCPY T(9),T(11)
 FCPY T(9),T(12)
 mov cx,3
.l:
 F2 fmul,T(11),T(10),T(11)
 mov ax,cx
 cwd
 mov bx,T(13)
 call fromi32
 F2 fdiv,T(11),T(13),T(13)
 F2 fadd,T(12),T(13),T(12)
 cmp word [T(13)+6],0
 je .done
 mov ax,[T(12)+8]
 sub ax,[T(13)+8]
 cmp ax,68
 jg .done
 add cx,2
 cmp cx,121
 jb .l
.done:
 FRET T(12)

; ------------------------------------------------------- natürlicher Log.
; ln x: x = m * 2^e mit 1/√2 <= m < √2 (Exponent abtrennen), dann
; ln m = 2 * artanh((m-1)/(m+1)) über ser_atanh (|s| < 0,18, schnell),
; ln x = ln m + e * ln 2. x <= 0 -> Fehler.
fln:
 PUSHALL
 mov bx,T(14)
 call fcopy
 cmp word [T(14)+6],0
 je .err
 test byte [T(14)+10],0x80
 jz .ok
.err:
 FERR
.ok:
 mov ax,[T(14)+8]
 mov word [T(14)+8],0            ; m = Mantisse allein (0,5..1)
 push ax
 FC c_sqrth,T(15)
 mov si,T(14)
 mov di,T(15)
 call fcmp
 pop dx
 cmp ax,0
 jge .m                          ; m < 1/√2: m*2, e-1
 mov word [T(14)+8],1
 dec dx
.m:
 push dx
 FC c_one,T(16)
 F2 fsub,T(14),T(16),T(15)
 F2 fadd,T(14),T(16),T(16)
 F2 fdiv,T(15),T(16),T(15)
 F1 ser_atanh,T(15),T(15)
 mov ax,1
 mov bx,T(15)
 call fldexp
 pop ax
 cwd
 mov bx,T(14)
 call fromi32                   ; T14 = e
 FC c_ln2lo,T(16)
 F2 fmul,T(14),T(16),T(16)
 F2 fadd,T(15),T(16),T(15)
 FC c_ln2hi,T(16)
 F2 fmul,T(14),T(16),T(16)
 F2 fadd,T(15),T(16),T(15)
 FRET T(15)

; ln(1+y), genau auch für kleine y: für |y| < 0,4 direkt
; 2 * artanh(y/(2+y)), sonst ln(1+y). Für die Areafunktionen.
flog1p:
 PUSHALL
 mov bx,T(17)
 call fcopy
 FC c_0p4,T(18)
 mov si,T(17)
 mov di,T(18)
 call fcmpabs
 cmp ax,0
 jl .small
 FC c_one,T(18)
 F2 fadd,T(17),T(18),T(18)
 F1 fln,T(18),T(18)
 FRET T(18)
.small:
 FC c_two,T(18)
 F2 fadd,T(17),T(18),T(18)
 F2 fdiv,T(17),T(18),T(18)
 F1 ser_atanh,T(18),T(18)
 mov ax,1
 mov bx,T(18)
 call fldexp
 FRET T(18)

; log10(x) = ln(x) * (1/ln 10), log2(x) = ln(x) * (1/ln 2)
flog10:
 call fln
 push si
 push di
 mov si,c_invln10
 jmp flog_mul
flog2:
 call fln
 push si
 push di
 mov si,c_invln2
flog_mul:
 push bx
 mov bx,T(17)
 call cload
 pop bx
 mov si,bx
 mov di,T(17)
 call fmul
 pop di
 pop si
 ret

; log_b(a) = ln a / ln b: SI = a, DI = b
flogy:
 PUSHALL
 F1 fln,si,T(26)
 pop bp
 pop di
 push di
 push bp
 F1 fln,di,T(27)
 cmp word [T(27)+6],0
 jne .ok
 FERR
.ok:
 F2 fdiv,T(26),T(27),T(26)
 FRET T(26)

; SI = x, BX = Ergebnis, AL = 0 sin, 1 cos; AH = 1 Gradmaß.
; Bereichsreduktion: x = n * 90° + r mit |r| <= 45° (im Gradmaß exakt,
; dann r ins Bogenmaß; im Bogenmaß mit π/2 in zwei Teilen hi+lo).
; Der Quadrant n (+1 bei cos) entscheidet: gerade -> sin-Reihe von r,
; ungerade -> cos-Reihe von r; Bit 1 von n -> Vorzeichen umdrehen.
; Ist r nur noch Rundungsrest von x (z. B. sin 180°), wird r = 0.
; Reihen: sin r = r - r³/3! + ..., cos r = 1 - r²/2! + ...
sincos_core:
 PUSHALL
 mov bx,T(19)
 call fcopy
 FCPY T(19),T(22)
 mov cl,al
 xor ch,ch
 push cx
 or ah,ah
 jz .rad
 FC c_90,T(21)
 F2 fdiv,T(19),T(21),T(20)
 F1 fround,T(20),T(20)
 F2 fmul,T(20),T(21),T(21)
 F2 fsub,T(19),T(21),T(19)
 FC c_pi180,T(21)
 F2 fmul,T(19),T(21),T(19)
 jmp .red
.rad:
 FC c_twoopi,T(21)
 F2 fmul,T(19),T(21),T(20)
 F1 fround,T(20),T(20)
 FC c_pio2hi,T(21)
 F2 fmul,T(20),T(21),T(21)
 F2 fsub,T(19),T(21),T(19)
 FC c_pio2lo,T(21)
 F2 fmul,T(20),T(21),T(21)
 F2 fsub,T(19),T(21),T(19)
.red:
 mov si,T(20)
 call ftoi32
 pop cx
 jnc .nok
 FERR
.nok:
 mov dx,ax
 or ax,ax
 jz .nosnap
 cmp word [T(19)+6],0
 je .nosnap
 mov ax,[T(22)+8]
 sub ax,[T(19)+8]
 cmp ax,58
 jl .nosnap
 mov bx,T(19)
 call fzero
.nosnap:
 add dx,cx
 mov [V_SCN],dx                  ; Quadrant (+1 bei cos)
 F2 fmul,T(19),T(19),T(23)
 test word [V_SCN],1             ; ungerade: cos-Reihe
 jnz .cos
 FCPY T(19),T(24)
 FCPY T(19),T(25)
 mov cx,2
 jmp .ser
.cos:
 FC c_one,T(24)
 FC c_one,T(25)
 mov cx,1
.ser:
 ; Glied *= -r²/(cx*(cx+1)), cx += 2
 F2 fmul,T(25),T(23),T(25)
 mov ax,cx
 inc ax
 mul cx
 mov bx,T(21)
 call fromu32
 F2 fdiv,T(25),T(21),T(25)
 xor byte [T(25)+10],0x80
 F2 fadd,T(24),T(25),T(24)
 cmp word [T(25)+6],0
 je .done
 mov ax,[T(24)+8]
 sub ax,[T(25)+8]
 cmp ax,68
 jg .done
 add cx,2
 cmp cx,60
 jb .ser
.done:
 test word [V_SCN],2             ; Quadrant 2/3: negativ
 jz .pos
 F1 fneg,T(24),T(24)
.pos:
 FRET T(24)

; sin/cos im eingestellten Winkelmaß (S_DEG), fsin_rad immer Bogenmaß
fsin:
 push ax
 mov al,0
 mov ah,[S_DEG]
 call sincos_core
 pop ax
 ret
fcos:
 push ax
 mov al,1
 mov ah,[S_DEG]
 call sincos_core
 pop ax
 ret
fsin_rad:
 push ax
 xor ax,ax
 call sincos_core
 pop ax
 ret
; tan = sin / cos (cos = 0, z. B. 90° -> Fehler)
ftan:
 PUSHALL
 mov bx,T(26)
 call fsin
 mov bx,T(27)
 call fcos
 cmp word [T(27)+6],0
 jne .ok
 FERR
.ok:
 F2 fdiv,T(26),T(27),T(26)
 FRET T(26)

; ------------------------------------------------------------ Arcus
; arctan im Bogenmaß: Vorzeichen abtrennen; x > 1 -> π/2 - atan(1/x);
; x > tan 15° -> π/6 + atan((x√3 - 1)/(x + √3)). Danach ist |x| klein und
; die Reihe x - x³/3 + x⁵/5 - ... läuft schnell.
fatan_rad:
 PUSHALL
 mov bx,T(26)
 call fcopy
 mov al,[T(26)+10]
 mov [V_ATS],al
 mov byte [T(26)+10],0
 mov byte [V_ATF],0
 FC c_one,T(27)
 mov si,T(26)
 mov di,T(27)
 call fcmp
 cmp ax,0
 jle .ni
 or byte [V_ATF],1
 F2 fdiv,T(27),T(26),T(26)
.ni:
 FC c_tan15,T(27)
 mov si,T(26)
 mov di,T(27)
 call fcmp
 cmp ax,0
 jle .no
 or byte [V_ATF],2
 FC c_sqrt3,T(27)
 F2 fmul,T(26),T(27),T(28)
 F2 fadd,T(26),T(27),T(29)
 FC c_one,T(27)
 F2 fsub,T(28),T(27),T(28)
 F2 fdiv,T(28),T(29),T(26)
.no:
 F2 fmul,T(26),T(26),T(27)
 FCPY T(26),T(28)
 FCPY T(26),T(29)
 mov cx,3
.l:
 F2 fmul,T(29),T(27),T(29)
 xor byte [T(29)+10],0x80
 mov ax,cx
 cwd
 mov bx,T(30)
 call fromi32
 F2 fdiv,T(29),T(30),T(30)
 F2 fadd,T(28),T(30),T(28)
 cmp word [T(30)+6],0
 je .done
 mov ax,[T(28)+8]
 sub ax,[T(30)+8]
 cmp ax,68
 jg .done
 add cx,2
 cmp cx,121
 jb .l
.done:
 test byte [V_ATF],2
 jz .n2
 FC c_pi6,T(30)
 F2 fadd,T(28),T(30),T(28)
.n2:
 test byte [V_ATF],1
 jz .n1
 FC c_pio2,T(30)
 F2 fsub,T(30),T(28),T(28)
.n1:
 cmp word [T(28)+6],0
 je .z
 mov al,[V_ATS]
 mov [T(28)+10],al
.z:
 FRET T(28)

; arcsin im Bogenmaß: asin x = atan(x / √((1-x)(1+x))); |x| = 1 -> ±π/2,
; |x| > 1 -> Fehler
fasin_rad:
 PUSHALL
 mov bx,T(31)
 call fcopy
 FC c_one,T(32)
 mov si,T(31)
 mov di,T(32)
 call fcmpabs
 cmp ax,0
 jle .ok
 FERR
.ok:
 jl .gen
 FC c_pio2,T(32)
 mov al,[T(31)+10]
 mov [T(32)+10],al
 FRET T(32)
.gen:
 F2 fsub,T(32),T(31),T(33)         ; 1-x
 F2 fadd,T(32),T(31),T(32)         ; 1+x
 F2 fmul,T(33),T(32),T(32)
 F1 fsqrt,T(32),T(32)
 F2 fdiv,T(31),T(32),T(31)
 F1 fatan_rad,T(31),T(31)
 FRET T(31)

; Bogenmaß -> Anzeige (Grad, wenn eingestellt), BX in-place
rad_out:
 cmp byte [S_DEG],0
 je .d
 push si
 push di
 push bx
 mov bx,T(34)
 mov si,c_d180pi
 call cload
 pop bx
 mov si,bx
 mov di,T(34)
 call fmul
 pop di
 pop si
.d:
 ret

; Arcusfunktionen für die Tasten (Ergebnis im eingestellten Winkelmaß);
; acos x = π/2 - asin x
fatan:
 call fatan_rad
 jmp rad_out
fasin:
 call fasin_rad
 jmp rad_out
facos:
 call fasin_rad
 push si
 push di
 push bx
 mov bx,T(34)
 mov si,c_pio2
 call cload
 pop bx
 mov si,T(34)
 mov di,bx
 call fsub
 pop di
 pop si
 jmp rad_out

; ------------------------------------------------------- Hyperbelfunktionen
; sinh: für |x| < 1/2 die Reihe x + x³/3! + x⁵/5! + ... (genau auch bei
; kleinem x), sonst (e^x - e^-x) / 2. cosh = (e^|x| + e^-|x|) / 2.
fsinh:
 PUSHALL
 mov bx,T(35)
 call fcopy
 mov al,[T(35)+10]
 mov [V_HYS],al
 mov byte [T(35)+10],0
 FC c_half,T(36)
 mov si,T(35)
 mov di,T(36)
 call fcmp
 cmp ax,0
 jge .big
 F2 fmul,T(35),T(35),T(36)
 FCPY T(35),T(37)
 FCPY T(35),T(38)
 mov cx,2
.l:
 F2 fmul,T(38),T(36),T(38)
 mov ax,cx
 inc ax
 mul cx
 mov bx,T(39)
 call fromu32
 F2 fdiv,T(38),T(39),T(38)
 F2 fadd,T(37),T(38),T(37)
 cmp word [T(38)+6],0
 je .sg
 mov ax,[T(37)+8]
 sub ax,[T(38)+8]
 cmp ax,68
 jg .sg
 add cx,2
 cmp cx,80
 jb .l
 jmp .sg
.big:
 F1 fexp,T(35),T(36)
 FC c_one,T(37)
 F2 fdiv,T(37),T(36),T(37)
 F2 fsub,T(36),T(37),T(37)
 mov ax,-1
 mov bx,T(37)
 call fldexp
.sg:
 cmp word [T(37)+6],0
 je .r
 mov al,[V_HYS]
 mov [T(37)+10],al
.r:
 FRET T(37)

fcosh:
 PUSHALL
 F1 fabs,si,T(35)
 F1 fexp,T(35),T(36)
 FC c_one,T(37)
 F2 fdiv,T(37),T(36),T(37)
 F2 fadd,T(36),T(37),T(37)
 mov ax,-1
 mov bx,T(37)
 call fldexp
 FRET T(37)

; tanh: für |x| über 23 einfach ±1 (genauer geht es nicht), sonst sinh/cosh
ftanh:
 PUSHALL
 mov bx,T(40)
 call fcopy
 FC c_23,T(41)
 mov si,T(40)
 mov di,T(41)
 call fcmpabs
 cmp ax,0
 jle .gen
 FC c_one,T(41)
 mov al,[T(40)+10]
 mov [T(41)+10],al
 FRET T(41)
.gen:
 F1 fsinh,T(40),T(41)
 F1 fcosh,T(40),T(42)
 F2 fdiv,T(41),T(42),T(41)
 FRET T(41)

; Areafunktionen über log1p, damit kleine Argumente genau bleiben:
; arsinh x = ±log1p(|x| + x²/(1+√(1+x²)))
; arcosh x = log1p((x-1) + √((x-1)(x+1)))   (x < 1 -> Fehler)
; artanh x = log1p(2x/(1-x)) / 2            (|x| >= 1 -> Fehler)
fasinh:
 PUSHALL
 mov bx,T(40)
 call fcopy
 mov al,[T(40)+10]
 mov [V_HYS],al
 mov byte [T(40)+10],0
 F2 fmul,T(40),T(40),T(41)        ; a²
 FC c_one,T(42)
 F2 fadd,T(41),T(42),T(43)
 F1 fsqrt,T(43),T(43)
 F2 fadd,T(43),T(42),T(43)
 F2 fdiv,T(41),T(43),T(41)
 F2 fadd,T(41),T(40),T(41)
 F1 flog1p,T(41),T(41)
 cmp word [T(41)+6],0
 je .r
 mov al,[V_HYS]
 mov [T(41)+10],al
.r:
 FRET T(41)

facosh:
 PUSHALL
 mov bx,T(40)
 call fcopy
 FC c_one,T(42)
 mov si,T(40)
 mov di,T(42)
 call fcmp
 cmp ax,0
 jge .ok
 FERR
.ok:
 F2 fsub,T(40),T(42),T(41)        ; x-1
 F2 fadd,T(40),T(42),T(43)        ; x+1
 F2 fmul,T(41),T(43),T(43)
 F1 fsqrt,T(43),T(43)
 F2 fadd,T(41),T(43),T(41)
 F1 flog1p,T(41),T(41)
 FRET T(41)

fatanh:
 PUSHALL
 mov bx,T(40)
 call fcopy
 FC c_one,T(42)
 mov si,T(40)
 mov di,T(42)
 call fcmpabs
 cmp ax,0
 jl .ok
 FERR
.ok:
 F2 fsub,T(42),T(40),T(41)        ; 1-x
 F2 fadd,T(40),T(40),T(43)        ; 2x
 F2 fdiv,T(43),T(41),T(41)
 F1 flog1p,T(41),T(41)
 mov ax,-1
 mov bx,T(41)
 call fldexp
 FRET T(41)

; ------------------------------------------------------------ Potenzen
; ZF=1, wenn SI eine ungerade ganze Zahl ist (bis auf Rundungsrest)
f_is_odd_near:
 PUSHALL
 F1 fround,si,T(41)
 mov si,T(41)
 call ftoi32
 jc .no
 test ax,1
 jz .no
 pop bp
 pop di
 pop si
 push si
 push di
 push bp
 mov di,T(41)
 mov bx,T(42)
 call fsub
 cmp word [T(42)+6],0
 je .yes
 mov ax,[si+8]
 sub ax,[T(42)+8]
 cmp ax,48
 jg .yes
.no:
 POPALL
 or sp,sp                        ; ZF=0
 ret
.yes:
 POPALL
 cmp ax,ax                       ; ZF=1
 ret

; x^y: SI = x, DI = y.
; y = 0 -> 1; x = 0 -> 0 (bei y < 0 Fehler).
; Ganzzahliges y (|y| < 2^20): genau durch fortgesetztes Quadrieren
; (x^13 = x^8 * x^4 * x^1), negatives y -> 1 / x^|y|.
; Sonst e^(y * ln|x|); negatives x geht nur, wenn 1/y eine ungerade ganze
; Zahl ist (z. B. (-8)^(1/3) = -2), sonst Fehler.
fpow:
 PUSHALL
 mov bx,T(37)
 call fcopy
 mov si,di
 mov bx,T(38)
 call fcopy
 FC c_one,T(39)
 cmp word [T(38)+6],0
 jne .ynz
 FRET T(39)
.ynz:
 cmp word [T(37)+6],0
 jne .xnz
 test byte [T(38)+10],0x80
 jz .zero
 FERR
.zero:
 mov bx,T(39)
 call fzero
 FRET T(39)
.xnz:
 mov si,T(38)
 call fisint
 jnz .real
 call ftoi32
 jc .real
 test dx,0x8000
 jz .np
 neg ax
 adc dx,0
 neg dx
.np:
 cmp dx,0x10
 jae .real
 ; Ganzzahlpotenz durch Quadrieren, DX:AX = |y|
 FCPY T(37),T(40)
.sq:
 shr dx,1
 rcr ax,1
 jnc .nm
 push ax
 push dx
 F2 fmul,T(39),T(40),T(39)
 pop dx
 pop ax
.nm:
 mov cx,ax
 or cx,dx
 jz .sqd
 push ax
 push dx
 F2 fmul,T(40),T(40),T(40)
 pop dx
 pop ax
 cmp byte [S_ERR],0
 jne .sqd
 jmp .sq
.sqd:
 test byte [T(38)+10],0x80
 jz .r
 FC c_one,T(40)
 F2 fdiv,T(40),T(39),T(39)
.r:
 FRET T(39)
.real:
 mov byte [V_POW],0
 test byte [T(37)+10],0x80
 jz .gen
 FC c_one,T(40)
 F2 fdiv,T(40),T(38),T(40)
 mov si,T(40)
 call f_is_odd_near
 jz .odd
 FERR
.odd:
 mov byte [V_POW],0x80
 mov byte [T(37)+10],0
.gen:
 F1 fln,T(37),T(40)
 F2 fmul,T(40),T(38),T(40)
 F1 fexp,T(40),T(40)
 cmp word [T(40)+6],0
 je .gr
 mov al,[V_POW]
 mov [T(40)+10],al
.gr:
 FRET T(40)

; y-te Wurzel aus x: SI = x, DI = y -> x^(1/y). Negatives x nur bei
; ungeradem y (³√-8 = -2), sonst Fehler.
froot:
 PUSHALL
 cmp word [di+6],0
 jne .ok
 FERR
.ok:
 FC c_one,T(36)
 mov si,T(36)
 mov bx,T(36)
 call fdiv                       ; T36 = 1/y
 pop bp
 pop di
 pop si
 push si
 push di
 push bp
 test byte [si+10],0x80
 jz .pw
 mov si,di
 call f_is_odd_near
 jz .neg
 FERR
.neg:
 pop bp
 pop di
 pop si
 push si
 push di
 push bp
 F1 fabs,si,T(35)
 F2 fpow,T(35),T(36),T(35)
 F1 fneg,T(35),T(35)
 FRET T(35)
.pw:
 F2 fpow,si,T(36),T(35)
 FRET T(35)

; Gamma für z >= 0,5: SI -> BX (T50..T56). Erst z durch Gamma(z) =
; Gamma(z+1)/z hochschieben, bis w >= 20 (Produkt der Teiler in T51), dann
; Stirling-Reihe für ln Gamma(w) mit den Korrekturgliedern c_st..., e^ und
; durch das Produkt teilen.
gamma_pos:
 PUSHALL
 mov bx,T(50)
 call fcopy
 FC c_one,T(51)
 FC c_20,T(52)
.sh:
 mov si,T(50)
 mov di,T(52)
 call fcmp
 cmp ax,0
 jge .st
 F2 fmul,T(51),T(50),T(51)
 FC c_one,T(53)
 F2 fadd,T(50),T(53),T(50)
 jmp .sh
.st:
 ; lnG = (w-0,5) ln w - w + ln(2pi)/2 + Reihe
 F1 fln,T(50),T(52)
 FC c_half,T(53)
 F2 fsub,T(50),T(53),T(53)
 F2 fmul,T(52),T(53),T(52)
 F2 fsub,T(52),T(50),T(52)
 FC c_hln2pi,T(53)
 F2 fadd,T(52),T(53),T(52)
 FC c_one,T(53)
 F2 fdiv,T(53),T(50),T(53)        ; 1/w
 F2 fmul,T(53),T(53),T(54)        ; 1/w²
 FC c_st9,T(55)
 mov cx,4
 mov bp,c_st7
.h:
 F2 fmul,T(55),T(54),T(55)
 mov si,bp
 mov bx,T(56)
 call cload
 F2 fadd,T(55),T(56),T(55)
 sub bp,12
 loop .h
 F2 fmul,T(55),T(53),T(55)
 F2 fadd,T(52),T(55),T(52)
 F1 fexp,T(52),T(52)
 F2 fdiv,T(52),T(51),T(52)
 FRET T(52)

; Gamma(z) für alle z (Spiegelung unter 0,5)
fgamma:
 PUSHALL
 mov bx,T(66)
 call fcopy
 FC c_half,T(65)
 mov si,T(66)
 mov di,T(65)
 call fcmp
 cmp ax,0
 jl .refl
 F1 gamma_pos,T(66),T(66)
 FRET T(66)
.refl:
 ; Gamma(z) = pi / (sin(pi z) * Gamma(1-z))
 FC c_one,T(65)
 F2 fsub,T(65),T(66),T(65)
 F1 gamma_pos,T(65),T(65)
 FC c_pi,T(64)
 F2 fmul,T(66),T(64),T(66)
 F1 fsin_rad,T(66),T(66)
 F2 fmul,T(66),T(65),T(66)
 cmp word [T(66)+6],0
 jne .ok
 FERR
.ok:
 F2 fdiv,T(64),T(66),T(66)
 FRET T(66)

; x! (Ganzzahl genau, sonst Gamma(x+1))
ffact:
 PUSHALL
 mov bx,T(58)
 call fcopy
 mov si,T(58)
 call fisint
 jnz .gam
 test byte [T(58)+10],0x80
 jz .pos
 FERR
.pos:
 call ftoi32
 jc .big
 cmp ax,1755
 jb .ok
.big:
 FERR
.ok:
 mov cx,ax
 FC c_one,T(59)
 cmp cx,2
 jb .r
 mov dx,2
.l:
 push cx
 push dx
 mov ax,dx
 cwd
 mov bx,T(58)
 call fromi32
 F2 fmul,T(59),T(58),T(59)
 pop dx
 pop cx
 inc dx
 cmp dx,cx
 jbe .l
.r:
 FRET T(59)
.gam:
 FC c_one,T(59)
 F2 fadd,T(58),T(59),T(58)
 F1 fgamma,T(58),T(59)
 FRET T(59)

; Zufallszahl 0 <= x < 1 (xorshift32, Startwert in V_SEED) -> BX
frand:
 PUSHALL
 mov ax,[V_SEED]
 mov dx,[V_SEED+2]
 mov cx,ax
 or cx,dx
 jnz .s
 mov ax,0x1234
 mov dx,0x5678
.s:
 ; x ^= x << 13
 mov si,ax
 mov di,dx
 mov cx,13
.a:
 shl si,1
 rcl di,1
 loop .a
 xor ax,si
 xor dx,di
 ; x ^= x >> 17
 mov si,dx
 shr si,1
 xor ax,si
 ; x ^= x << 5
 mov si,ax
 mov di,dx
 mov cx,5
.b:
 shl si,1
 rcl di,1
 loop .b
 xor ax,si
 xor dx,di
 mov [V_SEED],ax
 mov [V_SEED+2],dx
 pop bp
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 push bx
 push cx
 push dx
 push si
 push di
 push bp
 mov ax,[V_SEED]
 mov dx,[V_SEED+2]
 call fromu32
 mov ax,-32
 call fldexp
 POPALL
 ret
