; SPDX-License-Identifier: Apache-2.0
; Copyright 2026 Johannes Möller, Syhra
; fmt.inc - Zahl <-> Text in deutscher Schreibweise (1.234.567,89 / 1,5e-12)
; (englische Ausgabe: DEC_CH/GRP_CH aus rechner.nasm, 1,234,567.89)
;
; ftoa   Zahl -> Anzeigetext (fest oder wissenschaftlich, ohne Endnullen)
; atof   getippter Text -> Zahl

%define DGBUF 0x380            ; 32 Bytes Ziffern
%define F_D   0x3A0            ; gewünschte Stellenzahl
%define F_E   0x3A2            ; Zehnerexponent
%define F_SC  0x3A4            ; Skalierung beim Einlesen
%define F_ND  0x3A6            ; Ziffernzähler
%define F_FR  0x3A8            ; Nachkommastellen
%define F_FL  0x3AA            ; Flags Einlesen
%define F_EX  0x3AC            ; Exponent Einlesen
%define F_T   0x3AE            ; Hilfswort

; T(60) = positiver Wert, CX = Stellen D -> DGBUF (D Ziffern als ASCII),
; [F_E] = Zehnerexponent der ersten Ziffer (Wert = 0,d1d2... * 10^(E+1)).
; Vorgehen: E aus dem Zweierexponenten schätzen (* log10(2) = 19728/65536),
; Wert mit 10^(D-1-E) zur ganzen Zahl mit D Stellen skalieren und runden.
; Liegt sie nicht zwischen 10^(D-1) und 10^D, E korrigieren und nochmal.
; Dann die ganze Zahl (64 Bit) durch fortgesetztes Teilen durch 10 von
; hinten in Ziffern zerlegen.
ftoa_digits:
 PUSHALL
 mov [F_D],cx
 mov ax,[T(60)+8]
 dec ax
 mov dx,19728                    ; log10(2) * 65536
 imul dx
 mov [F_E],dx
.again:
 FCPY T(60),T(61)
 mov cx,[F_D]
 dec cx
 sub cx,[F_E]
 mov bx,T(61)
 call fscale10
 F1 fround,T(61),T(61)
 FC c_one,T(62)
 mov cx,[F_D]
 mov bx,T(62)
 call fscale10                  ; 10^D
 mov si,T(61)
 mov di,T(62)
 call fcmp
 cmp ax,0
 jl .nothigh
 inc word [F_E]
 jmp .again
.nothigh:
 FC c_one,T(62)
 mov cx,[F_D]
 dec cx
 mov bx,T(62)
 call fscale10                  ; 10^(D-1)
 mov si,T(61)
 mov di,T(62)
 call fcmp
 cmp ax,0
 jge .ok
 dec word [F_E]
 jmp .again
.ok:
 ; ganze Zahl T(61) -> 64 Bit in WA+2..WA+8
 mov si,T(61)
 mov di,WA
 call ld_work
 mov cx,64
 sub cx,[T(61)+8]
 call shr_work
 ; D Ziffern von hinten erzeugen
 mov di,DGBUF
 add di,[F_D]
 mov byte [di],0
 mov cx,[F_D]
.dig:
 dec di
 xor dx,dx
 mov bx,10
 mov ax,[WA+8]
 div bx
 mov [WA+8],ax
 mov ax,[WA+6]
 div bx
 mov [WA+6],ax
 mov ax,[WA+4]
 div bx
 mov [WA+4],ax
 mov ax,[WA+2]
 div bx
 mov [WA+2],ax
 add dl,'0'
 mov [di],dl
 loop .dig
 POPALL
 ret

; SI = Wert, CX = Stellen (2..16), DI = Ausgabe -> CX = Länge.
; Form wählen:
;  - E zwischen 0 und D-1: feste Schreibweise mit Tausendertrennung
;    (1.234.567,89),
;  - kleine Zahlen: 0,000ddd, solange mindestens 3 Ziffern übrig bleiben,
;  - sonst wissenschaftlich d,ddde±n (6,02e23).
; Nullen am Ende der Nachkommastellen fallen weg (.strip).
ftoa:
 PUSHALL
 push di
 mov bp,cx
 mov bx,T(60)
 call fcopy
 cmp word [T(60)+6],0
 jne .nz
 mov al,'0'
 stosb
 jmp .end
.nz:
 test byte [T(60)+10],0x80
 jz .pos
 mov al,'-'
 stosb
 mov byte [T(60)+10],0
.pos:
 mov cx,bp
 call ftoa_digits
 mov ax,[F_E]
 cmp ax,0
 jl .neg
 cmp ax,bp
 jl .fixed
 jmp .sci
.neg:
 ; 0,000ddd: Stellen D+E, mindestens 3 signifikante
 mov cx,bp
 add cx,ax
 cmp cx,3
 jl .sci
 call ftoa_digits
 mov ax,[F_E]
 cmp ax,0
 jge .fixed2
 mov al,'0'
 stosb
 mov al,DEC_CH
 stosb
 mov cx,[F_E]
 neg cx
 dec cx
 jcxz .lz
 mov al,'0'
 rep stosb
.lz:
 mov si,DGBUF
 mov cx,[F_D]
 call .strip
 rep movsb
 jmp .end
.fixed2:
 mov bp,[F_D]
.fixed:
 ; ganzzahliger Teil mit Tausenderpunkten, dann Nachkommastellen
 mov si,DGBUF
 mov cx,[F_E]
 inc cx                          ; Ziffern vor dem Komma
 mov dx,cx
.ip:
 movsb
 dec dx
 jz .ipd
 mov ax,dx
 push dx
 xor dx,dx
 mov bx,3
 div bx
 or dx,dx
 pop dx
 jnz .ip
 mov al,GRP_CH
 stosb
 jmp .ip
.ipd:
 mov cx,[F_D]
 sub cx,[F_E]
 dec cx                          ; Nachkommaziffern
 call .strip
 jcxz .end
 mov al,DEC_CH
 stosb
 rep movsb
 jmp .end
.sci:
 mov cx,bp
 call ftoa_digits
 mov si,DGBUF
 movsb
 mov cx,[F_D]
 dec cx
 call .strip
 jcxz .noc
 mov al,DEC_CH
 stosb
 rep movsb
.noc:
 mov al,'e'
 stosb
 mov ax,[F_E]
 or ax,ax
 jns .ep
 neg ax
 push ax
 mov al,'-'
 stosb
 pop ax
.ep:
 call put_uint
.end:
 mov cx,di
 pop di
 sub cx,di
 mov [F_T],cx
 POPALL
 mov cx,[F_T]
 ret
; CX Ziffern ab SI: abschließende Nullen weglassen -> CX
.strip:
 jcxz .sd
 push si
 add si,cx
.sl:
 dec si
 cmp byte [si],'0'
 jne .sp
 loop .sl
.sp:
 pop si
.sd:
 ret

; AX (vorzeichenlos) als Dezimalzahl nach ES:DI (Ziffern über den Stapel
; umgedreht); für den Exponenten der wissenschaftlichen Schreibweise
put_uint:
 push ax
 push bx
 push cx
 push dx
 xor cx,cx
 mov bx,10
.d:
 xor dx,dx
 div bx
 push dx
 inc cx
 or ax,ax
 jnz .d
.o:
 pop ax
 add al,'0'
 stosb
 loop .o
 pop dx
 pop cx
 pop bx
 pop ax
 ret

; Text DS:SI, Länge CX -> FN BX. Erlaubt: - Ziffern , . e
; Ziffern werden als ganze Zahl gesammelt (wert*10 + ziffer, höchstens 19
; gültige Ziffern; weitere vor dem Komma zählen nur in F_SC), die Stellen
; hinter dem Komma in F_FR. Zum Schluss mit 10^(Exponent - F_FR + F_SC)
; skalieren. F_FL Bits: 1 Minus, 2 Komma gesehen, 4 'e' gesehen,
; 8 Exponent negativ.
atof:
 PUSHALL
 push bx
 mov bx,T(61)
 call fzero
 xor ax,ax
 mov [F_ND],ax
 mov [F_FR],ax
 mov [F_FL],ax
 mov [F_EX],ax
 mov [F_SC],ax
 or cx,cx
 jnz .ch
 jmp .fin
.ch:
 lodsb
 cmp al,'-'
 jne .nm
 test byte [F_FL],4
 jz .msg
 or byte [F_FL],8               ; Exponent negativ
 jmp .next
.msg:
 xor byte [F_FL],1
 jmp .next
.nm:
 cmp al,','
 jne .nc
 or byte [F_FL],2
 jmp .next
.nc:
 cmp al,'e'
 jne .ne
 or byte [F_FL],4
 jmp .next
.ne:
 cmp al,'0'
 jb .next
 cmp al,'9'
 ja .next
 sub al,'0'
 xor ah,ah
 test byte [F_FL],4
 jz .mant
 push ax
 mov ax,[F_EX]
 mov dx,10
 mul dx
 pop dx
 add ax,dx
 cmp ax,9999
 jbe .exok
 mov ax,9999
.exok:
 mov [F_EX],ax
 jmp .next
.mant:
 cmp word [F_ND],19
 jb .take
 test byte [F_FL],2
 jnz .next
 inc word [F_SC]
 jmp .next
.take:
 push si
 push cx
 push ax
 FC c_ten,T(62)
 F2 fmul,T(61),T(62),T(61)
 pop ax
 push ax
 cwd
 mov bx,T(62)
 call fromi32
 F2 fadd,T(61),T(62),T(61)
 pop ax
 pop cx
 pop si
 cmp word [T(61)+6],0
 je .lead
 inc word [F_ND]
.lead:
 test byte [F_FL],2
 jz .next
 inc word [F_FR]
.next:
 dec cx
 jz .fin
 jmp .ch
.fin:
 mov cx,[F_EX]
 test byte [F_FL],8
 jz .ep
 neg cx
.ep:
 sub cx,[F_FR]
 add cx,[F_SC]
 mov bx,T(61)
 call fscale10
 test byte [F_FL],1
 jz .sg
 F1 fneg,T(61),T(61)
.sg:
 pop bx
 mov si,T(61)
 call fcopy
 POPALL
 ret
