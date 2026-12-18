# Midnight Manifest

A short 2D inspection roguelike in Godot 4.6.3. Check fictional courier
manifests through three shifts. Each seed shuffles paperwork and rolls a
required seal, serial parity, and banned cargo. Approve only when all three
checks pass. Three unshielded errors close the desk. Between shifts one and
two, choose one upgrade: one audit per remaining shift, one absorbed error,
or double pay on future correct stamps.

- **A / D:** approve / reject.
- **1 / 2 / 3:** select an upgrade during the break.
- **I:** use the Registry Lens when available.
- **R:** replay the current seed. **N:** draw a new seed.

The default seed is 3107. In a native build, use `-- --seed=7021` to start a
particular seed. Import `project.godot` into Godot 4.6.3 and press F5. To run
the smoke test, use `godot --headless --script res://tools/smoke.gd`.

For Web, serve the exported folder over HTTP (such as
`python -m http.server 8000`); don't open the HTML as a file. Original art,
documents, and rules; no external gameplay assets. Export setup and Godot
engine notices were carried over from Borrowed Acres, not game code.
