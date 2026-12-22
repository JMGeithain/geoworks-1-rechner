"""Zufallstest: Tasten, Mausklicks, Menübefehle und Tastaturzeichen in allen
Ansichten; nach jedem Aufruf müssen Stapelzeiger und DS:SI stimmen."""
import random
from app_emu import *
from unicorn.x86_const import *
random.seed(3)
def far(a, label, **regs):
    u = a.u
    for reg, v in (('cs', CS), ('ds', OBJ), ('es', DG), ('ss', SSEG), ('si', 0x22)):
        u.reg_write(globals()['UC_X86_REG_' + reg.upper()], v)
    for k, v in regs.items(): u.reg_write(globals()['UC_X86_REG_' + k.upper()], v)
    sp = 0xFFFA
    u.mem_write(SSEG * 16 + sp, HLT.to_bytes(2, 'little') + CS.to_bytes(2, 'little'))
    u.reg_write(UC_X86_REG_SP, sp)
    u.emu_start(CS * 16 + SYM[label], CS * 16 + HLT, count=300_000_000)
    assert u.reg_read(UC_X86_REG_SP) == 0xFFFE, label
    assert u.reg_read(UC_X86_REG_DS) == OBJ and u.reg_read(UC_X86_REG_SI) == 0x22, 'DS/SI ' + label
for trial in range(12):
    a = App(window=True)
    far(a, 'menu_std'); far(a, ['menu_std', 'menu_sci', 'menu_conv'][trial % 3])
    if trial % 2: far(a, 'menu_rgb')
    for i in range(120):
        r = random.random()
        if r < 0.75:
            k = random.randrange(57)
            a.run('do_key', ax=k)
        elif r < 0.9:
            far(a, 'vis_start_select', cx=random.randrange(420), dx=random.randrange(280))
        else:
            ch = random.choice(b'0123456789+-*/=,.%()^!enpsctlgwqrz\r\x1b\x08')
            far(a, 'vis_kbd_char', cx=ch, dx=0)
        d = a.display()
    far(a, 'menu_std'); far(a, 'vis_kbd_char', cx=ord('1'), dx=0)
    a.paint()
    far(a, 'vis_draw', bp=0x77)
    print('Lauf', trial, 'ok, Anzeige', d)
a.render('/tmp/fuzz.png')
