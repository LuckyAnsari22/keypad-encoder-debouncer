# Digital Keypad Encoder & Debouncer — Documentation

Version: 1.1
File: `keypad_encoder_debouncer.html` (single-file HTML/CSS/JS)

Overview
--------
This repository contains a single-page, client-side simulator designed for Digital Logic Design labs. It demonstrates:

- CO3 (Combinational): a 16→4 priority encoder that converts pressed keys into a 4-bit BCD output for digits 0–9.
- CO4 (Sequential): debouncing using a monostable timer and a clocked D flip-flop sampling mode.

The simulator focuses on clarity for teaching: visual LEDs, a 7‑segment display, live boolean equation evaluation, gate-level tokens, configurable priority, realistic bounce, and waveform export.

Files
-----
- `keypad_encoder_debouncer.html` — the complete simulator. No build or dependencies; open in a modern browser to run.
- `README.md` — this documentation.
- `FAQ.md` — Frequently Asked Questions (companion file).

Quick start
-----------
1. Open `keypad_encoder_debouncer.html` in a modern desktop browser (Chrome/Edge/Firefox).
2. Click keys or use the keyboard to toggle them. Enable "Simulate bounce" to observe raw bouncing vs debounced signals.
3. Reorder priority using the Priority panel (Up/Down). The top-most item is the highest priority.
4. Switch between MONOSTABLE and CLOCKED modes. In CLOCKED mode use Tick/Auto-clock to sample inputs.
5. Use the waveform recorder and export to CSV for timing analysis.

Features (short)
----------------
- 4×4 keypad with simulated contact bounce
- Configurable 16→4 priority encoder with live boolean equations and gate tokens
- Monostable and Clocked D‑FF debouncing modes
- LED + 7‑segment outputs and raw vs debounced indicators
- Waveform recording and CSV export
- Accessibility: ARIA labels, keyboard navigation, and shortcuts

User Guide — UI map
-------------------
- Keypad: Click or press Enter/Space while focused. Keys show raw and debounced status.
- Bounce: When enabled, presses generate a randomized sequence of rapid transitions before settling.
- Debounce slider: Sets the monostable debounce interval (ms).
- Priority panel: Reorder keys (Up/Down) and Save/Load priority to `localStorage`.
- Mode: MONOSTABLE = automatic debounce timer; CLOCKED = sample on rising clock edge.
- Clock: Manual Tick or Auto mode (set frequency) to generate clock edges in CLOCKED mode.
- Waveform recorder: Start recording, run scenarios, stop, then Export CSV.

CSV format (export)
-------------------
Columns included in the export (one row per recorded sample/event):

- timestamp_ms — ms since recording started
- raw_0 .. raw_15 — raw (pre-debounce) state for each key (0/1)
- deb_0 .. deb_15 — debounced/latched state for each key (0/1)
- out_D3 .. out_D0 — encoder outputs
- encoded_value — decimal or -1 if no mapped key is active

Example header line:
timestamp_ms,raw_0,raw_1,...,raw_15,deb_0,...,deb_15,out_D3,out_D2,out_D1,out_D0,encoded_value

Common scenarios and tests
--------------------------
- Single key: Press a numeric key (0–9) and verify BCD LEDs and the 7‑segment display.
- Bounce filtering: Turn on Bounce, vary debounce time, press a key — observe raw toggles while debounced state stabilizes.
- Priority: Activate multiple keys (multi-press) and confirm the top-priority key is encoded.
- Clocked sampling: In CLOCKED mode, change inputs, then press Tick to sample — output should update only on the tick.
- Waveform inspection: Record a scenario and export CSV; plot in a spreadsheet for grading or analysis.

Implementation notes
--------------------
- Key arrays and variables to inspect in code:
  - rawState[16] — immediate simulated switch states
  - debState[16] — debounced / latched states
  - PRIORITY — array with key order persisted to `localStorage`
  - waveformEvents — recorded snapshots used for CSV export
- Debounce implementation: monostable uses per-key timeouts; clocked mode samples debState on rising clock edges.
- Gate visualization: token-based highlights (lightweight). Replacing with full SVG gates is a recommended extension.

Known limitations
-----------------
- Priority reordering uses Up/Down controls; drag-and-drop is not implemented yet.
- The internal waveform viewer is not implemented — CSV export is provided for external analysis.
- The 7‑segment only maps digits 0–9; letter/symbol keys do not map to BCD by default.

Extending the project
---------------------
- Add a waveform canvas viewer with zoom/pan and hover tooltips.
- Implement drag-and-drop priority reordering.
- Replace gate tokens with animated SVG gates and wiring.
- Add scenario save/load for reproducible lab exercises.

Troubleshooting
---------------
- Blank page / no response: ensure JavaScript is enabled and you are using a modern browser.
- localStorage not persisting: some browsers restrict storage for local files — try loading via a local webserver or permit file storage.

License & credits
-----------------
MIT-style permissive use for educational purposes. No external libraries required.

Contact / next steps
--------------------
Tell me which improvement you want next (waveform viewer, drag/drop priority, SVG gates, lab worksheets) and I will implement it.

Generated: October 28, 2025
