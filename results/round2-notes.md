# Round 2

Black-box runs on the iPhone 17 simulator, iOS 26.5. Zhuyin – Dynamic was already the last keyboard. The software keyboard was on screen.

## What changed

- `BackspaceTests.swift`, `Sentences.swift`, and `App.swift` compiled without edits.
- `MeasureTests.setUp` failed twice before any `DATA` line. The key snapshot asked for element index 29 after `space`, and that key was missing. `frames()` now looks up the typed keys by label. Inputs, words, sentences, and durations were left as they were.
- The first-tone tap in `type(_:)` used `kit.final[" "]` and then `keys["space"].frame`. `frames()` now also stores the space-bar frame from identifier `space` under both `" "` and `""`. `type(_:)` taps the centre of that frame, taken once on the second page during setUp. After this change, typing `ㄐㄧㄣ` and one space tap left `ㄐㄧㄣˉ` in the editor, and `ㄐㄧㄣ ㄊㄧㄢ` offered `今天` as the first candidate. The check screenshots matched those editor and bar readings. The space key label observed in that check was `" "`, identifier `space`.
- The Delete key was found as identifier `delete`. Taps changed the editor text.
- Candidate cells were read from `collectionViews.cells`. For D1 run 1, the recorded bar matched the screenshots for `我們`, `你好嗎`, and `覺得`, both after the word was chosen and after the first Delete. After `我們` was chosen, the bar on screen was empty, and the recorded bar was empty.

## Failed or not measured

- The first D1 launch did not start the test runner. The simulator reported the runner as Busy. No `DATA` line was produced.
- The next two D1 runs failed in `setUp` as described above. No `DATA` line was produced.
- D1 run 1: `今天` was not offered. The recorded bar was `金`, `近`, `進`, `僅`, `今`, `盡`, `ㄐㄧㄣ`, `緊`. That step was not saved as a screenshot. That run is kept in `round2.jsonl`.
- A later D1 pass finished before the space-bar fix. It was discarded and is not in `round2.jsonl`. No D2, E, F, or G lines were recorded before the fix.
- D1 run 2, after the space-bar fix: `今天` was chosen. The after-`今天` screenshot showed `的`, `是`, `晚上`, `在`, `我`, `早上`, `下午` on the bar. The recorded bar also included `有`, which sat beside the expand control. After the first Delete, the screenshot showed `天`, `年`, `日`, `晚`, `後`, `生`, `夜`, `個`, and a partial last item. The recorded bar was `天`, `年`, `日`, `晚`, `後`, `生`, `夜`, `個`, `年度`.
- On the first-Delete screenshots for `你好嗎` and `覺得` in D1 run 1, the last recorded candidate (`想`, `旅`) was not visible beside the expand control. The other visible candidates matched the recorded bar.
