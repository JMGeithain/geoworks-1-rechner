"""Rechenwerk fmath.inc gegen mpmath: je Funktion 150 Zufallswerte, der
größte relative Fehler wird ausgegeben; FAIL bei mehr als 1e-15."""
import random, sys
from emu import *
from mpmath import mp, mpf
import mpmath as M
e = Emu(); random.seed(1)
def rel(a, b):
    if b == 0: return abs(a)
    return abs((a - b) / b)
worst = {}
def chk(name, got, want, tol=mpf('1e-15'), errflag=0, ctx=''):
    r = rel(got, want)
    worst[name] = max(worst.get(name, 0), r)
    if r > tol or errflag:
        print('FAIL', name, ctx, M.nstr(got, 20), M.nstr(want, 20), M.nstr(r, 3), errflag)
def rnd(lo, hi): return mpf(random.uniform(lo, hi))
for i in range(150):
    a = rnd(-1e6, 1e6) * mpf(10) ** random.randint(-20, 20)
    b = rnd(-1e6, 1e6) * mpf(10) ** random.randint(-20, 20)
    a, b = dec(enc(a)), dec(enc(b))
    for f, g in (('fadd', a + b), ('fsub', a - b), ('fmul', a * b), ('fdiv', a / b)):
        got, er = e.bin(f, a, b); chk(f, got, g, mpf('1e-18'), er, (a, b))
    x = abs(a)
    chk('sqrt', e.un('fsqrt', x)[0], M.sqrt(x), mpf('1e-18'))
    if x > 0: chk('ln', e.un('fln', x)[0], M.log(x), mpf('1e-17'))
    t = rnd(-700, 700); t = dec(enc(t))
    chk('exp', e.un('fexp', t)[0], M.exp(t), mpf('1e-16'))
    s = dec(enc(rnd(-1000, 1000)))
    chk('sin', e.un('fsin', s)[0], M.sin(s), mpf('1e-15'), ctx=s)
    chk('cos', e.un('fcos', s)[0], M.cos(s), mpf('1e-15'), ctx=s)
    chk('tan', e.un('ftan', s)[0], M.tan(s), mpf('1e-15'), ctx=s)
    chk('sind', e.un('fsin', s, 1)[0], M.sin(M.radians(s)), mpf('1e-15'), ctx=s)
    y = dec(enc(rnd(-50, 50)))
    chk('atan', e.un('fatan', y)[0], M.atan(y), mpf('1e-17'), ctx=y)
    z = dec(enc(rnd(-1, 1)))
    chk('asin', e.un('fasin', z)[0], M.asin(z), mpf('1e-16'), ctx=z)
    chk('acos', e.un('facos', z)[0], M.acos(z), mpf('1e-16'), ctx=z)
    chk('atanh', e.un('fatanh', z)[0], M.atanh(z), mpf('1e-16'), ctx=z)
    h = dec(enc(rnd(-30, 30)))
    chk('sinh', e.un('fsinh', h)[0], M.sinh(h), mpf('1e-16'), ctx=h)
    chk('cosh', e.un('fcosh', h)[0], M.cosh(h), mpf('1e-16'), ctx=h)
    chk('tanh', e.un('ftanh', h)[0], M.tanh(h), mpf('1e-16'), ctx=h)
    chk('asinh', e.un('fasinh', h)[0], M.asinh(h), mpf('1e-16'), ctx=h)
    chk('acosh', e.un('facosh', abs(h)+1)[0], M.acosh(abs(h)+1), mpf('1e-16'), ctx=h)
    p = dec(enc(rnd(0.01, 100))); q = dec(enc(rnd(-20, 20)))
    chk('pow', e.bin('fpow', p, q)[0], p ** q, mpf('1e-15'), ctx=(p, q))
    g = dec(enc(rnd(-10, 60)))
    chk('fact', e.un('ffact', g)[0], M.gamma(g + 1), mpf('1e-14'), ctx=g)
    chk('log10', e.un('flog10', x)[0] if x > 0 else 0, M.log10(x) if x > 0 else 0, mpf('1e-17'))
# Spezialfälle
for x, y, want in ((2, 10, 1024), (-2, 3, -8), (-8, mpf(1)/3, -2), (10, -2, mpf('0.01'))):
    chk('powsp', e.bin('fpow', x, dec(enc(y)))[0], want, mpf('1e-17'), ctx=(x, y))
chk('root', e.bin('froot', -27, 3)[0], -3, mpf('1e-17'))
chk('root', e.bin('froot', 16, 4)[0], 2, mpf('1e-17'))
chk('fact', e.un('ffact', 10)[0], 3628800, 0)
chk('fact', e.un('ffact', 170)[0], M.factorial(170), mpf('1e-16'))
print('sin180deg', e.un('fsin', 180, 1), 'cos90deg', e.un('fcos', 90, 1), 'tan90', e.un('ftan', 90, 1))
print('sin pi', e.un('fsin', M.pi))
print('ln(-1)', e.un('fln', -1), 'sqrt(-1)', e.un('fsqrt', -1), '1/0', e.bin('fdiv', 1, 0))
print('exp(20000)', e.un('fexp', 20000), 'fact 1800', e.un('ffact', 1800)[1])
print('rand', [M.nstr(e.un('frand', 0)[0], 6) for _ in range(2)])
for k, v in sorted(worst.items()): print('%-6s %s' % (k, M.nstr(v, 3)))
