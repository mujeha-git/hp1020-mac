# hp1020-mac 2.0

Natywny sterownik **HP LaserJet 1020** (także 1018 i 1022) dla **macOS na procesorach Apple M** — bez Rosetty, bez Ghostscriptu, bez Homebrew.
*English version below.*

Działanie: `PDF → cgpdftoraster (wbudowany w macOS) → rastertozjs (ten sterownik) → drukarka przez USB`.
Potwierdzone działanie podstawowego druku: HP LaserJet 1020, macOS 26 na Macu z procesorem M (wersja 1.0). Opcje dodane w 2.0 (rodzaj papieru, rastrowanie, ustawienia domyślne) czekają na potwierdzenie na sprzęcie.

---

## 🇵🇱 Instalacja

**Wymagania:** Mac z procesorem M (Apple Silicon), macOS 14 lub nowszy, drukarka podłączona przez USB.

1. Rozpakuj `hp1020-mac.zip` (dwuklik w Finderze, zwykle w folderze Pobrane).
2. Włącz drukarkę i podłącz ją kablem USB.
3. Otwórz **Terminal** i wpisz (Enter po każdej linii):

   ```
   cd ~/Downloads/hp1020-mac
   sudo sh install.sh
   ```

   Terminal zapyta o hasło do Maca. Podczas wpisywania nic się nie wyświetla — to normalne.

4. Jeśli pojawi się komunikat o braku narzędzi deweloperskich (Command Line Tools), wpisz:

   ```
   xcode-select --install
   ```

   zainstaluj je w oknie, które się pojawi, i powtórz krok 3.

5. Wydrukuj dowolny PDF z Podglądu (Cmd+P).

Instalator kompiluje sterownik na Twoim Macu, dodaje drukarkę i ustawia ją jako domyślną. **Firmware wgrywa się automatycznie** przy każdym włączeniu drukarki — HP 1020 nie przechowuje go w pamięci, więc bez tego przyjmowałaby zadania i nic nie drukowała.

**Aktualizacja** do nowszej wersji: rozpakuj nową paczkę i ponownie uruchom `sudo sh install.sh`. Ustawienia drukarki zostaną.

## 🇵🇱 Opcje drukowania

W oknie drukowania (Cmd+P) kliknij **Pokaż szczegóły**, a następnie wybierz z listy sekcję **Funkcje drukarki**.

| Opcja | Nazwa w Terminalu | Wartości |
|---|---|---|
| Format papieru | `PageSize` | `A4` (domyślnie), `A5`, `A6`, `B5`, `Letter`, `Legal`, `Executive`, `Postcard`, `EnvDL`, `EnvC5`, `EnvB5`, `Env10`, `EnvMonarch` |
| Rodzaj papieru | `MediaType` | `Plain` (domyślnie), `Light`, `Recycled`, `Heavy`, `Cardstock`, `Rough`, `Envelope`, `Labels`, `Transparency`, `Vellum`, `Letterhead`, `Preprinted`, `Prepunched`, `Color` |
| Sposób rastrowania | `Halftone` | `Ordered` – tekst i grafika (domyślnie), `Diffusion` – zdjęcia, `Threshold` – sam tekst, najostrzej |
| Gęstość druku | `Density` | `1` (najjaśniej) … `3` (domyślnie) … `5` (najciemniej) |
| Oszczędzanie tonera | `EconoMode` | `False` (domyślnie), `True` |

**Rodzaj papieru ma znaczenie:** drukarka dobiera do niego temperaturę i szybkość utrwalania. Przy kopertach, etykietach i grubym papierze ustaw go zawsze — inaczej toner może się ścierać, a koperty marszczyć.

Przykłady:

```
# Lista wszystkich opcji z aktualnymi ustawieniami (gwiazdka = bieżące)
lpoptions -p HP_LaserJet_1020 -l

# Jednorazowo: zdjęcie, ciemniej
lp -d HP_LaserJet_1020 -o Halftone=Diffusion -o Density=4 zdjecie.pdf

# Jednorazowo: koperta DL
lp -d HP_LaserJet_1020 -o PageSize=EnvDL -o MediaType=Envelope koperta.pdf

# Na stałe dla wszystkich użytkowników: zawsze trochę ciemniej
sudo lpadmin -p HP_LaserJet_1020 -o Density=4

# Na stałe tylko dla Ciebie
lpoptions -p HP_LaserJet_1020 -o Density=4
```

**Druk dwustronny** (drukarka nie ma dupleksu): w oknie drukowania wybierz sekcję **Obsługa papieru** → „Tylko nieparzyste”, wydrukuj, odwróć stos kartek i włóż z powrotem → „Tylko parzyste”.

## 🇵🇱 Gdy coś nie działa

| Objaw | Co zrobić |
|---|---|
| Zadanie „drukuje się”, ale nic nie wychodzi | Firmware się nie wgrał. Wyłącz i włącz drukarkę, poczekaj 10 s. Sprawdź: `tail /var/log/hp1020-mac.log` |
| Drukarka nie pojawia się po instalacji | Włącz ją, podłącz USB bezpośrednio do Maca (nie przez hub) i uruchom instalator ponownie |
| Zadanie kończy się błędem | `tail -50 /var/log/cups/error_log` — szukaj linii z `rastertozjs` |
| Potrzebny dokładny log | `sudo cupsctl --debug-logging`, wydrukuj, potem `sudo cupsctl --no-debug-logging` |

Ręczne wgranie firmware'u: `lp -d HP_LaserJet_1020 -o raw /Library/Printers/hp1020-mac/sihp1020.dl`

## 🇵🇱 Odinstalowanie

```
sudo sh /Library/Printers/hp1020-mac/uninstall.sh
```

---

## 🇬🇧 Installation

**Requirements:** Apple Silicon Mac, macOS 14 or newer, printer connected via USB.

1. Unzip `hp1020-mac.zip` (double-click in Finder).
2. Turn the printer on and connect it via USB.
3. Open **Terminal** and run:

   ```
   cd ~/Downloads/hp1020-mac
   sudo sh install.sh
   ```

   Enter your Mac password when asked (nothing is shown while typing — that's normal).

4. If it says Command Line Tools are missing, run `xcode-select --install`, install them, and repeat step 3.
5. Print any PDF from Preview.

The installer compiles the driver on your Mac, adds the printer and makes it the default. **Firmware is uploaded automatically** every time the printer powers on (the 1020 has no persistent firmware; without it, jobs are accepted but nothing prints).

**Updating:** unzip the newer package and run `sudo sh install.sh` again. Printer settings are kept.

## 🇬🇧 Print options

In the print dialog: **Show Details** → **Printer Features**. Option names for the Terminal are the same as in the Polish table above:

- `PageSize` — A4 (default), A5, A6, B5, Letter, Legal, Executive, Postcard, envelopes DL / C5 / B5 / #10 / Monarch
- `MediaType` — Plain (default), Light, Recycled, Heavy, Cardstock, Rough, Envelope, Labels, Transparency, Vellum, Letterhead, Preprinted, Prepunched, Color. **Set it for envelopes, labels and heavy paper** — the printer adjusts the fuser for it.
- `Halftone` — `Ordered` text+graphics (default), `Diffusion` photos, `Threshold` text only
- `Density` — 1 (lightest) … 3 (default) … 5 (darkest)
- `EconoMode` — toner saving, `False` / `True`

```
lpoptions -p HP_LaserJet_1020 -l                                   # list options
lp -d HP_LaserJet_1020 -o Halftone=Diffusion photo.pdf             # one job
sudo lpadmin -p HP_LaserJet_1020 -o Density=4                      # permanent default
```

Manual duplex: **Paper Handling** → "Odd only", flip the stack, then "Even only".

## 🇬🇧 Troubleshooting

- Job "prints" but nothing comes out → firmware not loaded. Power-cycle the printer, wait 10 s, check `tail /var/log/hp1020-mac.log`.
- Errors → `tail -50 /var/log/cups/error_log` (look for `rastertozjs`). More detail: `sudo cupsctl --debug-logging`.
- Manual firmware upload: `lp -d HP_LaserJet_1020 -o raw /Library/Printers/hp1020-mac/sihp1020.dl`

**Uninstall:** `sudo sh /Library/Printers/hp1020-mac/uninstall.sh`

---

## What's in the package

| File | Purpose |
|---|---|
| `install.sh`, `uninstall.sh` | installer / uninstaller |
| `rastertozjs.c` + `jbig*.c/h`, `zjs.h` | CUPS raster filter (ZjStream + JBIG) |
| `HP-LaserJet-1020-mac.ppd` | printer description with all options |
| `sihp1020.img`, `arm2hpdl.c` | HP firmware image and converter to the uploadable `.dl` |
| `hp1020-firmware.sh`, `pl.hp1020mac.firmware.plist` | launchd service that uploads firmware when the printer appears on USB |

Installed to `/Library/Printers/hp1020-mac/` (not the sealed system volume), PPD to `/Library/Printers/PPDs/Contents/Resources/`.

**Note on future macOS versions:** Apple has deprecated PPD-based printer drivers. They still work on macOS 26; if a future release drops them, this driver will need repackaging as a "Printer Application" (IPP).

## Credits & license

Based on [foo2zjs](https://github.com/koenkooi/foo2zjs) by Rick Richardson and [printer-all](https://github.com/faradayfury/printer-all) (native arm64 filters). Changes in hp1020-mac: working PPD for the 1020 (the upstream one pointed to `foomatic-rip`), install location outside the sealed system volume, 8-bit input with three halftoning modes, A4 auto-detection, paper type and PPD defaults support, automatic firmware upload.

GNU General Public License v2 or later — see `COPYING`. Firmware image © HP.
