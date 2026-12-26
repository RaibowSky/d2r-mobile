# iOS keyboard probe

Opens the built-in "Zhuyin – Dynamic" keyboard in the iPhone simulator, touches it, and records what appears.
Black-box observation only: no decompiling, no reading of iOS system files. Unrelated to the rest of this repository.

1. `ProbeUITests/test1Settings` adds the keyboard and selects Dynamic (works, iOS 26 simulator, English UI).
2. `MeasureTests` prints one `DATA|` line per measurement. Not yet run; it may need small fixes.

3. `SecondRoundTests` (BackspaceTests.swift) covers Delete, suggestions, toneless typing and more sentences. Its `DATA|` lines are JSON; save them unchanged in `results/round2.jsonl`.

Results go in `results/`: `data.csv` (the DATA lines), `environment.txt`, `notes.md`, screenshots in `results/screenshots/`.
