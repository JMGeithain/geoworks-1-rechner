"""ftoa (Zahl -> Anzeigetext) gegen eine Python-Referenz: 800 Zufallszahlen
in allen Größenordnungen und Stellenzahlen."""
import random
from emu import *
from mpmath import mp, mpf
import mpmath as M
e = Emu(); random.seed(7)
def digits(x, D):
    # x>0: (digitstring, E) gerundet auf D Stellen
    E = int(M.floor(M.log10(x)))
    for _ in range(3):
        N = int(M.nint(x * mpf(10) ** (D - 1 - E)))
        if N >= 10 ** D: E += 1; continue
        if N < 10 ** (D - 1): E -= 1; continue
        return str(N), E
def ref(x, D):
    if x == 0: return '0'
    s = '-' if x < 0 else ''
    x = abs(x)
    d, E = digits(x, D)
    def grp(ip):
        out = ''
        for i, c in enumerate(ip):
            out += c
            rem = len(ip) - i - 1
            if rem and rem % 3 == 0: out += '.'
        return out
    if E < 0:
        n = D + E
        if n >= 3:
            d, E2 = digits(x, n)
            if E2 >= 0:
                ip, fp = d[:E2 + 1], d[E2 + 1:].rstrip('0')
                return s + grp(ip) + (',' + fp if fp else '')
            return s + '0,' + '0' * (-E2 - 1) + d.rstrip('0')
    elif E < D:
        ip, fp = d[:E + 1], d[E + 1:].rstrip('0')
        return s + grp(ip) + (',' + fp if fp else '')
    n = D
    d, E = digits(x, n)
    m = d[0] + (',' + d[1:].rstrip('0') if d[1:].rstrip('0') else '')
    return s + m + 'e' + str(E)
bad = 0
for i in range(400):
    x = dec(enc(mpf(random.uniform(-10, 10)) * mpf(10) ** random.randint(-30, 30)))
    if random.random() < .2: x = dec(enc(mpf(random.randint(-10**12, 10**12)) / 10 ** random.randint(0, 6)))
    for D in (9, 14):
        g, w = e.ftoa(x, D), ref(x, D)
        if g != w:
            bad += 1
            if bad < 15: print('FMT', D, M.nstr(x, 25), g, w)
        if 'e' not in g and D == 14:
            back = e.atof(g)
            if abs(back - x) > abs(x) * mpf('1e-13'):
                print('ATOF', g, back, x)
print('Formatfehler:', bad)
for s in ('0', '0,5', '-12,25', '1e300', '1,5e-300', '123.456.789,123', '99999999999999999999999'):
    print(s, M.nstr(e.atof(s), 20))
