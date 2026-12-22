#!/usr/bin/env python3
"""Erzeugt app/consts.inc: Konstanten und Umrechnungsfaktoren im FN-Format
des Rechners (64-Bit-Mantisse, Wert = M/2^64 * 2^E), und app/layout.inc.
Englische Ausgabe: RECHNER_LANG=en RECHNER_APP=out/app_en (Einheitennamen
aus units.EN_NAMES)."""
import os, sys
# mpmath rechnet mit 200 Bit Genauigkeit; so sind die 64-Bit-Konstanten
# auf das letzte Bit richtig gerundet.
from mpmath import mp, mpf, pi, e, log, sqrt, tan
mp.prec = 200
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
from units import CATEGORIES, EN_NAMES
# Sprache und Zielordner kommen aus build.sh (Umgebungsvariablen)
LANG = os.environ.get('RECHNER_LANG', 'de')
APP = os.environ.get('RECHNER_APP', os.path.join(here, '..', 'app'))
# englische Ausgabe: Kategorie- und Einheitennamen ersetzen
if LANG == 'en':
    for c in CATEGORIES:
        c['name'] = EN_NAMES[c['id']]
        for u in c['units']:
            u['name'] = EN_NAMES.get(c['id'] + '.' + u['id'], u['name'])


def enc(x):
    """Zahl -> sechs Wörter im FN-Format von fmath.inc:
    m0..m3 (Mantisse, normiert 0,5 <= m < 1, oberstes Bit gesetzt),
    Exponent, Vorzeichen (0 oder 80h)."""
    x = mpf(x)
    if x == 0:
        return [0, 0, 0, 0, 0, 0]
    sg = 0x80 if x < 0 else 0
    x = abs(x)
    ex = int(mp.floor(mp.log(x, 2))) + 1
    m = x / mpf(2) ** ex
    while m >= 1:
        m /= 2; ex += 1
    while m < 0.5:
        m *= 2; ex -= 1
    M = int(mp.nint(m * mpf(2) ** 64))
    if M >= 1 << 64:
        M >>= 1; ex += 1
    return [M & 0xffff, (M >> 16) & 0xffff, (M >> 32) & 0xffff, M >> 48, ex & 0xffff, sg]


def trunc_bits(x, bits):
    """x auf 'bits' signifikante Bits abschneiden (für hi/lo-Zerlegung)."""
    x = mpf(x)
    ex = int(mp.floor(mp.log(x, 2))) + 1
    q = mpf(2) ** (bits - ex)
    return mp.floor(x * q) / q


def line(name, x):
    """eine Assemblerzeile 'name: dw ...' für die Konstante x"""
    w = enc(x)
    return '%s: dw 0x%04x,0x%04x,0x%04x,0x%04x,0x%04x,0x%04x' % (name, *w)


# ln 2 und π/2 je in einen kurzen Teil (hi) und den Rest (lo): x - k*hi
# ist dann exakt, k*lo nur eine kleine Korrektur (Bereichsreduktion bei
# exp und sin/cos ohne Genauigkeitsverlust).
ln2 = log(2)
ln2hi = trunc_bits(ln2, 40)
pio2 = pi / 2
pio2hi = trunc_bits(pio2, 32)
# alle benannten Konstanten (Name im Assembler, Wert)
C = [
    ('c_one', 1), ('c_two', 2), ('c_half', mpf(1) / 2), ('c_ten', 10),
    ('c_0p4', mpf('0.4')), ('c_20', 20), ('c_23', 23), ('c_90', 90),
    ('c_100', 100), ('c_3', 3), ('c_expmax', 11000),
    ('c_ln2hi', ln2hi), ('c_ln2lo', ln2 - ln2hi), ('c_invln2', 1 / ln2),
    ('c_invln10', 1 / log(10)), ('c_ln10', log(10)), ('c_sqrth', sqrt(mpf(1) / 2)),
    ('c_pi', pi), ('c_pio2', pio2), ('c_pio2hi', pio2hi), ('c_pio2lo', pio2 - pio2hi),
    ('c_twoopi', 2 / pi), ('c_pi180', pi / 180), ('c_d180pi', 180 / pi),
    ('c_pi6', pi / 6), ('c_sqrt3', sqrt(3)), ('c_tan15', tan(pi / 12)),
    ('c_e', e), ('c_hln2pi', log(2 * pi) / 2),
    ('c_273', mpf('273.15')), ('c_1p8', mpf('1.8')), ('c_32', 32), ('c_459', mpf('459.67')),
    # Stirling-Reihe, Reihenfolge st1..st9 ist wichtig (gamma_pos)
    ('c_st1', mpf(1) / 12), ('c_st3', mpf(-1) / 360), ('c_st5', mpf(1) / 1260),
    ('c_st7', mpf(-1) / 1680), ('c_st9', mpf(1) / 1188),
]
out = ['; Erzeugt von tools/gen_consts.py - nicht von Hand ändern',
       '; Konstanten im FN-Format (fmath.inc): dw m0,m1,m2,m3,Exponent,Vorzeichen',
       'align 2']
for n, v in C:
    out.append(line(n, v))
# 10^1, 10^2, 10^4, 10^8 ... 10^4096 für fscale10
out.append('; 10^(2^k) für fscale10')
out.append('c_p10:')
for k in range(13):
    out.append(line('c_p10_%d' % k, mpf(10) ** (2 ** k)))
# Umrechnungsfaktoren: je Einheit Faktor zur Basiseinheit
out.append('; Umrechnungsfaktoren: Wert in Grundeinheit = Wert * Faktor')
out.append('unit_factors:')
for cat in CATEGORIES:
    for u in cat['units']:
        out.append(line('uf_%s_%s' % (cat['id'], u['id']), mpf(u['f'])))
open(os.path.join(APP, 'consts.inc'), 'w').write('\n'.join(out) + '\n')
print('consts.inc: %d Konstanten' % (len(C) + 13))

# ------------------------------------------------------------ layout.inc
# Schriftbreiten, Pillenformen, Tastenlagen und Einheitennamen.
import math
# Zeichenbreiten aus den Helvetica-Maßen (AFM-Datei von matplotlib); URW
# Sans in GeoWorks hat dieselben Breiten. Ohne matplotlib gilt 556.
AFM = None
try:
    import matplotlib
    AFM = os.path.join(os.path.dirname(matplotlib.__file__), 'mpl-data/fonts/afm/phvr8a.afm')
except Exception:
    pass
GLYPH = {}
if AFM and os.path.exists(AFM):
    for ln in open(AFM, encoding='latin1'):
        if ln.startswith('C '):
            parts = dict(p.strip().split(' ', 1) for p in ln.split(';') if p.strip() and ' ' in p.strip())
            GLYPH[parts['N']] = int(parts['WX'])
UNI2NAME = {'ä': 'adieresis', 'ö': 'odieresis', 'ü': 'udieresis', 'Ä': 'Adieresis',
            'Ö': 'Odieresis', 'Ü': 'Udieresis', 'ß': 'germandbls', '°': 'degree',
            '±': 'plusminus', 'µ': 'mu', '÷': 'divide', '·': 'periodcentered'}
import unicodedata
def width_of(ch):
    if ch in UNI2NAME: return GLYPH.get(UNI2NAME[ch], 556)
    if ch in '√π': return 549
    o = ord(ch)
    names = {' ': 'space', '!': 'exclam', '"': 'quotedbl', '#': 'numbersign', '$': 'dollar',
             '%': 'percent', '&': 'ampersand', "'": 'quotesingle', '(': 'parenleft', ')': 'parenright',
             '*': 'asterisk', '+': 'plus', ',': 'comma', '-': 'hyphen', '.': 'period', '/': 'slash',
             ':': 'colon', ';': 'semicolon', '<': 'less', '=': 'equal', '>': 'greater', '?': 'question',
             '@': 'at', '[': 'bracketleft', '\\': 'backslash', ']': 'bracketright', '^': 'asciicircum',
             '_': 'underscore', '`': 'grave', '{': 'braceleft', '|': 'bar', '}': 'braceright', '~': 'asciitilde'}
    digits = ['zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine']
    if ch.isdigit(): return GLYPH.get(digits[o - 48], 556)
    if ch.isalpha() and o < 128: return GLYPH.get(ch, 556)
    return GLYPH.get(names.get(ch, ''), 556)
# Breitentabelle für den GEOS-Zeichensatz (Mac Roman), in 1/250 Geviert
fw = []
for code in range(0x20, 0x100):
    try:
        ch = bytes([code]).decode('mac_roman')
    except Exception:
        ch = '?'
    fw.append(min(255, (width_of(ch) + 2) // 4))

L = ['; Erzeugt von tools/gen_consts.py - nicht von Hand ändern']
L.append('fw_table: ; Breiten (1/250 em) für Zeichen 20h..FFh, Helvetica/URW Sans')
for i in range(0, len(fw), 16):
    L.append(' db ' + ','.join(str(v) for v in fw[i:i + 16]))

def pill_runs(r):
    """Für Höhe 2r: Läufe (dy, höhe, halbbreite) einer abgerundeten Zeile."""
    rows = []
    for dy in range(2 * r):
        c = r - dy - 0.5
        hw = int(round(math.sqrt(max(0, r * r - c * c))))
        rows.append(hw)
    runs = []
    for dy, hw in enumerate(rows):
        if runs and runs[-1][2] == hw and runs[-1][0] + runs[-1][1] == dy:
            runs[-1][1] += 1
        else:
            runs.append([dy, 1, hw])
    return runs
for r in (12, 15, 19):
    runs = pill_runs(r)
    L.append('pill_r%d: db %d' % (r, len(runs)))
    for dy, h, hw in runs:
        L.append(' db %d,%d,%d' % (dy, h, hw))

# Tastencodes (müssen zu den K_...-Werten in app/rechner.nasm passen)
K = {str(i): i for i in range(10)}
K.update({',': 10, '+': 11, '-': 12, '*': 13, '/': 14, '=': 15, 'AC': 16, 'NEG': 17, '%': 18,
          '(': 19, ')': 20, 'mc': 21, 'm+': 22, 'm-': 23, 'mr': 24, '2nd': 25, 'x2': 26, 'x3': 27,
          'xy': 28, 'ex': 29, '10x': 30, 'inv': 31, 'sqrt': 32, 'cbrt': 33, 'yroot': 34, 'ln': 35,
          'log': 36, 'fact': 37, 'sin': 38, 'cos': 39, 'tan': 40, 'e': 41, 'EE': 42, 'rad': 43,
          'sinh': 44, 'cosh': 45, 'tanh': 46, 'pi': 47, 'rand': 48, 'bs': 49,
          'catp': 50, 'catn': 51, 'fromp': 52, 'fromn': 53, 'top': 54, 'ton': 55, 'swap': 56})
ST_NUM, ST_FN, ST_OP, ST_SCI, ST_SMALL = 0, 1, 2, 3, 4
# Standardansicht: 4 Spalten x 5 Reihen rechts, ab x=232, y=58,
# Raster 46 x 44, Tasten 38 groß (0 doppelt breit)
std_rows = [['AC', 'NEG', '%', '/'], ['7', '8', '9', '*'], ['4', '5', '6', '-'],
            ['1', '2', '3', '+'], ['0', None, ',', '=']]
def style(k):
    """Tastenstil (Farbe) wie ST_... in rechner.nasm"""
    if k in ('AC', 'NEG', '%'): return ST_FN
    if k in ('/', '*', '-', '+', '='): return ST_OP
    if k in K and K[k] <= 10: return ST_NUM
    return ST_SCI
def emit(name, entries):
    """Tastentabelle: Anzahl, dann je Taste dw x,y / db Breite,Höhe,Code,Stil"""
    L.append('; %s: Anzahl, dann je Taste x,y (Wort), Breite, Höhe, Code, Stil' % name)
    L.append('%s: db %d' % (name, len(entries)))
    for x, y, w, h, k, st in entries:
        L.append(' dw %d,%d' % (x, y))
        L.append(' db %d,%d,%d,%d' % (w, h, K[k], st))
std = []
for ri, row in enumerate(std_rows):
    for ci, k in enumerate(row):
        if k is None: continue
        x, y = 232 + 46 * ci, 58 + 44 * ri
        w = 84 if k == '0' else 38
        std.append((x, y, w, 38, k, style(k)))
# wissenschaftliche Ansicht: 10 Spalten x 5 Reihen, Raster 40 x 34,
# Tasten 36 x 30
sci_rows = [['(', ')', 'mc', 'm+', 'm-', 'mr', 'AC', 'NEG', '%', '/'],
            ['2nd', 'x2', 'x3', 'xy', 'ex', '10x', '7', '8', '9', '*'],
            ['inv', 'sqrt', 'cbrt', 'yroot', 'ln', 'log', '4', '5', '6', '-'],
            ['fact', 'sin', 'cos', 'tan', 'e', 'EE', '1', '2', '3', '+'],
            ['rad', 'sinh', 'cosh', 'tanh', 'pi', 'rand', '0', None, ',', '=']]
sci = []
for ri, row in enumerate(sci_rows):
    for ci, k in enumerate(row):
        if k is None: continue
        x, y = 12 + 40 * ci, 106 + 34 * ri
        w = 76 if k == '0' else 36
        sci.append((x, y, w, 30, k, style(k)))
# Umrechnen: Standardtasten plus < > je Zeile und Knopf Tauschen
conv = list(std) + [
    (8, 74, 24, 24, 'catp', ST_SMALL), (194, 74, 24, 24, 'catn', ST_SMALL),
    (8, 120, 24, 24, 'fromp', ST_SMALL), (194, 120, 24, 24, 'fromn', ST_SMALL),
    (8, 188, 24, 24, 'top', ST_SMALL), (194, 188, 24, 24, 'ton', ST_SMALL),
    (63, 250, 100, 24, 'swap', ST_FN)]
emit('lay_std', std); emit('lay_sci', sci); emit('lay_conv', conv)

# Kategorien und Einheiten (Namen im GEOS-Zeichensatz, nullterminiert)
def macs(s):
    return ','.join(str(b) for b in s.encode('mac_roman')) + ',0'
L.append('cat_count equ %d' % len(CATEGORIES))
L.append('cat_table: ; name, erste Einheit, Anzahl, Temperatur?')
gi = 0
for c in CATEGORIES:
    L.append(' dw cat_n_%s,%d' % (c['id'], gi))
    L.append(' db %d,%d' % (len(c['units']), 1 if c['id'] == 'temp' else 0))
    gi += len(c['units'])
L.append('unit_names:')
for c in CATEGORIES:
    for u in c['units']:
        L.append(' dw un_%s_%s' % (c['id'], u['id']))
for c in CATEGORIES:
    L.append('cat_n_%s: db %s' % (c['id'], macs(c['name'])))
    for u in c['units']:
        L.append('un_%s_%s: db %s' % (c['id'], u['id'], macs(u['name'])))
open(os.path.join(APP, 'layout.inc'), 'w').write('\n'.join(L) + '\n')
print('layout.inc: %d Tasten (Standard), %d (Wissenschaftlich), %d Einheiten' % (len(std), len(sci), gi))
