# Fathom · RF analyser

Fathom is a browser-based RF analyser for NanoVNA vector network analysers and tinySA spectrum analysers: it measures antennas, filters, amplifiers and cables, guides you through the common jobs, and helps find faults. It's one self-contained HTML file with no install, no build step and no external libraries apart from a Google Font.

It talks to the instrument over **Web Serial**, so it needs **Chrome or Edge on a computer** with the instrument plugged in by USB. With no instrument connected, it runs on built-in demo data, so you can try everything offline.

## Running it

Download `index.html` and open it in Chrome or Edge, then press **Connect NanoVNA**. Opening the file locally is the most reliable way: file downloads and folder pickers work there.

If GitHub Pages is turned on for this repository (Settings → Pages → deploy from the `main` branch), the app is also served at `https://shaun-greenwood.github.io/Fathom/`.

## Quick tasks

The start page is laid out for a phone and offers four guided measurements. Each one first scans the instrument's whole frequency range quickly, then zooms in on the part that matters.

| Task | What it shows |
|---|---|
| Antenna VSWR | Where the antenna is better than 2:1 (or 1.5:1, or 3:1), with a button for each band it finds |
| Antenna match | Impedance on a Smith chart, resistance and reactance against frequency, resonances, and two L-network matching options |
| Cable fault finder | Cable length and the distance to every joint or damaged spot, from a long-reach scan followed by a sweep sized to the cable |
| Bandwidth | Filter or amplifier edges, centre, Q and gain or loss, with a button for each passband and an optional "Look near" frequency |

Each task can keep its own calibration, made with the **Calibrate** button. If it has none, it uses the model's default calibration.

## Full console

- **NanoVNA:** settings are grouped in the same style as the spectrum analyser.
  - Frequency: start/stop or centre/span. With a TDR plot showing, it also gives the distance the sweep reaches and its resolution. Enter From and To distances (in metres) and the app picks the start, stop, points and segments for a good balance of resolution and sweep time, and plots just that stretch.
  - Measurement: S11 or S21.
  - Sweep: points, up to 16 stitched segments (with a note on the extra sweep time), and averaging over 2–16 sweeps.
  - Calibration: opens the calibration window.
  - Continuous, Single or Hold sweeping.
  - Plots: magnitude, VSWR, Smith chart, TDR (reflections against distance, with cable type and length estimate), phase, unwrapped phase and group delay, in 1 to 4 plots at once.
  - Calibration: software Short/Open/Load plus optional Through, saved and loaded as JSON, with a default calibration for each model.
  - Analysis: pass/fail masks, up to 8 markers with a bandwidth tool, stored traces, and Touchstone import and export.
- **Antenna range** (NanoVNA S21): radiation patterns with a manual turntable.
  - CH0 feeds a fixed source antenna and CH1 receives from the antenna under test. Each capture (Space) stores a whole S21 sweep, so patterns can be viewed at any frequency afterwards.
  - Azimuth and elevation cuts in polar and rectangular plots, with beamwidth, front-to-back and sidelobes.
  - Capturing a cut with the source horizontal and again vertical gives the RHCP and LHCP patterns, the axial ratio and the sense. An optional range check (a linear antenna such as a dipole, H→H and V→V) corrects for the range treating H and V differently.
  - If the antenna's centre can't sit on the rotation axis, enter the offset (cm) and its direction at 0° for each cut: Fathom corrects each reading for the true distance and direction to the source.
  - Setup accepts the band as centre and span, or as start and stop.
  - **Peak = 0°** measures angles from the strongest point of the pattern; the rectangular plots run from −180° to +180° with 0° in the middle.
  - **Setup wizard:** walks through the site, tripods and height, the source antenna, the turntable, cables and chokes, and calibrating the cables, with a diagram for each, then a checklist; it closes once everything is ticked.
  - **Calibrate a reference antenna:** a wizard for finding an antenna's gain by substitution against a known antenna (e.g. a dipole at 2.15 dBi), with two identical antennas, or with three antennas. The result is saved as a reference file (where calibration files are saved) and added to the Gain reference list under Setup.
  - **Absolute gain:** choose a reference from the list. Either it is the source antenna (gain from the Friis equation, needing the range cables calibrated), or it sits on the turntable for the range check (substitution, more accurate). Plots and results then read in dBi or dBic.
  - **Circular polarisation sense:** Fathom's RHCP/LHCP follow the IEEE convention when the source is turned from horizontal to vertical clockwise, seen from behind the source (with the range check, the antenna used for it is what decides, turned the same way). A **sense check** with a linear antenna tilted 45° confirms the setup from the phase alone and says whether Swap should be on, with no antenna of known sense.
  - **Separate range calibration:** the antenna range keeps its own default calibration (for the long test cables), loaded when the range opens, separate from the bench default used in VNA mode.
  - A recapture, range-check capture or drift check that comes out about 180° from the earlier reading at much the same level is flagged as a probably flipped antenna (turned end-for-end), with Undo to restore the earlier capture.
  - Undo, drift check, autosave, session files, and CSV and PNG export. A simulated circularly polarised antenna stands in when no NanoVNA is connected.
- **tinySA spectrum analyser:** settings are grouped like a bench analyser.
  - Frequency: start/stop, centre/span or zero span, plus Low/High input stitching.
  - Amplitude: reference level and scale per division.
  - Bandwidth: RBW, and a VBW that this app applies to the trace in software.
  - Sweep: points, sweep time, smoothing, continuous/single/hold, and clear/write, max hold, min hold or averaging.
  - A waterfall shows recent sweeps.
- **tinySA signal generator:** modulation and sweep.
- **Colour schemes:** Light, Dark, CRT, Terminal, Cyberpunk, Steampunk and Disney.
- **Layout:** on a computer (a window at least 1100 px wide, with a mouse) the plots fill the window and the readouts, markers, stored traces and analysis sit in a scrolling column on the right. Two plots go side by side, and three or four in a 2×2 grid. On a phone or narrow window it's a single column. ☰ → Layout can force either.

## Status

Only part of this has been tested on real hardware. Some instrument commands are still assumptions until they've been tried on a real device:

- NanoVNA text shell: `sweep`, `frequencies`, `data 0/1`, `cal on/off`.
- NanoVNA V2: binary protocol.
- tinySA: `scan` (including zero span, where start equals stop), `rbw`, `trace`, `mode`, `sweeptime`, and the generator commands.

If something doesn't work, the status line shows the instrument's replies, which help track down the problem.

## Icons

The icon is a slate F whose middle bar is a magnitude dip. Everything is in `icons/`, generated by `icons/make-icons.py`:

- `fathom.svg`, `icon-192.png`, `icon-512.png`, `icon-maskable-512.png`: the app icon (desktop shortcut, installed app), listed in `manifest.webmanifest`.
- `apple-touch-icon.png`: iPhone and iPad home screen.
- `fathom-tab*.svg`, `favicon-*.png`: a heavier version for browser tabs. The tab icon follows the chosen colour theme; the app icon stays the brand version, because operating systems keep their own copy once the app is installed.

## Desktop launchers

Fathom is one HTML file, so it runs straight from a folder. The scripts in `launchers/` add a **Fathom** icon that opens it in its own Chrome, Chromium, Edge or Brave window (those browsers support Web Serial; Firefox and Safari don't). Keep the scripts in `launchers/`, next to `index.html` and `icons/`, and run them again if you move the folder.

**Linux** (no root needed):

```sh
cd launchers
./install-linux.sh             # adds Fathom to the applications menu
./install-linux.sh --desktop   # also puts an icon on the desktop
./install-linux.sh --uninstall
```

It finds Chrome, Chromium, Edge or Brave (or use `FATHOM_BROWSER=/path/to/browser`), installs the icon, writes `~/.local/share/applications/fathom.desktop`, and warns about the usual connection blockers:

- Your user needs to be in the `dialout` group (`uucp` on Arch) to open the NanoVNA's serial port: `sudo usermod -aG dialout $USER`, then log out and in.
- Snap Chromium (Ubuntu) may need `sudo snap connect chromium:raw-usb`, and can only open files in your home folder. A Flatpak browser usually can't reach serial ports at all.

**macOS**: `./install-macos.sh` makes `~/Applications/Fathom.app`; drag it to the Dock if you like.

**Windows**: in the `launchers` folder run `powershell -ExecutionPolicy Bypass -File install-windows.ps1`. It adds Fathom to the desktop and Start menu, using Chrome if it's installed, otherwise Edge.

All three give Fathom its own browser profile (on Linux, `~/.local/share/fathom/browser-profile`). That makes it a separate window with its own taskbar icon, and keeps its settings, calibrations and serial-port permissions together. Calibrations saved while running Fathom in your normal browser don't carry over: save them to a file there and load them in the launcher's window.

