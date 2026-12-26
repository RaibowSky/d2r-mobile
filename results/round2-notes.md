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
- D2 run 1 and run 2 each wrote 6 `DATA` lines. D3 run 1 and run 2 each wrote 9 `DATA` lines. Neither test saved screenshots.
- `testE` wrote 20 lines. Every word was chosen. The test itself saved no screenshot. The candidate list recorded for `今天` matched the earlier check screenshot: `今天`, `今天下午`, `金天`, `金`, `今`, `津`, `斤`. The suggestion bar recorded after choosing `今天` matched the D1 run 2 after-`今天` screenshot for the visible items `的`, `是`, `晚上`, `在`, `我`, `早上`, `下午`. The recorded bar also included `有`.
- A live simulator screenshot taken during `testE` showed the editor after clear, with the default bar `我`, `你`, `我們`, `覺得`, `今天`, `這`, `那`. That frame was not one of the recorded suggestion bars.
- `testF` wrote 8 lines. Every `problem` field was empty. The toneless screenshots matched the recorded bars for the visible candidates. After those inputs, the keyboard was on the second page.
- `testG1` wrote 35 lines. Screenshots taken during that run matched the recorded bars for `女朋友四月過生日` (`女朋友四月過生日`, `女朋友`, `女`, `釹`, `籹`), `明天下午三點開會` (`明天下午三點開會`, `明天下午`, `明天`, `名`), and `這家餐廳要先訂位` (`這家餐廳要先訂位`, `這`, `這家`, `浙`, `柘`).
- After a wake, the iPhone 17 stayed on the Apple logo. It was shut down, erased, and booted again. The booted runtime path in the test log was iOS 26.5 build 23F77. The home screen was visible after that boot.
- The first `ProbeUITests/test1Settings` run after the erase logged `settings-keyboard-blank`, then began launching Probe, and was stopped by the 420 second timeout. No `DATA` line was produced.
- A later `test1Settings` run also logged `settings-keyboard-blank`, then `no switcher key` and `settings-fail`. XCTest reported that run as passed in 103.589 seconds. After it, the simulator showed the home screen. `AppleKeyboards` and `KeyboardLastUsed` did not exist.
- Device Hub listed `Simulate Hardware Keyboard` as checked while the iPhone 17 window was not in front. After the iPhone 17 window was brought forward, that menu item was clicked. A later read of the same menu item showed no check mark. `ConnectHardwareKeyboard` read as 0.
- Another `test1Settings` run after that menu change logged `settings-keyboard-blank`, then `no switcher key` and `settings-fail`. XCTest reported that run as passed in 67.053 seconds. The home screen was visible afterward. `AppleKeyboards` and `KeyboardLastUsed` still did not exist.
- `testG2` was not started. By 9:48 PM PST on December 25, 2026, `testG2` had produced no `DATA` line. `results/round2.jsonl` still has 101 lines, including 35 sentence lines from `testG1`, and no `testG2` lines. No `testG2` screenshot was saved.
