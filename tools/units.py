# Einheiten für die Umrechnung. f = Faktor zur Basiseinheit (Wert * f = Basis).
# Temperatur ist ein Sonderfall (id 'temp', Umrechnung im Programm).
# In Namen steht ^ für Hochstellung bis zum nächsten Leerzeichen/Ende ('m^2').
def U(i, name, f):
    return {'id': i, 'name': name, 'f': f}

CATEGORIES = [
    {'id': 'len', 'name': 'Länge', 'units': [
        U('mm', 'Millimeter', '0.001'), U('cm', 'Zentimeter', '0.01'),
        U('m', 'Meter', '1'), U('km', 'Kilometer', '1000'),
        U('in', 'Zoll (in)', '0.0254'), U('ft', 'Fuß (ft)', '0.3048'),
        U('yd', 'Yard', '0.9144'), U('mi', 'Meile', '1609.344'),
        U('sm', 'Seemeile', '1852')]},
    {'id': 'area', 'name': 'Fläche', 'units': [
        U('cm2', 'cm^2', '0.0001'), U('m2', 'm^2', '1'),
        U('a', 'Ar', '100'), U('ha', 'Hektar', '10000'),
        U('km2', 'km^2', '1000000'), U('ft2', 'Quadratfuß', '0.09290304'),
        U('ac', 'Acre', '4046.8564224'), U('mi2', 'Quadratmeile', '2589988.110336')]},
    {'id': 'vol', 'name': 'Volumen', 'units': [
        U('ml', 'Milliliter', '0.000001'), U('l', 'Liter', '0.001'),
        U('m3', 'm^3', '1'), U('cup', 'Tasse (US)', '0.0002365882365'),
        U('pt', 'Pint (US)', '0.000473176473'),
        U('galus', 'Gallone (US)', '0.003785411784'),
        U('galuk', 'Gallone (UK)', '0.00454609'),
        U('ft3', 'Kubikfuß', '0.028316846592'), U('bbl', 'Barrel (Öl)', '0.158987294928')]},
    {'id': 'mass', 'name': 'Gewicht', 'units': [
        U('mg', 'Milligramm', '0.000001'), U('g', 'Gramm', '0.001'),
        U('kg', 'Kilogramm', '1'), U('t', 'Tonne', '1000'),
        U('oz', 'Unze', '0.028349523125'), U('lb', 'Pfund (lb)', '0.45359237'),
        U('st', 'Stone', '6.35029318'), U('ztr', 'Zentner', '50')]},
    {'id': 'temp', 'name': 'Temperatur', 'units': [
        U('c', '°C (Celsius)', '1'), U('f', '°F (Fahrenheit)', '1'),
        U('k', 'Kelvin', '1')]},
    {'id': 'speed', 'name': 'Tempo', 'units': [
        U('ms', 'm/s', '1'), U('kmh', 'km/h', '0.27777777777777777777777777778'),
        U('mph', 'mph', '0.44704'), U('kn', 'Knoten', '0.51444444444444444444444444444'),
        U('fts', 'ft/s', '0.3048')]},
    {'id': 'time', 'name': 'Zeit', 'units': [
        U('ms', 'Millisekunde', '0.001'), U('s', 'Sekunde', '1'), U('min', 'Minute', '60'),
        U('h', 'Stunde', '3600'), U('d', 'Tag', '86400'), U('wk', 'Woche', '604800'),
        U('yr', 'Jahr (365 T.)', '31536000')]},
    {'id': 'data', 'name': 'Daten', 'units': [
        U('bit', 'Bit', '0.125'), U('b', 'Byte', '1'), U('kb', 'Kilobyte', '1000'),
        U('mb', 'Megabyte', '1000000'), U('gb', 'Gigabyte', '1000000000'),
        U('kib', 'KiB', '1024'), U('mib', 'MiB', '1048576'), U('gib', 'GiB', '1073741824')]},
    {'id': 'energy', 'name': 'Energie', 'units': [
        U('j', 'Joule', '1'), U('kj', 'Kilojoule', '1000'), U('cal', 'Kalorie', '4.184'),
        U('kcal', 'Kilokalorie', '4184'), U('wh', 'Wattstunde', '3600'),
        U('kwh', 'Kilowattstunde', '3600000')]},
    {'id': 'press', 'name': 'Druck', 'units': [
        U('pa', 'Pascal', '1'), U('hpa', 'Hektopascal', '100'), U('kpa', 'Kilopascal', '1000'),
        U('bar', 'Bar', '100000'), U('atm', 'Atmosphäre', '101325'),
        U('psi', 'psi', '6894.757293168361'), U('mmhg', 'mmHg', '133.322387415')]},
    {'id': 'angle', 'name': 'Winkel', 'units': [
        U('deg', 'Grad', '0.017453292519943295769236907684886127134428718885417'),
        U('rad', 'Radiant', '1'),
        U('gon', 'Gon', '0.015707963267948966192313216916397514420985846996876')]},
]

# Englische Namen (Calculator). Schlüssel: Kategorie bzw. Kategorie.Einheit;
# fehlende Einheiten behalten ihren Namen (m^2, km/h, psi ...).
EN_NAMES = {
    'len': 'Length', 'len.mm': 'Millimeter', 'len.cm': 'Centimeter', 'len.m': 'Meter',
    'len.km': 'Kilometer', 'len.in': 'Inch (in)', 'len.ft': 'Foot (ft)', 'len.mi': 'Mile',
    'len.sm': 'Nautical mile',
    'area': 'Area', 'area.a': 'Are', 'area.ha': 'Hectare', 'area.ft2': 'Square foot',
    'area.mi2': 'Square mile',
    'vol': 'Volume', 'vol.ml': 'Milliliter', 'vol.l': 'Liter', 'vol.cup': 'Cup (US)',
    'vol.galus': 'Gallon (US)', 'vol.galuk': 'Gallon (UK)', 'vol.ft3': 'Cubic foot',
    'vol.bbl': 'Barrel (oil)',
    'mass': 'Weight', 'mass.mg': 'Milligram', 'mass.g': 'Gram', 'mass.kg': 'Kilogram',
    'mass.t': 'Tonne', 'mass.oz': 'Ounce', 'mass.lb': 'Pound (lb)', 'mass.ztr': 'Zentner (50 kg)',
    'temp': 'Temperature',
    'speed': 'Speed', 'speed.kn': 'Knot',
    'time': 'Time', 'time.ms': 'Millisecond', 'time.s': 'Second', 'time.min': 'Minute',
    'time.h': 'Hour', 'time.d': 'Day', 'time.wk': 'Week', 'time.yr': 'Year (365 d)',
    'data': 'Data',
    'energy': 'Energy', 'energy.cal': 'Calorie', 'energy.kcal': 'Kilocalorie',
    'energy.wh': 'Watt-hour', 'energy.kwh': 'Kilowatt-hour',
    'press': 'Pressure', 'press.hpa': 'Hectopascal', 'press.atm': 'Atmosphere',
    'angle': 'Angle', 'angle.deg': 'Degree', 'angle.rad': 'Radian', 'angle.gon': 'Gradian',
}
