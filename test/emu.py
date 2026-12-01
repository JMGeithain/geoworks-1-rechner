"""8086-Emulator-Hülle (Unicorn) für fmath.inc/fmt.inc."""
import os, struct
from unicorn import Uc, UC_ARCH_X86, UC_MODE_16, UC_HOOK_CODE
from unicorn.x86_const import *
from mpmath import mp, mpf
mp.prec = 120
HERE = os.path.dirname(os.path.abspath(__file__))
CS, DS, SS = 0x1000, 0x3000, 0x5000
A_X, A_Y, A_R, A_STR = 0x400, 0x40C, 0x418, 0x440

def load_map():
    syms = {}
    for ln in open(os.path.join(HERE, 'harness.map')):
        p = ln.split()
        if len(p) == 3:
            try: syms[p[2]] = int(p[0], 16)
            except ValueError: pass
    return syms

SYM = load_map()
CODE = open(os.path.join(HERE, 'harness.bin'), 'rb').read()

def enc(x):
    x = mpf(x)
    if x == 0: return b'\0' * 12
    sg = 0x80 if x < 0 else 0
    x = abs(x)
    ex = int(mp.floor(mp.log(x, 2))) + 1
    m = x / mpf(2) ** ex
    while m >= 1: m /= 2; ex += 1
    while m < 0.5: m *= 2; ex -= 1
    M = int(mp.nint(m * mpf(2) ** 64))
    if M >= 1 << 64: M >>= 1; ex += 1
    return struct.pack('<QhBB', M, ex, sg, 0)

def dec(b):
    M, ex, sg, _ = struct.unpack('<QhBB', b)
    v = mpf(M) / mpf(2) ** 64 * mpf(2) ** ex
    return -v if sg & 0x80 else v

class Emu:
    def __init__(self):
        self.u = Uc(UC_ARCH_X86, UC_MODE_16)
        self.u.mem_map(0, 0x100000)
        self.u.mem_write(CS * 16, CODE)
        self.steps = 0
    def call(self, label, si=0, di=0, bx=0, cx=0, ax=0, dx=0, deg=0):
        u = self.u
        u.mem_write(DS * 16, b'\0' * 0x400)
        u.mem_write(DS * 16 + 0x3F, bytes([deg]))
        for r, v in ((UC_X86_REG_CS, CS), (UC_X86_REG_DS, DS), (UC_X86_REG_ES, DS),
                     (UC_X86_REG_SS, SS), (UC_X86_REG_SP, 0xFFF0), (UC_X86_REG_SI, si),
                     (UC_X86_REG_DI, di), (UC_X86_REG_BX, bx), (UC_X86_REG_CX, cx),
                     (UC_X86_REG_AX, ax), (UC_X86_REG_DX, dx), (UC_X86_REG_BP, SYM[label]),
                     (UC_X86_REG_EFLAGS, 0x2)):
            u.reg_write(r, v)
        start = CS * 16 + SYM['t_generic']
        u.emu_start(start, CS * 16 + SYM['done'], count=50_000_000)
        assert u.reg_read(UC_X86_REG_SP) == 0xFFF0, 'stack imbalance %x' % u.reg_read(UC_X86_REG_SP)
        return {r: u.reg_read(getattr(__import__('unicorn.x86_const', fromlist=['x']), 'UC_X86_REG_' + r.upper()))
                for r in ('ax', 'bx', 'cx', 'dx', 'si', 'di', 'bp')}
    def wr(self, addr, b): self.u.mem_write(DS * 16 + addr, b)
    def rd(self, addr, n): return bytes(self.u.mem_read(DS * 16 + addr, n))
    def err(self): return self.rd(0x3E, 1)[0]
    # Bequeme Aufrufe -------------------------------------------------
    def bin(self, fn, x, y, deg=0):
        self._prep(x, y)
        r = self.call(fn, si=A_X, di=A_Y, bx=A_R, deg=deg, _keep=True) if False else self._run(fn, si=A_X, di=A_Y, bx=A_R, deg=deg)
        return dec(self.rd(A_R, 12)), self.err()
    def un(self, fn, x, deg=0):
        self._prep(x, 0)
        self._run(fn, si=A_X, bx=A_R, deg=deg)
        return dec(self.rd(A_R, 12)), self.err()
    def _prep(self, x, y):
        self.px, self.py = enc(x), enc(y)
    def _run(self, fn, deg=0, **kw):
        u = self.u
        u.mem_write(DS * 16, b'\0' * 0x400)
        u.mem_write(DS * 16 + 0x3F, bytes([deg]))
        u.mem_write(DS * 16 + A_X, self.px)
        u.mem_write(DS * 16 + A_Y, self.py)
        regs = dict(si=0, di=0, bx=0, cx=0, ax=0, dx=0); regs.update(kw)
        for r, v in ((UC_X86_REG_CS, CS), (UC_X86_REG_DS, DS), (UC_X86_REG_ES, DS),
                     (UC_X86_REG_SS, SS), (UC_X86_REG_SP, 0xFFF0), (UC_X86_REG_BP, SYM[fn]),
                     (UC_X86_REG_EFLAGS, 0x2)):
            u.reg_write(r, v)
        for k, v in regs.items():
            u.reg_write(globals()['UC_X86_REG_' + k.upper()], v)
        u.emu_start(CS * 16 + SYM['t_generic'], CS * 16 + SYM['done'], count=80_000_000)
        assert u.reg_read(UC_X86_REG_SP) == 0xFFF0, 'stack imbalance'
        for k, v in regs.items():
            if k in ('si', 'di', 'bx'):
                got = u.reg_read(globals()['UC_X86_REG_' + k.upper()])
                assert got == v, '%s: Register %s verändert (%x != %x)' % (fn, k, got, v)
        return u
    def ftoa(self, x, digits):
        self.px = enc(x); self.py = enc(0)
        u = self._run('ftoa', si=A_X, di=A_STR, cx=digits)
        n = u.reg_read(UC_X86_REG_CX)
        return self.rd(A_STR, n).decode('latin1')
    def atof(self, s):
        self.px = enc(0); self.py = enc(0)
        self.u.mem_write(DS * 16 + 0x500, s.encode('latin1'))
        u = self._run('atof', si=0x500, cx=len(s), bx=A_R)
        return dec(self.rd(A_R, 12))
