# Rechner für GeoWorks 1 – Version 1.3

Taschenrechner für GeoWorks / Ensemble 1.2 (Kernel 622.3, UI 693.0) nach dem
Vorbild des iPhone-Rechners: runde Tasten, große Anzeige, orange Rechenzeichen.
Native 8086-Anwendung für das Ensemble-1.2-Profil des
[PC/GEOS 1 SDK](https://github.com/dnesbitt142/pcgeos-1-sdk-v2), aufgebaut wie
die Zeichensatz Tabelle (eigenes VisContent-Objekt, echte Menüs, echtes
Hilfefenster wie in GeoZeit).

![Standard](bilder/01-standard.png)
![Wissenschaftlich](bilder/02-wissenschaftlich.png)
![Umrechnen](bilder/03-umrechnen.png)

![Info über Rechner](bilder/04-info.png)
![About Calculator](bilder/05-about-en.png)

*Aufnahmen aus GeoWorks 1.28 (DOSBox).*

## Neu in 1.3

- **Vergrößerbar bis Vollbild:** Die Ansicht wächst mit dem Fenster
  (maximiert = ganzer Bildschirm). Das 420 x 280 große Rechnerfeld wird
  unverzerrt auf die Fenstergröße skaliert (`GrApplyScale`) und mittig
  gesetzt, der Rest wird grau aufgefüllt. Schrift, Tasten und Zeichen
  wachsen mit; die runden Tasten werden in voller Bildschirmauflösung
  gezeichnet und bleiben dadurch auch groß rund. Mausklicks werden auf das
  Feld zurückgerechnet. Nach einer Größenänderung zeichnet der Rechner das
  ganze Feld neu.

![Rechner bildschirmfüllend (GeoWorks 1.28, 640 x 480)](bilder/07-vollbild.png)

## Neu in 1.2

- Das Hilfefenster schließt jetzt auch mit **Esc** (Schließen ist der
  Abbrechen-Knopf des Fensters, wie OK im Info-Dialog).

## Neu in 1.1

- **Datei ▸ Info über Rechner**: das Info-Fenster aus der BeispielApp 2.4
  (echter Dialog, zentrierter Text, JME-Logo, OK-Knopf; Esc oder Enter
  schließen). Es zeigt Name, Version, die drei Ansichten, das Rechenwerk,
  Copyright und Lizenz. Die alte Info-Seite im Rechnerfeld entfällt, das
  Hilfe-Menü enthält nur noch „Hilfe zum Rechner“.
- **Englische Ausgabe „Calculator“** (`CALCULAT.GEO`, Token `RCHE`): Menüs,
  Dialoge, Hilfe, Einheitennamen und englische Schreibweise `1,234,567.89`.
  Beide Ausgaben können nebeneinander installiert sein.

![Calculator (englisch), Ansicht Convert](bilder/06-calculator-en.png)

## Installation

1. GeoWorks sauber beenden.
2. [`release/RECHNER.GEO`](release/RECHNER.GEO) (deutsch) bzw.
   [`release/CALCULAT.GEO`](release/CALCULAT.GEO) (englisch) nach
   `GEOWORKS/WORLD` kopieren.
3. GeoWorks starten und im GeoManager **Rechner** bzw. **Calculator** öffnen.

Deutsch: Token `RECH`, Geode-Name `rechner`. Englisch: Token `RCHE`,
Geode-Name `calculat`. Das Rechnerfeld ist 420 × 280 Punkte groß
und passt damit auch auf VGA (640 × 480); das Fenster startet passend zum
Inhalt (Fenster-Hint 7,2 wie bei Schnecke) und lässt sich bis zum Vollbild
vergrößern; das Feld wächst dann mit.

## Ansichten (Menü Ansicht)

- **Standard:** AC/C, ±, %, ÷, ×, −, +, =, Komma. Links der **Verlauf** der
  letzten sieben Ergebnisse; ein Klick holt ein Ergebnis zurück.
- **Wissenschaftlich:** zehn Spalten wie das iPhone im Querformat:
  `( ) mc m+ m- mr`, `2nd x² x³ xʸ eˣ 10ˣ`, `1/x ²√x ³√x ʸ√x ln log₁₀`,
  `x! sin cos tan e EE`, `Rad sinh cosh tanh π Rand`.
  **2nd** schaltet auf `yˣ 2ˣ log_y log₂` und die Umkehrfunktionen
  `sin⁻¹ cos⁻¹ tan⁻¹ sinh⁻¹ cosh⁻¹ tanh⁻¹`. **Rad/Grad** wechselt das
  Winkelmaß; „Rad“ in der Anzeige heißt Bogenmaß. „M“ zeigt einen belegten
  Speicher.
- **Umrechnen:** Standard-Tastenfeld rechts, links Kategorie, Ausgangs- und
  Zieleinheit (je mit `<` `>`), das Ergebnis orange, **Tauschen** vertauscht.
  Kategorien: Länge, Fläche, Volumen, Gewicht, Temperatur, Tempo, Zeit,
  Daten, Energie, Druck, Winkel (73 Einheiten).
- **Echtfarben (RGB) / 16 Farben:** Voreingestellt sind Echtfarben (RGB mit
  `AH = 80h`, in GeoWorks 1.28 geprüft). „16 Farben“ nimmt die GeoWorks-
  Grundfarben (Orange wird dort braun).

## Rechnen

- Punkt vor Strich, Klammern, Potenzen rechtsassoziativ (2^3^2 = 512).
- Ein zweites Rechenzeichen ersetzt das erste; das wartende ist weiß hinterlegt.
- Wiederholtes = wiederholt die letzte Rechnung; `2 + =` ergibt 4.
- `%`: nach + oder − Prozent vom ersten Wert (200 + 10 % = 220), sonst /100.
- Anzeige mit 9 Stellen (Standard/Umrechnen) bzw. 14 Stellen
  (Wissenschaftlich), deutsche Schreibweise `1.234.567,89` (englische
  Ausgabe `1,234,567.89`), sehr große und
  kleine Zahlen als `6,02e23`. Die Schrift wird bei langen Zahlen kleiner.
- Fehler (Teilen durch 0, tan 90°, ln 0 …) zeigen **Fehler**.
- Bearbeiten ▸ Kopieren legt die Anzeige in die Zwischenablage
  (`g1clip.inc` aus GeoZeit / Zeichensatz Tabelle).

## Tastatur

`0`–`9`, `,` oder `.`, `+ - * /` (auch `x`, `:`), Enter oder `=`, Esc oder
Entf = AC, Rücktaste = letzte Ziffer, Ziffernblock. Außerdem `^` xʸ, `!` x!,
`%`, `( )`, `e` EE, `n` ±, `p` π, `s c t` sin cos tan, `l` ln, `g` log,
`w` √, `q` x², `r` 1/x, `z` Zufall. Tasten-Loslassen wird ignoriert.

## Rechenwerk

`app/fmath.inc` ist ein eigenes Gleitkomma-Rechenwerk in reinem 8086-Code
(kein Koprozessor nötig): 64-Bit-Mantisse, 16-Bit-Exponent (bis etwa 10^±4800).
Grundrechenarten mit Rundung, Wurzel (Newton), eˣ und ln (Reihen mit
Bereichsreduktion), sin/cos/tan (Reduktion mit geteiltem π/2 bzw. exakt in
Grad), atan/asin/acos, Hyperbel- und Areafunktionen (mit log1p), Potenzen
(ganzzahlig durch Quadrieren, sonst über exp/ln), Wurzeln aus negativen Zahlen
bei ungeraden Exponenten, Fakultät exakt bzw. Gammafunktion (Stirling mit
Spiegelung) und eine xorshift-Zufallszahl. `app/fmt.inc` wandelt Zahlen in
deutschen Text und zurück.

Konstanten, Einheitenfaktoren, Tastenlage, Schriftbreiten (URW Sans =
Helvetica-Maße) und die runden Tastenformen erzeugt `tools/gen_consts.py`
(benötigt `mpmath`, für die Schriftbreiten `matplotlib`).

## Geprüft

Im 8086-Emulator (Unicorn) mit dem echten Code, Kernelaufrufe als Attrappe:

- `test/test_math.py`: 150 Zufallsfälle je Funktion gegen mpmath; größter
  relativer Fehler etwa 3·10⁻¹⁹ (Grundrechenarten 5·10⁻²⁰), pow 6·10⁻¹⁸.
- `test/test_fmt.py`: 800 Formatierungen gegen eine Python-Referenz, 0 Fehler.
- `test/test_app.py`: 55 Tastenfolgen (Vorrang, Klammern, =, %, EE, 2nd …).
- `test/fuzz.py`: zufällige Tasten, Mausklicks, Menübefehle und
  Tastaturzeichen in allen Ansichten, mit Stapel- und Registerprüfung.

**In GeoWorks 1.28 getestet:** alle drei Ansichten, Menüs, Hilfefenster, Icon,
Echtfarben und 16 Farben (auch VGA und EGA), Zwischenablage, Tastatur und
Ziffernblock. Der Ziffernblock wird über den Scancode erkannt; ohne NumLock
gehen alle Ziffern außer 3, 5 und 9 sowie dem Komma (die Bild-Tasten und die
mittlere 5 erreichen den Rechner nicht). Version 1.1: Info-Dialog (OK, Esc,
Enter), danach weiter alle Ansichten; englische Ausgabe mit Menüs, Hilfe,
Umrechnen und Zahlenschreibweise.

## Bauen

```sh
SDK=/pfad/zu/pcgeos-1-sdk-v2 ./build.sh      # -> out/RECHNER.GEO und out/en/CALCULAT.GEO
SDK=/pfad/zu/pcgeos-1-sdk-v2 test/run_tests.sh
```

`build.sh` baut beide Sprachen: die englische Ausgabe entsteht aus denselben
Quellen mit `%define LANG_EN` (`app/lang.inc`), englischen Texten in
`tools/postbuild.pl`, `tools/units.py` (`EN_NAMES`) und `tools/help_en.txt`.
Das Logo im Info-Dialog erzeugt `tools/make_logo.py` (aus der BeispielApp).

Python 3 mit `mpmath`, `matplotlib`, `pillow`; für die Tests `unicorn`.

## Lizenz

2026 (c) Johannes Möller, Syhra. Apache-Lizenz 2.0 ([LICENSE](LICENSE)).
