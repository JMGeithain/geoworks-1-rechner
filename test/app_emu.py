"""Führt den echten Rechner-Code (Code-Ressource) im 8086-Emulator aus.
Kernelaufrufe (far call 0:Ordinal) werden abgefangen; Zeichenaufrufe werden
mitgeschrieben und können als Vorschaubild gezeichnet werden."""
import os, glob
from unicorn import Uc, UC_ARCH_X86, UC_MODE_16, UC_HOOK_CODE
from unicorn.x86_const import *
HERE = os.path.dirname(os.path.abspath(__file__))
CS, SSEG, DG, ST, OBJ = 0x1000, 0x6000, 0x2000, 0x3000, 0x2800
HLT = 0xFF00
PAL16 = [(0, 0, 0), (0, 0, 170), (0, 170, 0), (0, 170, 170), (170, 0, 0), (170, 0, 170),
         (170, 85, 0), (170, 170, 170), (85, 85, 85), (85, 85, 255), (85, 255, 85),
         (85, 255, 255), (255, 85, 85), (255, 85, 255), (255, 255, 85), (255, 255, 255)]

def symbols():
    d = {}
    for ln in open(os.path.join(HERE, 'app.map')):
        p = ln.split()
        if len(p) == 3:
            try: d[p[2]] = int(p[0], 16)
            except ValueError: pass
    return d
SYM = symbols()

class App:
    def __init__(self, window=False):
        u = self.u = Uc(UC_ARCH_X86, UC_MODE_16)
        u.mem_map(0, 0x100000)
        u.mem_write(0, b'\xcb' * 0x400)          # Kernelordinale -> retf
        code = open(os.path.join(HERE, 'app.bin'), 'rb').read()
        u.mem_write(CS * 16, code)
        u.mem_write(CS * 16 + HLT, b'\xf4')
        u.hook_add(UC_HOOK_CODE, self.kcall, begin=0, end=0x3ff)
        self.ops = []
        self.area = self.text = (0, 0, 0)
        self.font = 12
        self.window = window
        u.mem_write(DG * 16 + 0xB0, bytes([1 if window else 0, 0]))
        # Zustand anlegen wie beim ersten Vis-Aufruf
        self.run('ensure_state', ds=DG, es=DG)

    def col(self):
        r = self.u.reg_read
        ax, bx = r(UC_X86_REG_AX), r(UC_X86_REG_BX)
        if ax >> 8 == 0x80:
            return (ax & 0xff, bx & 0xff, bx >> 8)
        return PAL16[ax & 0x0f]

    def kcall(self, u, addr, size, _):
        r, w = u.reg_read, u.reg_write
        o = addr
        if o == 0:
            w(UC_X86_REG_AX, ST); w(UC_X86_REG_BX, 0x1234)
        elif o == 169:
            if r(UC_X86_REG_AX) == 0x2063: w(UC_X86_REG_BP, 0x77)
        elif o == 355: self.area = self.col()
        elif o == 359: self.text = self.col()
        elif o == 366: self.font = r(UC_X86_REG_DX)
        elif o == 336:
            s = lambda v: v - 0x10000 if v & 0x8000 else v
            self.ops.append(('rect', self.area, s(r(UC_X86_REG_AX)), s(r(UC_X86_REG_BX)),
                             s(r(UC_X86_REG_CX)), s(r(UC_X86_REG_DX))))
        elif o == 330:
            ds, si, cx = r(UC_X86_REG_DS), r(UC_X86_REG_SI), r(UC_X86_REG_CX)
            txt = bytes(u.mem_read(ds * 16 + si, cx)).decode('mac_roman')
            self.ops.append(('text', self.text, r(UC_X86_REG_AX), r(UC_X86_REG_BX), self.font, txt))

    def run(self, label, ds=ST, es=ST, **regs):
        u = self.u
        for reg, v in (('cs', CS), ('ds', ds), ('es', es), ('ss', SSEG), ('sp', 0xFFFE)):
            u.reg_write(globals()['UC_X86_REG_' + reg.upper()], v)
        for k, v in regs.items():
            u.reg_write(globals()['UC_X86_REG_' + k.upper()], v)
        u.reg_write(UC_X86_REG_EFLAGS, 2)
        sp = 0xFFFC
        u.mem_write(SSEG * 16 + sp, HLT.to_bytes(2, 'little'))
        u.reg_write(UC_X86_REG_SP, sp)
        u.emu_start(CS * 16 + SYM[label], CS * 16 + HLT, count=200_000_000)
        assert u.reg_read(UC_X86_REG_SP) == 0xFFFE, 'Stapel unausgeglichen in %s' % label

    def st(self, off, n): return bytes(self.u.mem_read(ST * 16 + off, n))
    def set(self, off, b): self.u.mem_write(ST * 16 + off, bytes(b))

    def key(self, code):
        self.run('do_key', ax=code)

    def display(self):
        self.run('make_display')
        n = int.from_bytes(self.st(0x456, 2), 'little')
        return self.st(0x5A0, n).decode('mac_roman')

    def paint(self):
        self.ops = []
        self.u.reg_write(UC_X86_REG_BP, 0x77)
        self.set(0x3D6, (0x77, 0))
        self.run('paint_all')
        return self.ops

    def render(self, path, scale=2):
        from PIL import Image, ImageDraw, ImageFont
        img = Image.new('RGB', (560, 370), (60, 60, 120))
        d = ImageDraw.Draw(img)
        fonts = {}
        ttf = '/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf'
        for op in self.ops:
            if op[0] == 'rect':
                _, c, a, b, cc, dd = op
                if cc > a and dd > b:
                    d.rectangle([a, b, cc - 1, dd - 1], fill=c)
            else:
                _, c, x, y, sz, txt = op
                f = fonts.setdefault(sz, ImageFont.truetype(ttf, sz))
                d.text((x, y), txt, fill=c, font=f)
        img = img.resize((img.width * scale, img.height * scale), Image.NEAREST)
        img.save(path)
