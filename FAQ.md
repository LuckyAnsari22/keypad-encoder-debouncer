# FAQ — Keypad Encoder & Debouncer Simulator

This file collects common questions, troubleshooting tips, and quick answers for the simulator. If your question isn't listed, open an issue or ask for additional help.

Q: How do I run the simulator?
A: Open `keypad_encoder_debouncer.html` in a modern desktop browser (Chrome, Edge, Firefox). No server or build is required. If localStorage seems blocked, run via a local webserver (e.g., `python -m http.server` in the folder).

Q: Why doesn't priority persist between sessions?
A: The priority order is saved to `localStorage`. If it doesn't persist, your browser might be running with restricted storage for local files or in a private window. Try restarting the browser, allowing site data for file:// pages, or serve the file via a local webserver.

Q: The 7‑segment display shows nothing even when I press keys — why?
A: Only numeric keys (0–9) map to a BCD output that the 7‑segment displays. If the highest-priority pressed key is A/B/C/D/*/#, the encoded_value is undefined for the 7‑segment (display shows blank or -1). Reorder priority so a numeric key is top to test 7‑seg.

Q: How does the Bounce simulation work?
A: When enabled, a simulated key press performs a randomized short sequence of toggles (on/off) before settling to the final value. This mimics real mechanical contact bounce. The debouncer (monostable or clocked) should filter or sample appropriately depending on settings.

Q: How can I change the debounce time?
A: Use the debounce slider in the UI when in MONOSTABLE mode. The slider sets the time (in ms) the raw signal must remain stable before the debounced state is set.

Q: What's recorded in the waveform CSV and how do I analyze it?
A: The CSV contains timestamped samples with raw_0..raw_15 and deb_0..deb_15 columns plus outputs out_D3..out_D0 and encoded_value. Open the CSV in Excel, Google Sheets, or a waveform plotting tool. Filter or plot raw_x vs deb_x to inspect bounce and filtering.

Q: Can I drag-and-drop to reorder priority?
A: Not currently. Use the Up/Down controls. Drag-and-drop is a planned enhancement and can be implemented on request.

Q: Is there an internal waveform viewer?
A: No — currently the simulator records events and exports them as CSV. Adding an on-page waveform canvas with zoom/pan/hover is a planned feature; ask and I'll implement it.

Q: The UI looks different on mobile — is it supported?
A: The layout is optimized for desktop. It will function on mobile but the interface and spacing may not be optimal. For best experience use a desktop browser.

Q: How can I reset to the default priority order?
A: Use the Priority panel's Reset button to restore the default ordering. You may also clear localStorage for the page to remove any saved settings.

Q: I accidentally changed something — how do I restore the original files?
A: If you're using git, revert changes with `git restore` or checkout the last commit. Otherwise, re-download the original single-file HTML provided for the course or request a fresh copy.

Q: Can I export the current priority and scenario for grading?
A: Priority is saved in `localStorage`. You can implement and export a scenario/save function; it's a small enhancement I can add (save JSON export/import) — say the word and I'll add it.

Q: Are there any known browser compatibility issues?
A: The app uses standard DOM APIs and Blob downloads and should work on recent versions of Chrome, Edge (Chromium), and Firefox. Safari and older browsers may have quirks around local file `localStorage` and downloads.

Q: Who designed this simulator and can I reuse it?
A: The simulator is provided for educational use under a permissive license (see README). You're free to adapt it for coursework or personal projects; attribution is appreciated.

Further help
------------
If you hit a bug or want a new feature (waveform viewer, drag/drop priority, SVG gate wiring, scenario save/load), open an issue or ask here and I can implement the change.
