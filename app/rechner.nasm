; SPDX-License-Identifier: Apache-2.0
; Copyright 2026 Johannes Möller, Syhra
; Rechner für GeoWorks 1.2 / Ensemble 1.2 (Kernel 622.3, UI 693.0).
; Standard- und wissenschaftlicher Taschenrechner nach Art des iPhone-Rechners
; mit Umrechnung von Einheiten. Reiner 8086-Code, eigenes Gleitkomma-Rechenwerk.
%include "ensemble12.inc"
; Sprache: lang.inc enthält für die englische Ausgabe "%define LANG_EN"
; (build.sh legt sie an; app/lang.inc ist leer = deutsch).
%include "lang.inc"
%ifdef LANG_EN
%define DEC_CH '.'              ; Dezimalpunkt
%define GRP_CH ','              ; Tausendertrennung
%else
%define DEC_CH ','              ; Dezimalkomma
%define GRP_CH '.'              ; Tausenderpunkt
%endif
%define PROCESS_CLASS 0x40
%define VIS_CLASS 0x100
%define VIS_RES   11
%define VIS_CHUNK 0x22
%define FONT_SANS 0x1200
%define CANVAS_W  420
%define CANVAS_H  280

; ---- dgroup (Prozessdaten) ----
%define V_SEG  0xAC            ; Segment des Zustandsblocks
%define V_HAN  0xAE
%define V_WIN  0xB0            ; 1 = Fenster offen
%define V_ODS  0xC0
%define V_OSI  0xC2
; Info-Dialog (Prozess zeichnet in die Info-Ansicht, wie BeispielApp 2.4)
%define V_FW   0xC4            ; Groesse der Info-Ansicht beim Zeichnen
%define V_FH   0xC6
%define V_WTAB 0xC8            ; Berkeley-Breitentabelle der Schriftgroesse
%define V_INFO 0xCA            ; 1 = Info-Dialog offen

; ---- muss zu tools/postbuild.pl passen ----
%define UI_RES   3             ; Interface-Block
%define D_DLG    0xac          ; GenSummons "Info ueber Rechner"
%define INFO_W   264           ; Groesse der Zeichenflaeche im Dialog
%define INFO_H   232
%define FONT_BERK 0x0202       ; Berkeley
%define C_DLG    7             ; Dialoggrau (Motif)

; ---- Zustandsblock (0x000..0x3BF: Rechenwerk, siehe fmath.inc/fmt.inc) ----
%define S_DG    0x3C0          ; dgroup-Segment
%define S_MODE  0x3C2          ; 0 Standard, 1 Wissenschaftlich, 2 Umrechnen
%define S_ENT   0x3C3          ; 1 = Zahl wird eingegeben
%define S_AOP   0x3C4          ; 1 = zuletzt Rechenzeichen gedrückt
%define S_EST   0x3C5          ; 1 = Fehler wird angezeigt
%define S_2ND   0x3C6
%define S_RGB   0x3C7          ; 1 = Echtfarben
%define S_PEND  0x3C8          ; Tastencode des wartenden Rechenzeichens
%define S_IBL   0x3C9          ; Länge der Eingabe
%define S_NSP   0x3CA          ; Zahlenstapel
%define S_OSP   0x3CC          ; Operatorstapel
%define S_LOP   0x3CE          ; letzte Rechenart für wiederholtes =
%define S_CAT   0x3D0
%define S_UF    0x3D1
%define S_UT    0x3D2
%define S_HN    0x3D3          ; Einträge im Verlauf
%define S_PRESS 0x3D4          ; gerade gedrückte Taste (FFh keine)
%define S_GS    0x3D6          ; GState beim Zeichnen
%define S_FSZ   0x3D8          ; Schriftgröße
%define S_ECX   0x3DA          ; Register beim Eintritt (für die Oberklasse)
%define S_EDX   0x3DC
%define S_EBP   0x3DE
%define IB      0x3E0          ; Eingabetext, 32 Bytes
%define X       0x400          ; angezeigter Wert
%define MEM     0x40C
%define LASTB   0x418
%define CONVR   0x424
%define TX1     0x430
%define TX2     0x43C
%define TX3     0x448
%define S_TMP   0x454          ; Hilfswörter 0x454..0x45F
%define S_TMP2  0x456
%define S_TMP3  0x458
%define S_TMP4  0x45A
%define NS      0x460          ; 16 Zahlen
%define OPS     0x520          ; 32 Operatoren
%define HIST    0x540          ; 7 Zahlen
%define DSTR    0x5A0          ; Anzeigetext, 48 Bytes
%define LSTR    0x5D0          ; Hilfstext, 48 Bytes
%define STATE_SIZE 0x700

%define HIST_MAX 7
%define NS_MAX   16
%define OPS_MAX  32

; ---- Tastencodes (wie tools/gen_consts.py) ----
%define K_COMMA 10
%define K_ADD 11
%define K_SUB 12
%define K_MUL 13
%define K_DIV 14
%define K_EQ  15
%define K_AC  16
%define K_NEG 17
%define K_PCT 18
%define K_LP  19
%define K_RP  20
%define K_MC  21
%define K_MP  22
%define K_MM  23
%define K_MR  24
%define K_2ND 25
%define K_X2  26
%define K_X3  27
%define K_XY  28
%define K_EX  29
%define K_10X 30
%define K_INV 31
%define K_SQRT 32
%define K_CBRT 33
%define K_YROOT 34
%define K_LN  35
%define K_LOG 36
%define K_FACT 37
%define K_SIN 38
%define K_COS 39
%define K_TAN 40
%define K_E   41
%define K_EE  42
%define K_RAD 43
%define K_SINH 44
%define K_COSH 45
%define K_TANH 46
%define K_PI  47
%define K_RAND 48
%define K_BS  49
%define K_CATP 50
%define K_CATN 51
%define K_FROMP 52
%define K_FROMN 53
%define K_TOP 54
%define K_TON 55
%define K_SWAP 56
%define K_COUNT 57

%define ST_NUM 0
%define ST_FN  1
%define ST_OP  2
%define ST_SCI 3
%define ST_SMALL 4

; logische Farben (Tabelle col_tab)
%define CL_BG 0
%define CL_NUM 1
%define CL_FN 2
%define CL_OP 3
%define CL_SCI 4
%define CL_WHITE 5
%define CL_BLACK 6
%define CL_NUMP 7
%define CL_FNP 8
%define CL_OPP 9
%define CL_DIM 10
%define CL_FRAME 11

; Textlage: Oberkante = Mitte - Größe*TXT_YC/100
%define TXT_YC 58

%include "fmath.inc"
%include "fmt.inc"

G1_METHOD 0x0a01, app_open
G1_METHOD 0x0a03, app_close
G1_METHOD 0x0004, meta_attach
G1_METHOD 0x0057, view_closed
G1_METHOD 0x0049, info_exposed
G1_METHOD 0x007b, info_kbd
G1_METHOD 0x0c03, info_menu
G1_METHOD 0x0c04, info_ok
vis_class_table:
 db 'G1VISCLS'
 dw 12
 dw 0x2071,0x0049,0x007b,0x00c3
 dw 0x0c10,0x0c11,0x0c12,0x0c13
 dw 0x0c14,0x0c16,0x0c17,0x0c18
 dw vis_draw,vis_exposed,vis_kbd_char,vis_start_select
 dw menu_std,menu_sci,menu_conv,menu_copy
 dw menu_clear,menu_col16,menu_rgb,size_redraw

; ============================================================ Prozess
app_open:
 push es
 pop ds
 mov word [V_WIN],0
 mov di,PROCESS_CLASS
 KCALL 489
 retf

app_close:
 xor cx,cx
 retf

meta_attach:
 mov di,PROCESS_CLASS
 KCALL 489
 retf

; Auch die Info-Ansicht gibt an den Prozess aus und meldet ihr Schliessen
; hier. Solange der Info-Dialog offen ist (V_INFO=1), gilt die Meldung ihr
; und das Hauptfenster bleibt offen - sonst zeichnet der Rechner nach dem
; Info-Dialog nicht mehr neu (Ansicht wechseln usw.).
view_closed:
 cmp word [V_INFO],0
 je .main
 mov word [V_INFO],0
 jmp .super
.main:
 mov word [V_WIN],0
.super:
 mov di,PROCESS_CLASS
 KCALL 489
 retf

; ============================================================ Info-Dialog
; Datei > Info ueber Rechner: echte GenSummons (gebaut in tools/postbuild.pl)
; mit einer kleinen GenView fester Groesse (INFO_W x INFO_H). Ihre Ausgabe ist
; der Prozess; er zeichnet Name, Version, JME-Logo und Copyright, jede Zeile
; ueber die Berkeley-Breiten mittig. Darunter "OK"; ESC loest "OK" aus
; (Moniker-Byte 0xFE wie im Ressource-Editor), zusaetzlich info_kbd.
; Die Hauptansicht gibt an das Vis-Objekt aus, nicht an den Prozess -
; MSG 0x0049 erreicht den Prozess also nur aus der Info-Ansicht.
info_menu:
 mov word [V_INFO],1
 mov ax,0x4197                    ; MSG_GEN_INTERACTION_INITIATE
 mov si,D_DLG
 call info_ui_call
 retf

info_ok:
 retf                             ; V_INFO loescht view_closed

info_kbd:
 test dl,0x81                     ; Loslassen / Zustandstasten durchlassen
 jnz .pass
 cmp cl,0x1b                      ; ESC
 jne .pass
 cmp word [V_INFO],1
 jne .pass
 mov ax,0x419a                    ; MSG_GEN_INTERACTION_DISMISS
 mov si,D_DLG
 call info_ui_call
 retf
.pass:
 mov di,PROCESS_CLASS
 KCALL 489
 retf

; AX Nachricht, SI Chunk im Interface-Block
info_ui_call:
 push bx
 push di
 push ax
 mov bx,UI_RES
 KCALL 150                        ; GeodeGetResourceHandle
 pop ax
 mov di,0x80c0
 KCALL 169                        ; ObjMessage (call)
 pop di
 pop bx
 ret

info_exposed:
 mov di,cx
 KCALL 211                        ; GrCreateState
 KCALL 446                        ; GrBeginUpdate
 call info_bounds
 call info_paint
 KCALL 447                        ; GrEndUpdate
 KCALL 212                        ; GrDestroyState
 retf

; DI = gstate: Groesse nach V_FW/V_FH, Ursprung auf die sichtbare Ecke
info_bounds:
 push di
 KCALL 440                        ; GrGetWinBounds
 pop di
 push ax
 push bx
 push cx
 push dx
 mov si,ax
 or si,bx
 jz .not
 mov dx,ax
 xor cx,cx
 xor ax,ax
 push di
 KCALL 310                        ; GrApplyTranslation
 pop di
.not:
 pop dx
 pop cx
 pop bx
 pop ax
 sub cx,ax
 sub dx,bx
 inc cx
 inc dx
 mov [V_FW],cx
 mov [V_FH],dx
 ret

; Zeilen aus info_tab: Groesse, y, Text (0 = Ende, Groesse 1 = Logo)
info_paint:
 mov al,C_DLG
 push di
 xor ah,ah
 KCALL 355                        ; GrSetAreaColor
 pop di
 xor ax,ax
 xor bx,bx
 mov cx,[V_FW]
 mov dx,[V_FH]
 push di
 KCALL 336                        ; GrFillRect
 pop di
 mov al,0                         ; schwarz
 push di
 xor ah,ah
 KCALL 359                        ; GrSetTextColor
 pop di
 mov si,info_tab
.l:
 mov al,[cs:si]
 or al,al
 jz .d
 mov bx,[cs:si+1]
 add si,3
 cmp al,1
 je .logo
 xor ah,ah
 push si
 push bx
 call info_font
 pop bx
 pop si
 call info_center
.skip:
 mov al,[cs:si]                   ; hinter die Null
 inc si
 or al,al
 jnz .skip
 jmp .l
.logo:
 push si
 mov ax,[V_FW]
 sub ax,72
 sar ax,1
 push di
 push ds
 push cs
 pop ds
 mov si,logo_bmp
 xor dx,dx                        ; kein Rueckruf
 xor cx,cx
 KCALL 326                        ; GrDrawBitmap
 pop ds
 pop di
 pop si
 jmp .l
.d:
 ret

; AX = Punktgroesse (10 oder 12), Stil normal
info_font:
 push di
 mov bx,bw10
 cmp ax,12
 jb .t
 mov bx,bw12
.t:
 mov [V_WTAB],bx
 mov dx,ax
 mov cx,FONT_BERK
 xor ah,ah
 KCALL 366                        ; GrSetFont
 pop di
 push di
 xor al,al
 mov ah,0xff
 KCALL 362                        ; GrSetTextStyle: alle Stile aus
 pop di
 ret

; CS:SI NUL-Text waagerecht zentriert in Zeile BX zeichnen
info_center:
 push bx
 xor dx,dx                        ; Breite in Pixeln
 push si
.w:
 mov al,[cs:si]
 or al,al
 jz .e
 inc si
 sub al,0x20
 jb .w
 xor ah,ah
 mov bx,ax
 add bx,[V_WTAB]
 mov al,[cs:bx]
 add dx,ax
 jmp .w
.e:
 pop si
 pop bx
 mov ax,[V_FW]
 sub ax,dx
 sar ax,1
 jns .x
 xor ax,ax
.x:
 push di
 push si
 push ds
 push cs
 pop ds
 xor cx,cx
 KCALL 330                        ; GrDrawText
 pop ds
 pop si
 pop di
 ret

; Groesse, y, Text  (GEOS-Zeichensatz: 0x9A o-Umlaut, 0x9F u-Umlaut, 0xA9 Copyright)
info_tab:
%ifdef LANG_EN
 db 12
 dw 6
 db 'Calculator',0
%else
 db 12
 dw 6
 db 'Rechner',0
%endif
 db 12
 dw 24
 db 'Version 1.3',0
 db 1                             ; Logo 72x72, kein Text
 dw 46
%ifdef LANG_EN
 db 10
 dw 126
 db 'Basic, Scientific, Convert',0
 db 10
 dw 140
 db 'Own arithmetic with 64-bit mantissa',0
 db 10
 dw 154
 db 'no math coprocessor needed',0
%else
 db 10
 dw 126
 db 'Standard, Wissenschaftlich, Umrechnen',0
 db 10
 dw 140
 db 'Eigenes Rechenwerk mit 64-Bit-Mantisse',0
 db 10
 dw 154
 db 'ohne Rechen-Koprozessor',0
%endif
 db 12
 dw 176
 db '2026 ',0xA9,' by M',0x9A,'llerjaner',0
 db 12
 dw 194
 db 'Johannes M',0x9A,'ller, Syhra',0
%ifdef LANG_EN
 db 10
 dw 214
 db 'Apache License 2.0',0
%else
 db 10
 dw 214
 db 'Apache-Lizenz 2.0',0
%endif
 db 0


; ============================================================ Vis-Objekt
; Eintritt: DS = Objektblock, ES = dgroup. Danach DS = ES = Zustandsblock.
%macro VIS_ENTER 0
 mov [es:V_ODS],ds
 mov [es:V_OSI],si
 push es
 pop ds
 call ensure_state
 mov [S_ECX],cx
 mov [S_EDX],dx
 mov [S_EBP],bp
%endmacro

vis_ret:
 mov es,[S_DG]
 mov si,[es:V_OSI]
 mov ds,[es:V_ODS]
 retf

vis_super:
 mov cx,[S_ECX]
 mov dx,[S_EDX]
 mov bp,[S_EBP]
 mov es,[S_DG]
 mov si,[es:V_OSI]
 mov ds,[es:V_ODS]
 mov di,VIS_CLASS
 KCALL 489
 retf

; DS = dgroup -> DS = ES = Zustandsblock (beim ersten Mal anlegen)
ensure_state:
 cld
 cmp word [V_SEG],0
 jne .have
 push bx
 push cx
 push dx
 push bp
 mov ax,STATE_SIZE
 mov cl,0x50
 mov ch,0x60
 KCALL 0                         ; MemAlloc, gesperrt
 mov [V_SEG],ax
 mov [V_HAN],bx
 mov dx,ds
 mov es,ax
 xor di,di
 mov cx,STATE_SIZE/2
 xor ax,ax
 rep stosw
 mov ds,[V_SEG]
 mov [S_DG],dx
 call init_calc
 mov ds,[S_DG]
 pop bp
 pop dx
 pop cx
 pop bx
.have:
 mov ax,ds
 push ax
 mov ax,[V_SEG]
 mov ds,ax
 mov es,ax
 pop ax
 mov [S_DG],ax
 cld
 ret

init_calc:
 mov byte [S_DEG],1
 mov byte [S_RGB],1              ; Echtfarben
 mov byte [S_MODE],0
 mov byte [S_PRESS],0xff
 mov byte [S_UF],2              ; Meter
 mov byte [S_UT],5              ; Fuß
 ; Zufallsstart aus dem BIOS-Zeitzähler
 push ds
 xor ax,ax
 mov ds,ax
 mov ax,[0x46c]
 mov dx,[0x46e]
 pop ds
 or ax,0x5a5a
 mov [V_SEED],ax
 mov [V_SEED+2],dx
 ret

; Fenster-Flag aus dgroup lesen: ZF=1 wenn kein Fenster
win_open:
 push ds
 mov ds,[S_DG]
 cmp word [V_WIN],0
 pop ds
 ret
set_win:
 push ds
 mov ds,[S_DG]
 mov word [V_WIN],1
 pop ds
 ret

vis_draw:
 VIS_ENTER
 call set_win
 mov [S_GS],bp
 mov di,bp
 call xf_setup
 call size_check
 call paint_all
 jmp vis_ret

vis_exposed:
 VIS_ENTER
 call set_win
 mov ax,0x0049
 jmp vis_super

; ------------------------------------------------------------ Menüs
menu_std:
 VIS_ENTER
 mov al,0
 jmp set_mode
menu_sci:
 VIS_ENTER
 mov al,1
 jmp set_mode
menu_conv:
 VIS_ENTER
 mov al,2
set_mode:
 mov [S_MODE],al
 ; laufende Eingabe auf die neue Stellenzahl kürzen
 call finalize
 call redraw_full
 jmp vis_ret
menu_copy:
 VIS_ENTER
 call copy_display
 jmp vis_ret
menu_clear:
 VIS_ENTER
 call clear_all
 call redraw_full
 jmp vis_ret
menu_col16:
 VIS_ENTER
 mov byte [S_RGB],0
 call redraw_full
 jmp vis_ret
menu_rgb:
 VIS_ENTER
 mov byte [S_RGB],1
 call redraw_full
 jmp vis_ret

; 0C18h: nach einer Größenänderung das ganze Feld neu zeichnen (vis_draw
; zeichnet nur den freigelegten Teil, der Rest hätte den alten Maßstab)
size_redraw:
 VIS_ENTER
 call redraw_full
 jmp vis_ret

; ------------------------------------------------------------ Tastatur
; CL = Zeichen, CH = Zeichensatz (FFh Steuertasten), DL = Flags (Bit 0 Loslassen)
vis_kbd_char:
 VIS_ENTER
 test dl,0x81
 jnz .pass
 cmp ch,0xff
 je .ctrl
 mov al,cl
 cmp al,13
 je .eq
 cmp al,27
 je .ac
 cmp al,8
 je .bs
 cmp al,'0'
 jb .sym
 cmp al,'9'
 ja .sym
 sub al,'0'
 jmp .key
.sym:
 mov si,kbd_map
.find:
 mov ah,[cs:si]
 or ah,ah
 jz .scan
 cmp ah,al
 je .found
 add si,2
 jmp .find
.found:
 mov al,[cs:si+1]
 jmp .key
.ctrl:
 mov al,cl
 cmp al,0xb0
 jb .c1
 cmp al,0xb9
 ja .c1
 sub al,0xb0
 jmp .key
.c1:
 mov si,ctrl_map
 jmp .find
.eq:
 mov al,K_EQ
 jmp .key
.ac:
 mov al,K_AC
 jmp .key
.bs:
 mov al,K_BS
.key:
 call press_key
 mov ax,0x8000
 jmp vis_ret
.scan:
 ; Ziffernblock über den Scancode (BP oben), unabhängig von NumLock.
 ; Erweiterte Tasten (DL Bit 4: Pfeile, Pos1, Ende … neben dem Block)
 ; zählen nicht, außer Enter und geteilt des Ziffernblocks.
 mov ax,[S_EBP]
 mov al,ah
 test byte [S_EDX],0x10
 jz .sk
 cmp al,0x35
 je .sk
 cmp al,0x1c
 jne .pass
.sk:
 mov si,scan_map
.sf:
 mov ah,[cs:si]
 or ah,ah
 jz .pass
 cmp ah,al
 je .found
 add si,2
 jmp .sf
.pass:
 mov ax,0x007b
 jmp vis_super

; ------------------------------------------------------------ Maus
vis_start_select:
 VIS_ENTER
 call mouse_to_canvas
 call layout_ptr                 ; CS:SI = Tabelle
 mov cl,[cs:si]
 xor ch,ch
 inc si
.l:
 mov ax,[S_ECX]
 sub ax,[cs:si]
 jb .n
 mov bl,[cs:si+4]
 xor bh,bh
 cmp ax,bx
 jae .n
 mov ax,[S_EDX]
 sub ax,[cs:si+2]
 jb .n
 mov bl,[cs:si+5]
 cmp ax,bx
 jae .n
 mov al,[cs:si+6]
 call press_key
 jmp .done
.n:
 add si,8
 loop .l
 ; Verlauf (Standard): Eintrag zurückholen
 cmp byte [S_MODE],0
 jne .done
 mov ax,[S_ECX]
 cmp ax,8
 jb .done
 cmp ax,228
 jae .done
 mov ax,[S_EDX]
 sub ax,76
 jb .done
 mov bl,28
 div bl
 xor ah,ah
 cmp al,[S_HN]
 jae .done
 mov bl,12
 mul bl
 add ax,HIST
 mov si,ax
 mov bx,X
 call fcopy
 mov byte [S_ENT],0
 mov byte [S_AOP],0
 mov byte [S_EST],0
 call redraw_dyn
.done:
 mov ax,0x8000
 jmp vis_ret

; CS:SI = aktuelle Tastentabelle
layout_ptr:
 mov si,lay_std
 cmp byte [S_MODE],1
 jne .c
 mov si,lay_sci
 ret
.c:
 cmp byte [S_MODE],2
 jne .d
 mov si,lay_conv
.d:
 ret

; Taste AL: kurz gedrückt zeigen, ausführen, neu zeichnen
press_key:
 push ax
 mov [S_PRESS],al
 call find_key
 jc .nofb
 call win_open
 jz .nofb
 call begin_direct
 jc .nofb
 call draw_key
 call end_direct
 mov ax,4
 KCALL 184                       ; TimerSleep
.nofb:
 mov byte [S_PRESS],0xff
 pop ax
 call do_key
 ret

; AL = Code -> CS:SI = Tasteneintrag (CF=1 nicht vorhanden)
find_key:
 push cx
 push ax
 call layout_ptr
 mov cl,[cs:si]
 xor ch,ch
 inc si
 pop ax
.l:
 cmp [cs:si+6],al
 je .f
 add si,8
 loop .l
 pop cx
 stc
 ret
.f:
 pop cx
 clc
 ret

; ============================================================ Rechenlogik
; Tasten-Sprungtabelle
key_tab:
 dw k_digit,k_digit,k_digit,k_digit,k_digit,k_digit,k_digit,k_digit,k_digit,k_digit
 dw k_comma,k_add,k_sub,k_mul,k_div,k_eq,k_ac,k_neg,k_pct,k_lp,k_rp
 dw k_mc,k_mp,k_mm,k_mr,k_2nd,k_x2,k_x3,k_xy,k_ex,k_10x,k_inv,k_sqrt,k_cbrt
 dw k_yroot,k_ln,k_log,k_fact,k_sin,k_cos,k_tan,k_e,k_ee,k_rad,k_sinh,k_cosh
 dw k_tanh,k_pi,k_rand,k_bs,k_catp,k_catn,k_fromp,k_fromn,k_top,k_ton,k_swap

do_key:
 cmp al,K_COUNT
 jb .ok
 ret
.ok:
 xor [V_SEED],al
 mov byte [S_ERR],0
 cmp byte [S_EST],0
 je .run
 ; Nach einem Fehler: AC löscht, Rechenzeichen werden ignoriert,
 ; alles andere beginnt neu.
 cmp al,K_AC
 je .run
 cmp al,K_RAD
 je .run
 cmp al,K_2ND
 je .run
 cmp al,K_ADD
 jb .clr
 cmp al,K_EQ
 jbe .ign
 cmp al,K_PCT
 je .ign
 cmp al,K_XY
 je .ign
.clr:
 push ax
 call clear_all
 pop ax
.run:
 mov [S_TMP4],al
 mov bl,al
 xor bh,bh
 shl bx,1
 call [cs:key_tab+bx]
 cmp byte [S_ERR],0
 je .noerr
 call clear_stacks
 mov byte [S_EST],1
 mov byte [S_ENT],0
 mov byte [S_PEND],0
 mov bx,X
 call fzero
.noerr:
 call redraw_dyn
 ret
.ign:
 ret

clear_stacks:
 xor ax,ax
 mov [S_NSP],ax
 mov [S_OSP],ax
 mov [S_AOP],al
 mov [S_PEND],al
 ret

clear_all:
 call clear_stacks
 xor ax,ax
 mov [S_ENT],al
 mov [S_EST],al
 mov [S_LOP],al
 mov [S_IBL],al
 mov bx,X
 call fzero
 ret

; höchstens so viele Ziffern
max_digits:
 mov al,9
 cmp byte [S_MODE],1
 jne .d
 mov al,16
.d:
 ret
; angezeigte Stellen
disp_digits:
 mov cx,9
 cmp byte [S_MODE],1
 jne .d
 mov cx,14
.d:
 ret

; Eingabe in X übernehmen
finalize:
 cmp byte [S_ENT],0
 je .d
 mov si,IB
 mov cl,[S_IBL]
 xor ch,ch
 mov bx,X
 call atof
 mov byte [S_ENT],0
.d:
 ret

; Eingabe beginnen, falls noch keine läuft
begin_entry:
 cmp byte [S_ENT],0
 jne .d
 mov byte [S_ENT],1
 mov byte [S_IBL],0
.d:
 mov byte [S_AOP],0
 mov byte [S_PEND],0
 ret

; AL = Zeichen anhängen
ib_add:
 mov bl,[S_IBL]
 cmp bl,30
 jae .d
 xor bh,bh
 mov [IB+bx],al
 inc byte [S_IBL]
.d:
 ret

; ZF=1, wenn AL in der Eingabe vorkommt
ib_has:
 push cx
 push di
 mov di,IB
 mov cl,[S_IBL]
 xor ch,ch
 jcxz .no
 repne scasb
 jne .no
 pop di
 pop cx
 cmp al,al
 ret
.no:
 pop di
 pop cx
 or sp,sp
 ret

; CX = Ziffern der Mantisse (vor 'e'), DX = Ziffern im Exponenten
ib_count:
 xor cx,cx
 xor dx,dx
 mov si,IB
 mov bl,[S_IBL]
 xor bh,bh
 xor ah,ah                       ; 1 = hinter 'e'
.l:
 or bx,bx
 jz .d
 lodsb
 dec bx
 cmp al,'e'
 jne .n
 mov ah,1
 jmp .l
.n:
 cmp al,'0'
 jb .l
 cmp al,'9'
 ja .l
 or ah,ah
 jz .m
 inc dx
 jmp .l
.m:
 inc cx
 jmp .l
.d:
 ret

k_digit:
 mov al,[S_TMP4]
 add al,'0'
 push ax
 call begin_entry
 call ib_count
 pop ax
 push ax
 mov al,'e'
 call ib_has
 pop ax
 jne .mant
 cmp dx,3
 jae .d
 jmp ib_add
.mant:
 push ax
 call max_digits
 xor ah,ah
 cmp cx,ax
 pop ax
 jae .d
 ; führende Null ersetzen ("0" oder "-0")
 mov bl,[S_IBL]
 xor bh,bh
 or bx,bx
 jz .add
 cmp byte [IB+bx-1],'0'
 jne .add
 cmp bx,1
 je .rep
 cmp bx,2
 jne .add
 cmp byte [IB],'-'
 jne .add
.rep:
 dec byte [S_IBL]
.add:
 jmp ib_add
.d:
 ret

k_comma:
 call begin_entry
 mov al,','
 call ib_has
 je .d
 mov al,'e'
 call ib_has
 je .d
 cmp byte [S_IBL],0
 je .z
 mov bl,[S_IBL]
 xor bh,bh
 cmp byte [IB+bx-1],'-'
 jne .c
.z:
 mov al,'0'
 call ib_add
.c:
 mov al,','
 jmp ib_add
.d:
 ret

k_ee:
 cmp byte [S_ENT],0
 jne .in
 ; aktuellen Wert nicht übernehmbar: mit 1 beginnen
 call begin_entry
 mov al,'1'
 call ib_add
.in:
 mov byte [S_AOP],0
 mov al,'e'
 call ib_has
 je .d
 jmp ib_add
.d:
 ret

k_bs:
 cmp byte [S_ENT],0
 je .d
 cmp byte [S_IBL],0
 je .d
 dec byte [S_IBL]
 cmp byte [S_IBL],0
 je .z
 cmp byte [S_IBL],1
 jne .d
 cmp byte [IB],'-'
 jne .d
.z:
 mov byte [S_IBL],0
 mov al,'0'
 call ib_add
.d:
 ret

k_neg:
 cmp byte [S_ENT],0
 jne .in
 cmp byte [S_AOP],0
 je .val
 ; nach einem Rechenzeichen beginnt "-0"
 call begin_entry
 mov al,'-'
 call ib_add
 mov al,'0'
 jmp ib_add
.val:
 mov si,X
 mov bx,X
 jmp fneg
.in:
 ; Vorzeichen des Exponenten oder der Mantisse umschalten
 mov al,'e'
 call ib_find
 jc .mant
 inc bx
 mov si,bx
 cmp bl,[S_IBL]
 jae .einsert
 cmp byte [IB+bx],'-'
 jne .einsert
 jmp ib_delete
.einsert:
 mov al,'-'
 jmp ib_insert
.mant:
 xor si,si
 cmp byte [IB],'-'
 jne .ins
 jmp ib_delete
.ins:
 mov al,'-'
 jmp ib_insert

; BX = Position von AL in der Eingabe (CF=1 nicht gefunden)
ib_find:
 xor bx,bx
.l:
 cmp bl,[S_IBL]
 jae .no
 cmp [IB+bx],al
 je .y
 inc bx
 jmp .l
.y:
 clc
 ret
.no:
 stc
 ret

; Zeichen an Position SI löschen
ib_delete:
 mov bl,[S_IBL]
 xor bh,bh
 mov cx,bx
 sub cx,si
 dec cx
 jle .z
 lea di,[IB+si]
 push si
 lea si,[di+1]
 rep movsb
 pop si
.z:
 dec byte [S_IBL]
 ret
; Zeichen AL an Position SI einfügen
ib_insert:
 mov bl,[S_IBL]
 xor bh,bh
 cmp bx,30
 jae .d
 mov cx,bx
 sub cx,si
 jcxz .put
 lea di,[IB+bx]
 lea si,[di-1]
 std
 rep movsb
 cld
 mov [di],al
 inc byte [S_IBL]
 ret
.put:
 mov [IB+bx],al
 inc byte [S_IBL]
.d:
 ret

k_ac:
 cmp byte [S_ENT],0
 je .all
 ; C: nur die laufende Eingabe löschen
 mov byte [S_ENT],0
 mov bx,X
 call fzero
 ret
.all:
 jmp clear_all

; X auf den Zahlenstapel
push_x:
 mov bx,[S_NSP]
 cmp bx,NS_MAX
 jb .ok
 mov byte [S_ERR],1
 ret
.ok:
 mov ax,12
 mul bx
 add ax,NS
 mov bx,ax
 mov si,X
 call fcopy
 inc word [S_NSP]
 ret

; oberstes Element -> X und entfernen
pop_x:
 cmp word [S_NSP],0
 je .d
 dec word [S_NSP]
 call ns_top_ptr_raw
 mov bx,X
 call fcopy
.d:
 ret
; SI = Zeiger auf Element Nr. [S_NSP] (nach dem Herabzählen)
ns_top_ptr_raw:
 mov ax,12
 mul word [S_NSP]
 add ax,NS
 mov si,ax
 ret
; SI = oberstes Element
ns_top:
 mov ax,[S_NSP]
 dec ax
 mov bx,12
 mul bx
 add ax,NS
 mov si,ax
 ret

; Vorrang eines Operators AL -> AH
prec:
 mov ah,1
 cmp al,3
 jb .d
 mov ah,2
 cmp al,5
 jb .d
 mov ah,3
.d:
 ret

; Rechenart AL anwenden: SI = a, DI = b, BX = Ergebnis
apply_op:
 cmp al,1
 jne .1
 jmp fadd
.1:
 cmp al,2
 jne .2
 jmp fsub
.2:
 cmp al,3
 jne .3
 jmp fmul
.3:
 cmp al,4
 jne .4
 jmp fdiv
.4:
 cmp al,5
 jne .5
 jmp fpow
.5:
 cmp al,6
 jne .6
 xchg si,di
 call fpow
 xchg si,di
 ret
.6:
 cmp al,7
 jne .7
 jmp froot
.7:
 jmp flogy

; oberste Rechnung ausführen: a op b -> a
reduce:
 cmp word [S_NSP],2
 jb .bad
 mov bx,[S_OSP]
 dec bx
 mov al,[OPS+bx]
 mov [S_OSP],bx
 push ax
 call ns_top                     ; SI = b
 pop ax
 mov di,si
 sub si,12                       ; SI = a
 mov bx,si
 call apply_op
 dec word [S_NSP]
 ret
.bad:
 mov byte [S_ERR],1
 ret

; Rechenzeichen AL (1..8), Tastencode in [S_TMP4]
binop:
 mov [S_TMP3],al
 cmp byte [S_AOP],0
 je .new
 mov bx,[S_OSP]
 or bx,bx
 jz .new
 cmp byte [OPS+bx-1],0x80
 je .new
 mov [OPS+bx-1],al
 jmp .pend
.new:
 call finalize
 call push_x
 cmp byte [S_ERR],0
 jne .d
.red:
 mov bx,[S_OSP]
 or bx,bx
 jz .push
 mov al,[OPS+bx-1]
 cmp al,0x80
 je .push
 call prec
 mov dh,ah                       ; Vorrang oben
 mov al,[S_TMP3]
 call prec                       ; AH = Vorrang neu
 cmp dh,ah
 ja .do
 jb .push
 cmp ah,3                        ; Potenzen rechtsassoziativ
 je .push
.do:
 call reduce
 cmp byte [S_ERR],0
 jne .d
 jmp .red
.push:
 mov bx,[S_OSP]
 cmp bx,OPS_MAX
 jb .pok
 mov byte [S_ERR],1
 ret
.pok:
 mov al,[S_TMP3]
 mov [OPS+bx],al
 inc word [S_OSP]
 call ns_top
 mov bx,X
 call fcopy
.pend:
 mov byte [S_AOP],1
 mov byte [S_ENT],0
 mov al,[S_TMP4]
 mov [S_PEND],al
.d:
 ret

k_add:
 mov al,1
 jmp binop
k_sub:
 mov al,2
 jmp binop
k_mul:
 mov al,3
 jmp binop
k_div:
 mov al,4
 jmp binop
k_xy:
 mov al,5
 jmp binop
k_yroot:
 mov al,7
 jmp binop

k_eq:
 call finalize
 cmp word [S_OSP],0
 jne .chain
 ; nochmals =: letzte Rechnung wiederholen
 mov al,[S_LOP]
 or al,al
 jz .done
 mov si,X
 mov di,LASTB
 mov bx,X
 call apply_op
 jmp .done
.chain:
 mov bx,[S_OSP]
 mov al,[OPS+bx-1]
 cmp al,0x80
 je .nolast
 mov [S_LOP],al
 mov si,X
 mov bx,LASTB
 call fcopy
.nolast:
 call push_x
.red:
 cmp byte [S_ERR],0
 jne .done
 mov bx,[S_OSP]
 or bx,bx
 jz .fin
 cmp byte [OPS+bx-1],0x80
 jne .r
 dec word [S_OSP]
 jmp .red
.r:
 call reduce
 jmp .red
.fin:
 call pop_x
 mov word [S_NSP],0
.done:
 mov byte [S_AOP],0
 mov byte [S_PEND],0
 cmp byte [S_ERR],0
 jne .d
 call add_history
.d:
 ret

add_history:
 ; Einträge nach unten schieben, neuester oben
 mov si,HIST+(HIST_MAX-1)*12-1
 mov di,HIST+HIST_MAX*12-1
 mov cx,(HIST_MAX-1)*12
 std
 rep movsb
 cld
 mov si,X
 mov bx,HIST
 call fcopy
 cmp byte [S_HN],HIST_MAX
 jae .d
 inc byte [S_HN]
.d:
 ret

k_lp:
 mov bx,[S_OSP]
 cmp bx,OPS_MAX
 jae .d
 mov byte [OPS+bx],0x80
 inc word [S_OSP]
 mov byte [S_ENT],0
 mov byte [S_AOP],0
 mov byte [S_PEND],0
 mov bx,X
 call fzero
.d:
 ret

k_rp:
 ; gibt es eine offene Klammer?
 mov bx,[S_OSP]
.f:
 or bx,bx
 jz .d
 cmp byte [OPS+bx-1],0x80
 je .go
 dec bx
 jmp .f
.go:
 call finalize
 call push_x
.red:
 cmp byte [S_ERR],0
 jne .d
 mov bx,[S_OSP]
 cmp byte [OPS+bx-1],0x80
 je .close
 call reduce
 jmp .red
.close:
 dec word [S_OSP]
 call pop_x
 mov byte [S_AOP],0
 mov byte [S_PEND],0
.d:
 ret

k_pct:
 call finalize
 mov bx,[S_OSP]
 or bx,bx
 jz .plain
 mov al,[OPS+bx-1]
 cmp al,2
 ja .plain
 cmp word [S_NSP],0
 je .plain
 ; a + x% = a + a*x/100
 call ns_top
 mov di,X
 mov bx,X
 call fmul
.plain:
 FC c_100,TX1
 F2 fdiv,X,TX1,X
 mov byte [S_AOP],0
 mov byte [S_PEND],0
 ret

; einstellige Funktion BP auf X anwenden
unary:
 call finalize
 mov si,X
 mov bx,X
 call bp
 mov byte [S_AOP],0
 mov byte [S_PEND],0
 ret
%macro UNARY 1
 mov bp,%1
 jmp unary
%endmacro
%macro UNARY2 2                  ; ohne / mit 2nd
 mov bp,%1
 cmp byte [S_2ND],0
 je unary
 mov bp,%2
 jmp unary
%endmacro

k_x2:
 UNARY f_sq
k_x3:
 UNARY f_cube
k_inv:
 UNARY f_inv
k_sqrt:
 UNARY fsqrt
k_cbrt:
 UNARY f_cbrt
k_fact:
 UNARY ffact
k_10x:
 UNARY2 f_10x,f_2x
k_log:
 UNARY2 flog10,flog2
k_sin:
 UNARY2 fsin,fasin
k_cos:
 UNARY2 fcos,facos
k_tan:
 UNARY2 ftan,fatan
k_sinh:
 UNARY2 fsinh,fasinh
k_cosh:
 UNARY2 fcosh,facosh
k_tanh:
 UNARY2 ftanh,fatanh
k_ex:
 cmp byte [S_2ND],0
 jne .yx
 UNARY fexp
.yx:
 mov al,6
 jmp binop
k_ln:
 cmp byte [S_2ND],0
 jne .ly
 UNARY fln
.ly:
 mov al,8
 jmp binop

f_sq:
 mov di,si
 jmp fmul
f_cube:
 push di
 mov di,si
 push bx
 mov bx,TX1
 call fmul
 pop bx
 mov di,TX1
 call fmul
 pop di
 ret
f_inv:
 push si
 push di
 mov di,si
 push bx
 mov si,c_one
 mov bx,TX1
 call cload
 pop bx
 mov si,TX1
 call fdiv
 pop di
 pop si
 ret
f_cbrt:
 push di
 push si
 push bx
 mov si,c_3
 mov bx,TX1
 call cload
 pop bx
 pop si
 mov di,TX1
 call froot
 pop di
 ret
f_10x:
 push si
 mov si,c_ten
 jmp f_basex
f_2x:
 push si
 mov si,c_two
f_basex:
 push di
 push bx
 mov bx,TX1
 call cload
 pop bx
 pop di
 pop si
 push di
 mov di,si
 mov si,TX1
 call fpow
 mov si,di
 pop di
 ret

; Konstanten
load_x:
 mov bx,X
 call cload
 mov byte [S_ENT],0
 mov byte [S_AOP],0
 mov byte [S_PEND],0
 ret
k_pi:
 mov si,c_pi
 jmp load_x
k_e:
 mov si,c_e
 jmp load_x
k_rand:
 mov bx,X
 call frand
 mov byte [S_ENT],0
 mov byte [S_AOP],0
 mov byte [S_PEND],0
 ret

; Speicher
k_mc:
 mov bx,MEM
 jmp fzero
k_mp:
 call finalize
 F2 fadd,MEM,X,MEM
 ret
k_mm:
 call finalize
 F2 fsub,MEM,X,MEM
 ret
k_mr:
 mov si,MEM
 mov bx,X
 call fcopy
 mov byte [S_ENT],0
 mov byte [S_AOP],0
 mov byte [S_PEND],0
 ret

k_2nd:
 xor byte [S_2ND],1
 jmp redraw_full
k_rad:
 xor byte [S_DEG],1
 jmp redraw_full

; ------------------------------------------------------------ Umrechnen
; CS:SI = Kategorieeintrag
cat_ptr:
 mov al,[S_CAT]
 xor ah,ah
 mov si,ax
 shl si,1
 shl si,1
 add si,ax
 add si,ax                       ; *6
 add si,cat_table
 ret
k_catp:
 dec byte [S_CAT]
 jns .ok
 mov byte [S_CAT],cat_count-1
.ok:
 jmp cat_reset
k_catn:
 inc byte [S_CAT]
 cmp byte [S_CAT],cat_count
 jb cat_reset
 mov byte [S_CAT],0
cat_reset:
 mov byte [S_UF],0
 mov byte [S_UT],1
 ret
; AL-Feld (S_UF/S_UT) in BX um DL (+1/-1) drehen
unit_step:
 call cat_ptr
 mov cl,[cs:si+4]                ; Anzahl
 mov al,[bx]
 add al,dl
 cmp al,0xff
 jne .h
 mov al,cl
 dec al
.h:
 cmp al,cl
 jb .s
 xor al,al
.s:
 mov [bx],al
 ret
k_fromp:
 mov bx,S_UF
 mov dl,-1
 jmp unit_step
k_fromn:
 mov bx,S_UF
 mov dl,1
 jmp unit_step
k_top:
 mov bx,S_UT
 mov dl,-1
 jmp unit_step
k_ton:
 mov bx,S_UT
 mov dl,1
 jmp unit_step
k_swap:
 call finalize
 call conv_calc
 mov si,CONVR
 mov bx,X
 call fcopy
 mov al,[S_UF]
 xchg al,[S_UT]
 mov [S_UF],al
 mov byte [S_AOP],0
 mov byte [S_PEND],0
 ret

; aktuellen Wert (auch während der Eingabe) -> TX3
cur_value:
 cmp byte [S_ENT],0
 je .x
 mov si,IB
 mov cl,[S_IBL]
 xor ch,ch
 mov bx,TX3
 jmp atof
.x:
 mov si,X
 mov bx,TX3
 jmp fcopy

; TX3 umrechnen -> CONVR
conv_calc:
 call cur_value
 call cat_ptr
 mov ax,[cs:si+2]                ; erste Einheit
 mov [S_TMP],ax
 cmp byte [cs:si+5],0
 jne .temp
 mov al,[S_UF]
 call unit_factor                ; TX1 = Faktor von
 F2 fmul,TX3,TX1,TX3
 mov al,[S_UT]
 call unit_factor
 F2 fdiv,TX3,TX1,CONVR
 ret
.temp:
 ; nach Kelvin
 mov al,[S_UF]
 or al,al
 jnz .f
 FC c_273,TX1
 F2 fadd,TX3,TX1,TX3
 jmp .k
.f:
 cmp al,1
 jne .k
 FC c_459,TX1
 F2 fadd,TX3,TX1,TX3
 FC c_1p8,TX1
 F2 fdiv,TX3,TX1,TX3
.k:
 mov al,[S_UT]
 or al,al
 jnz .tf
 FC c_273,TX1
 F2 fsub,TX3,TX1,CONVR
 ret
.tf:
 cmp al,1
 jne .tk
 FC c_1p8,TX1
 F2 fmul,TX3,TX1,TX3
 FC c_459,TX1
 F2 fsub,TX3,TX1,CONVR
 ret
.tk:
 FCPY TX3,CONVR
 ret

; AL = Einheit in der Kategorie -> TX1 = Faktor; CS:SI Name in [S_TMP2]
unit_factor:
 xor ah,ah
 add ax,[S_TMP]
 push ax
 mov bx,12
 mul bx
 add ax,unit_factors
 mov si,ax
 mov bx,TX1
 call cload
 pop ax
 ret

; AL = Einheit -> CS:SI = Name
unit_name:
 push ax
 call cat_ptr
 pop ax
 xor ah,ah
 add ax,[cs:si+2]
 mov si,ax
 shl si,1
 mov si,[cs:unit_names+si]
 ret

; Inhalt der Zwischenablage: angezeigter Text
copy_display:
 call make_display
 mov si,DSTR
 mov cx,[S_TMP2]
 mov dx,clip_name
 call g1_clip_text
 ret

; ============================================================ Zeichnen
%define KX   0x600
%define KY   0x602
%define KW   0x604
%define KH   0x606
%define KC   0x608
%define KS   0x60A
%define KBG  0x60C
%define KFG  0x60E
%define LX   0x610             ; Textlage
%define LY   0x612
%define LSZ  0x614             ; Grundgröße
%define LPASS 0x616            ; 0 messen, 1 zeichnen
%define LW   0x618             ; gemessene Breite
%define LCX  0x61A
%define LCY  0x61C
%define RSZ  0x61E             ; Größe des Laufs
%define RYO  0x620             ; Höhenversatz des Laufs
%define DH   0x622             ; Höhe der Anzeige
%define GA   0x624             ; Hilfswerte für Linien
%define GB   0x626
%define GC   0x628
%define GD   0x62A
%define GT   0x62C
%define GN   0x62E
; Skalierung auf die Fenstergröße (xf_setup): das 420x280-Feld so groß wie
; möglich, unverzerrt und mittig. Faktor als WWFixed (Ganzzahl XS_HI,
; Nachkomma XS_LO), XTX/XTY = Lage der Feldecke im Dokument.
%define XS_LO 0x680
%define XS_HI 0x682
%define XTX  0x684
%define XTY  0x686
%define XVW  0x688             ; Fenstergröße in Bildpunkten
%define XVH  0x68A
%define XS4  0x68C             ; Faktor * 4096 (für die Mausumrechnung)
%define PX0  0x68E             ; Taste in Bildpunkten (pill_dev)
%define PY0  0x690
%define PX1  0x692
%define PH   0x694
%define PJ   0x696
%define PIN  0x698             ; Einzug der Zeile
%define PRS  0x69A             ; Beginn des Laufs gleicher Einzüge
%define PRI  0x69C
%define XLW  0x69E             ; Fenstergröße beim letzten Zeichnen
%define XLH  0x6A0

begin_direct:
 call win_open
 jz .no
 push ds
 push si
 push bp
 mov ds,[S_DG]
 mov bx,VIS_RES
 KCALL 150
 mov si,VIS_CHUNK
 mov ax,0x2063
 mov di,0x8080
 KCALL 169
 mov di,bp
 pop bp
 pop si
 pop ds
 mov [S_GS],di
 or di,di
 jz .no
 call xf_setup
 clc
 ret
.no:
 stc
 ret

end_direct:
 push di
 mov di,[S_GS]
 KCALL 212
 pop di
 ret

redraw_full:
 call begin_direct
 jc .d
 call paint_all
 call end_direct
.d:
 ret

redraw_dyn:
 call begin_direct
 jc .d
 call paint_display
 call paint_dyn_keys
 call paint_panel
 call end_direct
.d:
 ret

paint_all:
 ; Fläche rings um das Rechnerfeld in Fenstergrau (das Feld steht mittig,
 ; das Fenster kann breiter oder höher sein)
 mov al,CL_FRAME
 call g_area
 mov ax,-1000
 mov bx,-1000
 mov cx,CANVAS_W+1000
 xor dx,dx
 call g_rect                     ; oben
 mov bx,CANVAS_H
 mov dx,CANVAS_H+1000
 call g_rect                     ; unten
 xor bx,bx
 mov cx,0
 mov dx,CANVAS_H
 call g_rect                     ; links
 mov ax,CANVAS_W
 mov cx,CANVAS_W+1000
 call g_rect                     ; rechts
 mov al,CL_BG
 call g_area
 xor ax,ax
 xor bx,bx
 mov cx,CANVAS_W
 mov dx,CANVAS_H
 call g_rect
 call paint_display
 call paint_keys
 jmp paint_panel

paint_panel:
 cmp byte [S_MODE],0
 jne .c
 jmp paint_history
.c:
 cmp byte [S_MODE],2
 jne .d
 jmp paint_conv
.d:
 ret

; ------------------------------------------------------------ Grafik
; logische Farbe AL -> Fläche / Text
g_area:
 push ax
 push bx
 push di
 call color_regs
 mov di,[S_GS]
 KCALL 355
 pop di
 pop bx
 pop ax
 ret
g_textcol:
 push ax
 push bx
 push di
 call color_regs
 mov di,[S_GS]
 KCALL 359
 pop di
 pop bx
 pop ax
 ret
; AL logisch -> AX/BX wie GrSetAreaColor
color_regs:
 xor ah,ah
 mov bx,ax
 shl bx,1
 shl bx,1
 add bx,col_tab
 cmp byte [S_RGB],0
 jne .rgb
 mov al,[cs:bx]
 xor ah,ah
 ret
.rgb:
 mov al,[cs:bx+1]
 mov ah,0x80
 push ax
 mov ax,[cs:bx+2]
 mov bx,ax
 pop ax
 ret

; Rechteck AX,BX - CX,DX füllen
g_rect:
 push ax
 push bx
 push cx
 push dx
 push si
 push di
 push bp
 mov di,[S_GS]
 KCALL 336
 pop bp
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 pop ax
 ret

; Schrift Sans, Größe DX
g_font:
 push ax
 push bx
 push cx
 push dx
 push si
 push di
 push bp
 mov cx,FONT_SANS
 xor ah,ah
 mov di,[S_GS]
 KCALL 366
 pop bp
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 pop ax
 ret

; Text DS:SI, Länge CX an AX,BX
g_text:
 push ax
 push bx
 push cx
 push dx
 push si
 push di
 push bp
 jcxz .d
 mov di,[S_GS]
 KCALL 330
.d:
 pop bp
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 pop ax
 ret

; Breite von DS:SI (CX Zeichen) bei Größe DX -> AX
measure_ds:
 push bx
 push cx
 push dx
 push si
 push di
 mov di,dx
 xor bx,bx                       ; Summe BX:BP? -> wir nutzen DX:AX
 push bp
 xor bp,bp
 xor dx,dx
 jcxz .d
.l:
 lodsb
 cmp al,0x20
 jb .n
 push dx
 sub al,0x20
 xor ah,ah
 mov bx,ax
 mov al,[cs:fw_table+bx]
 mul di
 pop dx
 add bp,ax
 adc dx,0
.n:
 loop .l
.d:
 mov ax,bp
 mov bx,250
 cmp dx,bx
 jae .big
 div bx
 jmp .o
.big:
 mov ax,0x7fff
.o:
 pop bp
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; Füllfarbe gesetzt; abgerundete Fläche KX,KY,KW,KH
pill:
 cmp word [XS_HI],1              ; Faktor genau 1: fertige Tabellen
 jne pill_dev
 cmp word [XS_LO],0
 jne pill_dev
 mov si,pill_r19
 mov cx,19
 cmp word [KH],38
 je .t
 mov si,pill_r15
 mov cx,15
 cmp word [KH],30
 je .t
 mov si,pill_r12
 mov cx,12
.t:
 mov [GT],cx                     ; Radius
 mov cl,[cs:si]
 xor ch,ch
 inc si
.l:
 push cx
 mov al,[cs:si]                  ; dy
 xor ah,ah
 add ax,[KY]
 mov bx,ax                       ; oben
 mov dl,[cs:si+1]
 xor dh,dh
 add dx,bx                       ; unten
 mov cl,[cs:si+2]
 xor ch,ch                       ; halbe Breite
 mov ax,[KX]
 add ax,[GT]
 sub ax,cx                       ; links
 push ax
 mov ax,[KX]
 add ax,[KW]
 sub ax,[GT]
 add ax,cx
 mov cx,ax                       ; rechts
 pop ax
 call g_rect
 add si,3
 pop cx
 loop .l
 ret

; ------------------------------------------------------------ Skalierung
; DI = GState (ohne eigene Transformation). Fenstergröße holen, Faktor und
; Lage des Felds berechnen und den GState darauf einstellen.
xf_setup:
 push di
 KCALL 440                       ; GrGetWinBounds -> AX,BX - CX,DX
 pop di
 mov [XTX],ax                    ; vorerst Fensterecke
 mov [XTY],bx
 sub cx,ax
 inc cx
 sub dx,bx
 inc dx
 mov [XVW],cx
 mov [XVH],dx
 ; sx = XVW / 420, sy = XVH / 280 als WWFixed
 mov ax,cx
 mov bx,CANVAS_W
 call wwdiv                      ; -> DX.AX
 push dx
 push ax
 mov ax,[XVH]
 mov bx,CANVAS_H
 call wwdiv
 pop cx                          ; sx: BX.CX
 pop bx
 cmp dx,bx                       ; kleineren nehmen
 jb .sy
 ja .sx
 cmp ax,cx
 jbe .sy
.sx:
 mov dx,bx
 mov ax,cx
.sy:
 or dx,dx                        ; nie kleiner als 1/2
 jnz .ok
 cmp ax,0x8000
 jae .ok
 mov ax,0x8000
.ok:
 cmp dx,15                       ; und unter 16
 jbe .ok2
 mov dx,15
.ok2:
 mov [XS_HI],dx
 mov [XS_LO],ax
 ; Faktor * 4096 für die Rückrechnung der Maus
 mov cl,12
 shl dx,cl
 mov cl,4
 shr ax,cl
 or dx,ax
 mov [XS4],dx
 ; mittig: Rand = (Fenster - Feld * Faktor) / 2
 mov ax,CANVAS_W
 call xf_scale
 mov cx,[XVW]
 sub cx,ax
 jns .x1
 xor cx,cx
.x1:
 shr cx,1
 add [XTX],cx
 mov ax,CANVAS_H
 call xf_scale
 mov cx,[XVH]
 sub cx,ax
 jns .y1
 xor cx,cx
.y1:
 shr cx,1
 add [XTY],cx
 jmp xf_apply

; Fenstergröße seit dem letzten Zeichnen geändert? Dann 0C18h an uns
; selbst in die Warteschlange (ganzes Feld neu zeichnen).
size_check:
 mov ax,[XVW]
 mov bx,[XVH]
 cmp ax,[XLW]
 jne .ch
 cmp bx,[XLH]
 je .r
.ch:
 xchg ax,[XLW]
 xchg bx,[XLH]
 or ax,ax                        ; erstes Zeichnen: nichts zu tun
 jz .r
 push si
 push di
 push bp
 push ds
 mov ds,[S_DG]
 mov bx,VIS_RES
 KCALL 150                       ; GeodeGetResourceHandle
 mov si,VIS_CHUNK
 mov ax,0x0c18
 mov di,0x4000                   ; MF_FORCE_QUEUE
 KCALL 169                       ; ObjMessage
 pop ds
 pop bp
 pop di
 pop si
.r:
 ret

; DI = GState: Transformation neu setzen (Feldecke, Faktor)
xf_apply:
 push di
 KCALL 313                       ; GrSetNullTransform
 pop di
 call xf_move
 push di
 mov dx,[XS_HI]
 mov cx,[XS_LO]
 mov bx,dx
 mov ax,cx
 KCALL 309                       ; GrApplyScale
 pop di
 ret

; DI = GState: nur Verschiebung auf die Feldecke (Bildpunkte)
xf_move:
 push di
 mov dx,[XTX]
 xor cx,cx
 mov bx,[XTY]
 xor ax,ax
 KCALL 310                       ; GrApplyTranslation
 pop di
 ret

; AX / BX (AX < 32768) -> DX.AX als WWFixed
wwdiv:
 xor dx,dx
 div bx                          ; AX Ganzzahl, DX Rest
 push ax
 xor ax,ax
 div bx                          ; Nachkomma
 pop dx
 ret

; AX (Feldmaß, >= 0) * Faktor -> AX Bildpunkte (gerundet)
xf_scale:
 push bx
 push cx
 push dx
 mov bx,ax
 mul word [XS_LO]                ; DX:AX = v * Nachkomma
 add ax,0x8000
 adc dx,0
 mov cx,dx
 mov ax,bx
 mul word [XS_HI]
 add ax,cx
 pop dx
 pop cx
 pop bx
 ret

; Mausposition S_ECX/S_EDX (Dokument) -> Feldkoordinaten
mouse_to_canvas:
 mov ax,[S_ECX]
 sub ax,[XTX]
 call xf_unscale
 mov [S_ECX],ax
 mov ax,[S_EDX]
 sub ax,[XTY]
 call xf_unscale
 mov [S_EDX],ax
 ret

; AX (vorzeichenbehaftet, Bildpunkte) / Faktor -> AX; links/oberhalb
; des Felds 0FFFFh (trifft keine Taste)
xf_unscale:
 or ax,ax
 js .neg
 mov bx,4096
 mul bx                          ; DX:AX = v * 4096
 mov bx,[XS4]
 or bx,bx
 jz .neg
 cmp dx,bx                       ; Überlauf vermeiden
 jae .neg
 div bx
 ret
.neg:
 mov ax,0xffff
 ret

; Taste (KX,KY,KW,KH) als Pille in Bildpunkten zeichnen: halbe Kreise
; aus Zeilen in voller Auflösung, damit sie auch vergrößert rund bleiben.
; Füllfarbe ist gesetzt.
pill_dev:
 mov ax,[KX]
 call xf_scale
 mov [PX0],ax
 mov ax,[KY]
 call xf_scale
 mov [PY0],ax
 mov ax,[KX]
 add ax,[KW]
 call xf_scale
 mov [PX1],ax
 mov ax,[KY]
 add ax,[KH]
 call xf_scale
 sub ax,[PY0]
 mov [PH],ax                     ; Durchmesser in Bildpunkten
 mov di,[S_GS]
 push di
 KCALL 313                       ; GrSetNullTransform
 pop di
 call xf_move
 mov word [PJ],0
 mov word [PRS],0
 mov word [PRI],0xffff
.row:
 mov ax,[PJ]
 cmp ax,[PH]
 jae .flush
 ; d = 2j+1-H ; Sehne = sqrt(H*H - d*d) ; Einzug = (H - Sehne + 1) / 2
 shl ax,1
 inc ax
 sub ax,[PH]
 jns .d1
 neg ax
.d1:
 mul ax
 mov bx,ax
 mov cx,dx                       ; CX:BX = d*d
 mov ax,[PH]
 mul ax
 sub ax,bx
 sbb dx,cx                       ; DX:AX = H*H - d*d
 call isqrt32                    ; -> AX
 mov bx,[PH]
 sub bx,ax
 inc bx
 shr bx,1
 cmp bx,[PRI]
 je .next
 call .flush_run
 mov [PRI],bx
 mov ax,[PJ]
 mov [PRS],ax
.next:
 inc word [PJ]
 jmp .row
.flush:
 call .flush_run
 mov di,[S_GS]
 jmp xf_apply
; Lauf PRS..PJ-1 mit Einzug PRI füllen
.flush_run:
 cmp word [PRI],0xffff
 je .fr
 push bx
 mov ax,[PX0]
 add ax,[PRI]
 mov cx,[PX1]
 sub cx,[PRI]
 mov bx,[PY0]
 add bx,[PRS]
 mov dx,[PY0]
 add dx,[PJ]
 call g_rect
 pop bx
.fr:
 ret

; DX:AX -> AX = ganzzahlige Wurzel (Bit für Bit)
isqrt32:
 push bx
 push cx
 push si
 push di
 mov si,ax                       ; DI:SI = Rest der Zahl
 mov di,dx
 xor ax,ax                       ; Ergebnis
 mov cx,0x8000                   ; Probebit
.l:
 mov bx,ax
 or bx,cx                        ; t = r | b
 push ax
 push cx
 mov ax,bx
 mul bx                          ; DX:AX = t*t
 cmp dx,di
 jb .take
 ja .skip
 cmp ax,si
 ja .skip
.take:
 pop cx
 pop ax
 or ax,cx
 jmp .n
.skip:
 pop cx
 pop ax
.n:
 shr cx,1
 jnz .l
 pop di
 pop si
 pop cx
 pop bx
 ret

; dicke Linie (GA,GB)-(GC,GD), Stärke GT, Füllfarbe gesetzt
thick_line:
 mov ax,[GC]
 sub ax,[GA]
 jns .a
 neg ax
.a:
 mov bx,[GD]
 sub bx,[GB]
 jns .b
 neg bx
.b:
 cmp ax,bx
 jae .c
 mov ax,bx
.c:
 or ax,ax
 jnz .e
 inc ax
.e:
 mov [GN],ax
 xor cx,cx                       ; Schritt i
.l:
 ; x = GA + (GC-GA)*i/N
 mov ax,[GC]
 sub ax,[GA]
 imul cx
 idiv word [GN]
 add ax,[GA]
 push ax
 mov ax,[GD]
 sub ax,[GB]
 imul cx
 idiv word [GN]
 add ax,[GB]
 mov bx,ax
 pop ax
 push cx
 mov cx,[GT]
 shr cx,1
 sub ax,cx
 sub bx,cx
 mov cx,ax
 add cx,[GT]
 mov dx,bx
 add dx,[GT]
 call g_rect
 pop cx
 inc cx
 cmp cx,[GN]
 jbe .l
 ret

; Strichstärke für Größe AX -> GT
stroke_for:
 push dx
 mov bx,12
 xor dx,dx
 div bx
 cmp ax,2
 jae .o
 mov ax,2
.o:
 mov [GT],ax
 pop dx
 ret

; ------------------------------------------------------------ Beschriftung
; Markup: ^ hoch, _ tief (jeweils umschalten), 7 = Wurzelzeichen, 0Fh = Pi,
; 1..6 als erstes Zeichen: Rechenzeichen als Grafik.
; CS:SI Text, LCX/LCY Mitte, LSZ Größe, Textfarbe gesetzt
draw_label:
 mov al,[cs:si]
 cmp al,7
 jae .text
 or al,al
 jz .ret
 jmp draw_glyph
.text:
 mov word [LPASS],0
 mov word [LX],0
 push si
 call label_runs
 pop si
 mov ax,[LX]
 shr ax,1
 mov bx,[LCX]
 sub bx,ax
 mov [LX],bx
 mov ax,[LSZ]
 mov bx,TXT_YC
 mul bx
 mov bx,100
 div bx
 mov bx,[LCY]
 sub bx,ax
 mov [LY],bx
 mov word [LPASS],1
 call label_runs
.ret:
 ret

; Läufe gleicher Art nach LSTR kopieren und messen/zeichnen; LX wandert
label_runs:
 xor dx,dx                       ; DL = Art (0 normal, 1 hoch, 2 tief)
.run:
 mov di,LSTR
 xor cx,cx
.c:
 mov al,[cs:si]
 or al,al
 jz .flush
 cmp al,'^'
 jne .n1
 cmp cx,0
 jne .flush
 inc si
 xor dl,1
 and dl,1
 jmp .c
.n1:
 cmp al,'_'
 jne .n2
 cmp cx,0
 jne .flush
 inc si
 xor dl,2
 and dl,2
 jmp .c
.n2:
 cmp al,7
 je .sym
 cmp al,0x0f
 je .sym
 mov [di],al
 inc di
 inc si
 inc cx
 jmp .c
.sym:
 cmp cx,0
 jne .flush
 inc si
 push si
 push dx
 call run_size
 cmp al,7
 je .rad
 call draw_pi
 jmp .sd
.rad:
 call draw_radical
.sd:
 pop dx
 pop si
 jmp .run
.flush:
 jcxz .end
 push si
 push dx
 call run_size
 push cx
 mov dx,[RSZ]
 mov si,LSTR
 call measure_ds
 pop cx
 cmp word [LPASS],0
 je .adv
 push ax
 mov dx,[RSZ]
 call g_font
 mov ax,[LX]
 mov bx,[LY]
 add bx,[RYO]
 mov si,LSTR
 call g_text
 pop ax
.adv:
 add [LX],ax
 pop dx
 pop si
 jmp .run
.end:
 ret

; DL = Art -> RSZ, RYO (AL bleibt)
run_size:
 push ax
 push dx
 mov bx,[LSZ]
 mov [RSZ],bx
 mov word [RYO],0
 or dl,dl
 jz .d
 mov ax,bx
 mov bx,62
 push dx
 mul bx
 mov bx,100
 div bx
 pop dx
 mov [RSZ],ax
 mov ax,[LSZ]
 cmp dl,1
 jne .sub
 mov bx,6
 mul bx
 mov bx,100
 div bx
 neg ax
 mov [RYO],ax
 jmp .d
.sub:
 mov bx,48
 mul bx
 mov bx,100
 div bx
 mov [RYO],ax
.d:
 pop dx
 pop ax
 ret

; Wurzelzeichen an LX (Breite 0,6 Größe)
draw_radical:
 mov ax,[RSZ]
 mov bx,60
 mul bx
 mov bx,100
 div bx
 mov [GN],ax                     ; Breite
 cmp word [LPASS],0
 je .adv
 mov ax,[RSZ]
 call stroke_for
 mov ax,[GT]
 shr ax,1
 mov [GT],ax
 cmp ax,1
 jae .t
 mov word [GT],1
.t:
 push word [GN]
 ; Punkte: A(0,0.55) B(0.3,0.9) C(0.62,0.12) D(1,0.12) relativ zu LX/LY
 mov ax,[GN]
 xor bx,bx
 mov cx,30
 call frac_x
 mov [GC],ax
 mov ax,90
 call frac_y
 mov [GD],ax
 mov ax,[LX]
 mov [GA],ax
 mov ax,55
 call frac_y
 mov [GB],ax
 call thick_line
 pop ax
 push ax
 mov [GN],ax
 mov cx,30
 call frac_x
 mov [GA],ax
 mov ax,90
 call frac_y
 mov [GB],ax
 pop ax
 push ax
 mov [GN],ax
 mov cx,62
 call frac_x
 mov [GC],ax
 mov ax,12
 call frac_y
 mov [GD],ax
 call thick_line
 pop ax
 push ax
 mov [GN],ax
 mov cx,62
 call frac_x
 mov bx,[GD]
 mov dx,bx
 add dx,[GT]
 push ax
 mov ax,[LX]
 add ax,[GN]
 mov cx,ax
 pop ax
 call g_rect
 pop ax
 mov [GN],ax
.adv:
 mov ax,[GN]
 add [LX],ax
 ret
; LX + GN*CX/100 -> AX
frac_x:
 mov ax,[GN]
 mul cx
 mov bx,100
 div bx
 add ax,[LX]
 ret
; LY + RYO + RSZ*AX/100 -> AX
frac_y:
 mul word [RSZ]
 mov bx,100
 div bx
 add ax,[LY]
 add ax,[RYO]
 ret

; Pi an LX (Breite 0,58 Größe)
draw_pi:
 mov ax,[RSZ]
 mov bx,80
 mul bx
 mov bx,100
 div bx
 mov [GN],ax
 cmp word [LPASS],0
 je .adv
 mov ax,[RSZ]
 call stroke_for
 mov ax,32
 call frac_y
 mov bx,ax                       ; Oberkante Balken
 mov [GA],bx
 mov dx,bx
 add dx,[GT]
 mov ax,[LX]
 mov cx,ax
 add cx,[GN]
 call g_rect
 mov ax,88
 call frac_y
 push ax                         ; Unterkante
 mov cx,22
 call frac_x
 mov cx,ax
 add cx,[GT]
 pop dx
 push dx
 mov bx,[GA]
 call g_rect
 mov cx,72
 call frac_x
 mov cx,ax
 add cx,[GT]
 pop dx
 mov bx,[GA]
 call g_rect
.adv:
 mov ax,[GN]
 add [LX],ax
 ret

; Rechenzeichen AL (1 mal, 2 geteilt, 3 minus, 4 plus, 5 gleich, 6 plusminus)
draw_glyph:
 push ax
 mov ax,[LSZ]
 call stroke_for
 mov ax,[LSZ]
 mov bx,30
 mul bx
 mov bx,100
 div bx
 mov [GN],ax                     ; halbe Länge
 pop ax
 cmp al,1
 jne .g2
 ; mal: zwei Diagonalen
 mov bx,[GN]
 mov ax,bx
 shr ax,1
 shr ax,1
 sub bx,ax                       ; 3/4
 mov ax,[LCX]
 sub ax,bx
 mov [GA],ax
 mov ax,[LCY]
 sub ax,bx
 mov [GB],ax
 mov ax,[LCX]
 add ax,bx
 mov [GC],ax
 mov ax,[LCY]
 add ax,bx
 mov [GD],ax
 push bx
 call thick_line
 pop bx
 mov ax,[LCY]
 add ax,bx
 mov [GB],ax
 mov ax,[LCY]
 sub ax,bx
 mov [GD],ax
 jmp thick_line
.g2:
 cmp al,6
 jne .g3
 ; plusminus: Plus über einem Strich
 mov ax,[GN]
 mov bx,ax
 shr bx,1
 shr bx,1                        ; a/4
 mov cx,[LCY]
 push cx
 sub cx,bx
 mov [LCY],cx
 sub ax,bx
 mov [GN],ax                     ; Arm 3/4 a
 call .hbar
 call .vbar
 pop cx
 add cx,[GN]
 add cx,[GT]
 add cx,[GT]
 mov [LCY],cx
 jmp .hbar
.g3:
 cmp al,3
 jne .g4
 jmp .hbar
.g4:
 cmp al,4
 jne .g5
 call .hbar
 jmp .vbar
.g5:
 cmp al,5
 jne .g6
 mov ax,[GT]
 sub [LCY],ax
 sub [LCY],ax
 call .hbar
 mov ax,[GT]
 shl ax,1
 shl ax,1
 add [LCY],ax
 jmp .hbar
.g6:
 ; geteilt: Strich und zwei Punkte
 call .hbar
 mov ax,[GN]
 add ax,[GT]
 mov [GD],ax
 add word [GT],2
 mov ax,[LCY]
 sub ax,[GD]
 call .dot
 mov ax,[LCY]
 add ax,[GD]
.dot:
 mov bx,ax
 mov cx,[GT]
 shr cx,1
 sub bx,cx
 mov dx,bx
 add dx,[GT]
 mov ax,[LCX]
 sub ax,cx
 mov cx,ax
 add cx,[GT]
 jmp g_rect
.hbar:
 mov ax,[LCX]
 sub ax,[GN]
 mov cx,[LCX]
 add cx,[GN]
 mov bx,[GT]
 shr bx,1
 neg bx
 add bx,[LCY]
 mov dx,bx
 add dx,[GT]
 jmp g_rect
.vbar:
 mov bx,[LCY]
 sub bx,[GN]
 mov dx,[LCY]
 add dx,[GN]
 mov ax,[GT]
 shr ax,1
 neg ax
 add ax,[LCX]
 mov cx,ax
 add cx,[GT]
 jmp g_rect

; ------------------------------------------------------------ Anzeige
; DSTR füllen, Länge -> [S_TMP2]
make_display:
 cmp byte [S_EST],0
 je .ne
 mov si,txt_error
 mov di,DSTR
 mov cx,txt_error_end-txt_error
 mov [S_TMP2],cx
.cp:
 mov al,[cs:si]
 stosb
 inc si
 loop .cp
 ret
.ne:
 cmp byte [S_ENT],0
 jne .input
 call disp_digits
 mov si,X
 mov di,DSTR
 call ftoa
 mov [S_TMP2],cx
 ret
.input:
 ; Ziffern vor dem Komma zählen
 mov si,IB
 mov cl,[S_IBL]
 xor ch,ch
 xor dx,dx
 jcxz .cnt
.c:
 lodsb
 cmp al,','
 je .cnt
 cmp al,'e'
 je .cnt
 cmp al,'0'
 jb .c2
 cmp al,'9'
 ja .c2
 inc dx
.c2:
 loop .c
.cnt:
 mov si,IB
 mov di,DSTR
 mov cl,[S_IBL]
 xor ch,ch
 jcxz .end
.o:
 lodsb
 cmp al,','                      ; intern immer Komma
 jne .o2
 mov al,DEC_CH
.o2:
 stosb
 or dx,dx
 jz .n
 cmp al,'0'
 jb .n
 cmp al,'9'
 ja .n
 dec dx
 jz .n
 push dx
 mov ax,dx
 xor dx,dx
 mov bx,3
 div bx
 or dx,dx
 pop dx
 jnz .n
 mov al,GRP_CH
 stosb
.n:
 loop .o
.end:
 mov ax,di
 sub ax,DSTR
 mov [S_TMP2],ax
 ret

paint_display:
 mov word [DH],54
 mov word [LSZ],36
 cmp byte [S_MODE],1
 jne .h
 mov word [DH],102
 mov word [LSZ],40
.h:
 mov al,CL_BG
 call g_area
 xor ax,ax
 xor bx,bx
 mov cx,CANVAS_W
 mov dx,[DH]
 call g_rect
 call make_display
.fit:
 mov si,DSTR
 mov cx,[S_TMP2]
 mov dx,[LSZ]
 call measure_ds
 cmp ax,396
 jbe .ok
 sub word [LSZ],2
 cmp word [LSZ],14
 ja .fit
.ok:
 push ax
 mov al,CL_WHITE
 call g_textcol
 mov dx,[LSZ]
 call g_font
 pop cx
 mov ax,408
 sub ax,cx
 mov ax,[LSZ]
 mov bx,108
 mul bx
 mov bx,100
 div bx
 mov bx,[DH]
 sub bx,ax
 sub bx,2
 mov ax,408
 sub ax,cx
 mov si,DSTR
 mov cx,[S_TMP2]
 call g_text
 ; kleine Hinweise links: Rad, M
 cmp byte [S_MODE],1
 jne .d
 mov al,CL_DIM
 call g_textcol
 mov dx,12
 call g_font
 cmp byte [S_DEG],0
 jne .m
 mov si,txt_rad
 mov cx,3
 call text_cs
 mov ax,12
 mov bx,[DH]
 sub bx,20
 call g_text
.m:
 cmp word [MEM+6],0
 je .d
 mov si,txt_m
 mov cx,1
 call text_cs
 mov ax,44
 mov bx,[DH]
 sub bx,20
 call g_text
.d:
 ret

; CS:SI (CX Zeichen) nach LSTR kopieren -> DS:SI = LSTR
text_cs:
 push ax
 push cx
 push di
 mov di,LSTR
 jcxz .d
.l:
 mov al,[cs:si]
 stosb
 inc si
 loop .l
.d:
 pop di
 pop cx
 pop ax
 mov si,LSTR
 ret
; nullterminierter CS:SI -> LSTR, CX = Länge
zstr_cs:
 push ax
 push di
 mov di,LSTR
 xor cx,cx
.l:
 mov al,[cs:si]
 or al,al
 jz .d
 stosb
 inc si
 inc cx
 jmp .l
.d:
 pop di
 pop ax
 mov si,LSTR
 ret

; ------------------------------------------------------------ Tasten
paint_keys:
 call layout_ptr
 mov cl,[cs:si]
 xor ch,ch
 inc si
.l:
 push cx
 push si
 call draw_key
 pop si
 pop cx
 add si,8
 loop .l
 ret

; nur Tasten, deren Aussehen sich mit der Eingabe ändert
paint_dyn_keys:
 call layout_ptr
 mov cl,[cs:si]
 xor ch,ch
 inc si
.l:
 mov al,[cs:si+6]
 cmp al,K_AC
 je .k
 cmp al,K_ADD
 jb .n
 cmp al,K_EQ
 ja .n
.k:
 push cx
 push si
 call draw_key
 pop si
 pop cx
.n:
 add si,8
 loop .l
 ret

; CS:SI = Tasteneintrag
draw_key:
 mov ax,[cs:si]
 mov [KX],ax
 mov ax,[cs:si+2]
 mov [KY],ax
 mov al,[cs:si+4]
 xor ah,ah
 mov [KW],ax
 mov al,[cs:si+5]
 mov [KH],ax
 mov al,[cs:si+6]
 mov [KC],ax
 mov al,[cs:si+7]
 mov [KS],ax
 ; Farben nach Art
 mov bx,ax
 shl bx,1
 mov ax,[cs:style_cols+bx]
 mov [KBG],al
 mov [KFG],ah
 mov al,[KC]
 cmp al,[S_PRESS]
 jne .np
 mov al,[cs:style_press+bx]
 mov [KBG],al
 jmp .col
.np:
 cmp byte [KS],ST_OP
 jne .n2
 cmp al,K_EQ
 je .n2
 cmp al,[S_PEND]
 jne .n2
 mov byte [KBG],CL_WHITE
 mov byte [KFG],CL_OP
.n2:
 cmp al,K_2ND
 jne .col
 cmp byte [S_2ND],0
 je .col
 mov byte [KBG],CL_FN
 mov byte [KFG],CL_BLACK
.col:
 ; Hintergrund hinter der Taste löschen, dann Taste
 mov al,CL_BG
 call g_area
 mov ax,[KX]
 mov bx,[KY]
 mov cx,ax
 add cx,[KW]
 mov dx,bx
 add dx,[KH]
 call g_rect
 mov al,[KBG]
 call g_area
 call pill
 ; Beschriftung
 mov al,[KFG]
 call g_textcol
 mov al,[KFG]
 call g_area
 call key_size
 mov [LSZ],ax
 mov ax,[KH]
 shr ax,1
 add ax,[KY]
 mov [LCY],ax
 mov ax,[KW]
 cmp ax,[KH]
 jbe .round
 mov ax,[KH]                     ; breite 0-Taste: links ausgerichtet
 cmp word [KC],0
 je .round
 mov ax,[KW]
.round:
 shr ax,1
 add ax,[KX]
 mov [LCX],ax
 mov al,[KC]
 call key_label
 jmp draw_label

; Schriftgröße für die Taste -> AX
key_size:
 mov ax,18
 cmp byte [KC],K_PI
 je .d
 mov ax,12
 cmp byte [KS],ST_SMALL
 je .d
 cmp word [KH],24
 je .d
 cmp byte [S_MODE],1
 je .sci
 mov ax,20
 cmp byte [KS],ST_FN
 jne .d
 mov ax,17
 ret
.sci:
 mov ax,16
 cmp byte [KS],ST_OP
 je .d
 mov ax,14
 cmp byte [KS],ST_SCI
 jne .d
 mov ax,11
.d:
 ret

; AL = Code -> CS:SI = Beschriftung
key_label:
 cmp al,K_AC
 jne .r
 mov si,lbl_c
 cmp byte [S_ENT],0
 jne .ret
 mov si,lbl_ac
 ret
.r:
 cmp al,K_RAD
 jne .s
 mov si,lbl_rad
 cmp byte [S_DEG],0
 jne .ret
 mov si,lbl_grad
 ret
.s:
 cmp byte [S_2ND],0
 je .n
 mov si,lbl2_tab
.f:
 cmp byte [cs:si],0xff
 je .n
 cmp [cs:si],al
 je .g
 add si,3
 jmp .f
.g:
 mov si,[cs:si+1]
 ret
.n:
 xor ah,ah
 mov si,ax
 shl si,1
 mov si,[cs:lbl_tab+si]
.ret:
 ret

; ------------------------------------------------------------ Verlauf
paint_history:
 mov al,CL_BG
 call g_area
 xor ax,ax
 mov bx,56
 mov cx,228
 mov dx,CANVAS_H
 call g_rect
 mov al,CL_DIM
 call g_textcol
 mov dx,11
 call g_font
 mov si,txt_hist
 call zstr_cs
 mov ax,12
 mov bx,58
 call g_text
 cmp byte [S_HN],0
 jne .list
 mov si,txt_nohist
 call zstr_cs
 mov ax,12
 mov bx,80
 jmp g_text
.list:
 xor bx,bx
.l:
 cmp bl,[S_HN]
 jae .d
 push bx
 mov al,CL_WHITE
 or bx,bx
 jz .c
 mov al,CL_DIM
.c:
 call g_textcol
 mov ax,12
 mul bx
 add ax,HIST
 mov si,ax
 mov di,LSTR
 mov cx,9
 call ftoa
 mov si,LSTR
 mov dx,16
 call g_font
 call measure_ds
 mov dx,ax
 mov ax,216
 sub ax,dx
 pop bx
 push bx
 push ax
 mov ax,28
 mul bx
 add ax,78
 mov bx,ax
 pop ax
 call g_text
 pop bx
 inc bx
 jmp .l
.d:
 ret

; ------------------------------------------------------------ Umrechnen
; Zeile löschen: AX,BX - CX,DX
clr_rect:
 push ax
 mov al,CL_BG
 call g_area
 pop ax
 jmp g_rect

; zentrierten Text CS:SI (nullterminiert) bei Größe DX, Mitte 113, Höhe BX
center_cs:
 push bx
 push dx
 call g_font
 call zstr_cs
 call measure_ds
 shr ax,1
 mov dx,113
 sub dx,ax
 mov ax,dx
 pop dx
 pop bx
 jmp g_text

paint_conv:
 mov ax,0
 mov bx,56
 mov cx,228
 mov dx,74
 call clr_rect
 mov ax,34
 mov bx,74
 mov cx,192
 mov dx,100
 call clr_rect
 mov ax,0
 mov bx,100
 mov cx,228
 mov dx,120
 call clr_rect
 mov ax,34
 mov bx,120
 mov cx,192
 mov dx,146
 call clr_rect
 mov ax,0
 mov bx,146
 mov cx,228
 mov dx,188
 call clr_rect
 mov ax,34
 mov bx,188
 mov cx,192
 mov dx,214
 call clr_rect
 mov ax,0
 mov bx,214
 mov cx,228
 mov dx,248
 call clr_rect
 ; Überschriften
 mov al,CL_DIM
 call g_textcol
 mov dx,11
 call g_font
 mov si,txt_conv
 call zstr_cs
 mov ax,12
 mov bx,58
 call g_text
 mov si,txt_from
 call zstr_cs
 mov ax,12
 mov bx,104
 call g_text
 mov si,txt_to
 call zstr_cs
 mov ax,12
 mov bx,172
 call g_text
 ; Kategorie und Einheiten
 mov al,CL_WHITE
 call g_textcol
 call cat_ptr
 mov si,[cs:si]
 mov dx,16
 mov bx,77
 call center_cs
 mov al,[S_UF]
 call unit_name
 mov dx,13
 mov bx,124
 call center_cs
 mov al,[S_UT]
 call unit_name
 mov dx,13
 mov bx,192
 call center_cs
 ; Werte
 call make_display
 mov si,DSTR
 mov cx,[S_TMP2]
 mov dx,16
 call g_font
 call measure_ds
 mov dx,ax
 mov ax,216
 sub ax,dx
 mov bx,150
 call g_text
 cmp byte [S_EST],0
 jne .d
 call conv_calc
 mov al,CL_OP
 call g_textcol
 mov si,CONVR
 mov di,LSTR
 mov cx,10
 call ftoa
 mov si,LSTR
 mov dx,20
 call g_font
 call measure_ds
 mov dx,ax
 mov ax,216
 sub ax,dx
 mov bx,216
 call g_text
.d:
 ret

; ============================================================ Tabellen
; logische Farben: 16-Farben-Index, R, G, B
col_tab:
 db 0, 0x00,0x00,0x00            ; Hintergrund
 db 8, 0x3C,0x3C,0x3C            ; Zifferntasten
 db 7, 0xA5,0xA5,0xA5            ; AC ± %
 db 6, 0xFF,0x9F,0x0A            ; Rechenzeichen (orange)
 db 8, 0x30,0x30,0x30            ; wissenschaftliche Tasten (bei EGA noch grau)
 db 15,0xFF,0xFF,0xFF            ; weiß
 db 0, 0x00,0x00,0x00            ; schwarz
 db 7, 0x73,0x73,0x73            ; Ziffer gedrückt
 db 15,0xD9,0xD9,0xD9            ; AC gedrückt
 db 14,0xFC,0xC7,0x8E            ; Rechenzeichen gedrückt
 db 7, 0x8E,0x8E,0x93            ; Nebentext
 db 7, 0xAA,0xAA,0xAA            ; Fenstergrau unter dem Rechnerfeld
style_cols:
 db CL_NUM,CL_WHITE, CL_FN,CL_BLACK, CL_OP,CL_WHITE, CL_SCI,CL_WHITE, CL_NUM,CL_WHITE
style_press:
 db CL_NUMP,0, CL_FNP,0, CL_OPP,0, CL_NUMP,0, CL_NUMP,0

; Beschriftungen je Tastencode
lbl_tab:
 dw l_0,l_1,l_2,l_3,l_4,l_5,l_6,l_7,l_8,l_9
 dw l_comma,l_add,l_sub,l_mul,l_div,l_eq,lbl_ac,l_neg,l_pct,l_lp,l_rp
 dw l_mc,l_mp,l_mm,l_mr,l_2nd,l_x2,l_x3,l_xy,l_ex,l_10x,l_inv,l_sqrt,l_cbrt
 dw l_yroot,l_ln,l_log,l_fact,l_sin,l_cos,l_tan,l_e,l_ee,lbl_rad,l_sinh,l_cosh
 dw l_tanh,l_pi,l_rand,l_bs,l_lt,l_gt,l_lt,l_gt,l_lt,l_gt,l_swap
lbl2_tab:
 db K_EX
 dw l2_yx
 db K_10X
 dw l2_2x
 db K_LN
 dw l2_logy
 db K_LOG
 dw l2_log2
 db K_SIN
 dw l2_asin
 db K_COS
 dw l2_acos
 db K_TAN
 dw l2_atan
 db K_SINH
 dw l2_asinh
 db K_COSH
 dw l2_acosh
 db K_TANH
 dw l2_atanh
 db 0xff
l_0: db '0',0
l_1: db '1',0
l_2: db '2',0
l_3: db '3',0
l_4: db '4',0
l_5: db '5',0
l_6: db '6',0
l_7: db '7',0
l_8: db '8',0
l_9: db '9',0
l_comma: db DEC_CH,0
l_mul: db 1,0
l_div: db 2,0
l_sub: db 3,0
l_add: db 4,0
l_eq: db 5,0
l_neg: db 6,0
lbl_ac: db 'AC',0
lbl_c: db 'C',0
l_pct: db '%',0
l_lp: db '(',0
l_rp: db ')',0
l_mc: db 'mc',0
l_mp: db 'm+',0
l_mm: db 'm-',0
l_mr: db 'mr',0
l_2nd: db '2',0x5e,'nd',0x5e,0
l_x2: db 'x^2',0
l_x3: db 'x^3',0
l_xy: db 'x^y',0
l_ex: db 'e^x',0
l_10x: db '10^x',0
l_inv: db '1/x',0
l_sqrt: db '^2^',7,'x',0
l_cbrt: db '^3^',7,'x',0
l_yroot: db '^y^',7,'x',0
l_ln: db 'ln',0
l_log: db 'log_10',0
l_fact: db 'x!',0
l_sin: db 'sin',0
l_cos: db 'cos',0
l_tan: db 'tan',0
l_e: db 'e',0
l_ee: db 'EE',0
lbl_rad: db 'Rad',0
%ifdef LANG_EN
lbl_grad: db 'Deg',0
%else
lbl_grad: db 'Grad',0
%endif
l_sinh: db 'sinh',0
l_cosh: db 'cosh',0
l_tanh: db 'tanh',0
l_pi: db 0x0f,0
l_rand: db 'Rand',0
l_bs: db '<',0
l_lt: db '<',0
l_gt: db '>',0
%ifdef LANG_EN
l_swap: db 'Swap',0
%else
l_swap: db 'Tauschen',0
%endif
l2_yx: db 'y^x',0
l2_2x: db '2^x',0
l2_logy: db 'log_y',0
l2_log2: db 'log_2',0
l2_asin: db 'sin^-1',0
l2_acos: db 'cos^-1',0
l2_atan: db 'tan^-1',0
l2_asinh: db 'sinh^-1',0
l2_acosh: db 'cosh^-1',0
l2_atanh: db 'tanh^-1',0

; Tastatur: Zeichen, Tastencode
kbd_map:
 db ',',K_COMMA, '.',K_COMMA, '+',K_ADD, '-',K_SUB, '*',K_MUL, 'x',K_MUL, 'X',K_MUL
 db '/',K_DIV, ':',K_DIV, '=',K_EQ, '%',K_PCT, '(',K_LP, ')',K_RP, '^',K_XY
 db '!',K_FACT, 'e',K_EE, 'E',K_EE, 'n',K_NEG, 'N',K_NEG, 'p',K_PI, 'P',K_PI
 db 's',K_SIN, 'S',K_SIN, 'c',K_COS, 'C',K_COS, 't',K_TAN, 'T',K_TAN
 db 'l',K_LN, 'L',K_LN, 'g',K_LOG, 'G',K_LOG, 'w',K_SQRT, 'W',K_SQRT
 db 'q',K_X2, 'Q',K_X2, 'r',K_INV, 'R',K_INV, 'z',K_RAND, 'Z',K_RAND
 db 0x7f,K_AC, 0
; Scancodes des Ziffernblocks
scan_map:
 db 0x47,7, 0x48,8, 0x49,9, 0x4b,4, 0x4c,5, 0x4d,6, 0x4f,1, 0x50,2, 0x51,3, 0x52,0
 db 0x53,K_COMMA, 0x4a,K_SUB, 0x4e,K_ADD, 0x37,K_MUL, 0x35,K_DIV, 0x1c,K_EQ, 0
; Steuertasten (Zeichensatz FFh)
ctrl_map:
 db 0x0d,K_EQ, 0x8d,K_EQ, 0x1b,K_AC, 0x08,K_BS, 0x7f,K_AC
 db 0xaa,K_MUL, 0xab,K_ADD, 0xad,K_SUB, 0xae,K_COMMA, 0xaf,K_DIV
 db 0x2f,K_DIV                   ; Ziffernblock geteilt (FF2Fh, gemessen)
 db 0

%ifdef LANG_EN
txt_error: db 'Error'
txt_error_end:
txt_rad: db 'Rad'
txt_m: db 'M'
txt_hist: db 'History',0
txt_nohist: db 'Results appear here.',0
txt_conv: db 'Convert',0
txt_from: db 'From',0
txt_to: db 'To',0
clip_name: db 'Calculator',0
%else
txt_error: db 'Fehler'
txt_error_end:
txt_rad: db 'Rad'
txt_m: db 'M'
txt_hist: db 'Verlauf',0
txt_nohist: db 'Ergebnisse erscheinen hier.',0
txt_conv: db 'Umrechnen',0
txt_from: db 'Von',0
txt_to: db 'Nach',0
clip_name: db 'Rechner',0
%endif

%include "consts.inc"
%include "layout.inc"
%include "g1clip.inc"
%include "berkwidth.inc"
%include "logo.inc"
G1_FINISH
