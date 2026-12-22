"""Tastenfolgen gegen erwartete Anzeigen: der echte Rechner-Code läuft im
Emulator (app_emu), z. B. "2 + 3 * 4 =" muss 14 zeigen."""
from app_emu import App
K = {str(i): i for i in range(10)}
K.update({',': 10, '+': 11, '-': 12, '*': 13, '/': 14, '=': 15, 'AC': 16, 'NEG': 17, '%': 18,
          '(': 19, ')': 20, 'mc': 21, 'm+': 22, 'm-': 23, 'mr': 24, '2nd': 25, 'x2': 26, 'x3': 27,
          'xy': 28, 'ex': 29, '10x': 30, 'inv': 31, 'sqrt': 32, 'cbrt': 33, 'yroot': 34, 'ln': 35,
          'log': 36, 'fact': 37, 'sin': 38, 'cos': 39, 'tan': 40, 'e': 41, 'EE': 42, 'rad': 43,
          'sinh': 44, 'cosh': 45, 'tanh': 46, 'pi': 47, 'rand': 48, 'bs': 49,
          'catp': 50, 'catn': 51, 'fromp': 52, 'fromn': 53, 'top': 54, 'ton': 55, 'swap': 56})
def seq(s, mode=0):
    a = App()
    a.set(0x3C2, [mode])
    shown = []
    for t in s.split():
        if t in K: a.key(K[t])
        else:
            for ch in t: a.key(K[ch])
        shown.append(a.display())
    return shown[-1], a
cases = [
    ('12345', '12.345'), ('1234567890', '123.456.789'), ('2 + 3 * 4 =', '14'), ('2 * 3 + 4 =', '10'),
    ('1 / 3 =', '0,33333333'), ('2 + 3 = =', '8'), ('2 + =', '4'), ('10 - 2 * =', '6'),
    ('200 + 10 % =', '220'), ('50 %', '0,5'), ('5 NEG', '-5'), ('1 , 5 NEG', '-1,5'),
    ('1 / 0 =', 'Fehler'), ('1 / 0 = 7', '7'), ('9 bs', '0'), ('123 bs', '12'),
    ('2 + 3 * AC', '0'), ('5 + 3 AC', '0'), ('5 + 3 AC =', '5'), ('0 , 1 + 0 , 2 =', '0,3'),
    ('999999999 * 999999999 =', '9,99999998e17'), ('0 , 0 0 0 0 1 2 3 4', '0,00001234'),
    ('1 + + 2 =', '3'), ('1 + * 2 =', '2'), ('3 + 4 = 5', '5'),
]
sci = [
    ('( 2 + 3 ) * 4 =', '20'), ('2 xy 10 =', '1.024'), ('2 xy 3 xy 2 =', '512'), ('9 sqrt', '3'),
    ('27 cbrt', '3'), ('27 NEG cbrt', '-3'), ('8 yroot 3 =', '2'), ('100 log', '2'), ('1 ex', '2,718281828459'),
    ('30 sin', '0,5'), ('rad pi sin', '0'), ('90 tan', 'Fehler'), ('5 fact', '120'), ('0 , 5 fact', '0,8862269254528'),
    ('1 , 5 EE 3', '1,5e3'), ('1 , 5 EE 3 + 1 =', '1.501'), ('2nd 8 ln 2 =', '3'), ('2nd 0 , 5 sin', '30'),
    ('2nd 3 ex 2 =', '8'), ('2nd 10 10x', '1.024'), ('5 m+ 3 m+ mr', '8'), ('5 x2', '25'), ('2 x3', '8'),
    ('4 inv', '0,25'), ('1 sinh', '1,1752011936438'), ('2 * ( 3 + 4 ) =', '14'), ('2 * ( 3 + 4 ', '4'),
    ('1 , 2 EE 3 NEG', '1,2e-3'), ('170 fact', '7,257415615308e306'), ('e', '2,718281828459'),
]
if __name__ == "__main__":
    bad = 0
    for lst, mode in ((cases, 0), (sci, 1)):
        for s, want in lst:
            got, _ = seq(s, mode)
            ok = got == want
            bad += not ok
            print('%-4s %-42s -> %-22s %s' % ('ok' if ok else 'FEHL', s, got, '' if ok else 'erwartet ' + want))
    print('Fehler:', bad)
