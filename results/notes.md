# Zhuyin Dynamic probe — partial

Partial results after drag calibration, key-centre taps, the first `testA_slides` run, the first `testB_borders` run, and `testC_candidates`. Second runs of testA and testB are not in this push yet.

## Environment limits

- Requested Xcode 26.6 is not installed. This Mac has Xcode 27.2 only. Measurements used that Xcode with an iPhone 17 simulator on iOS 26.5.
- General → Keyboard in Settings opens a blank page on this simulator. `test1Settings` falls back to the keyboard switcher’s Keyboard Settings row. After that fallback, the installed list showed `Chinese, Traditional – Zhuyin`, and the layout page listed Standard, Grid, and Dynamic. The layout page was left showing those three choices; this run did not separately record which row had the checkmark. The active input mode reported by the simulator was `zh_Hant-Zhuyin@sw=ZhuyinDynamic`.

## What changed

- `test1Settings` opens Keyboard Settings from a long press on Next keyboard when General → Keyboard stays blank, and it looks for the Dynamic layout.
- The key snapshot used by `MeasureTests` sometimes omitted on-screen keys (`ㄊ`, `ㄋ`, `ㄩ` were missing from one bulk query). Missing labels are looked up directly. The third-tone key’s accessibility label is `三聲、`, and that frame is also stored as `ˇ`.
- A plain touch view (`-calibrate`) records touch-down and touch-up time and position for the same press-and-drag call `testA` uses.
- `testKeyCenters` taps each visible key centre once.

## Drag speed

Same call as `testA`, on the plain view. Touch timestamps come from `UITouch.timestamp`.

| requested | actual touch-down to touch-up |
| --- | --- |
| 50 ms | 66.6–66.7 ms |
| 100 ms | 116.6–116.7 ms |
| 200 ms | 216.6–216.7 ms |
| 500 ms | 500.0 ms |

Start and end points matched the requested coordinates. A requested 50 ms slide did not last 50 ms. The fastest duration reached with this call was 66.6 ms. Slides requested as 50–100 ms actually lasted about 67–117 ms.

`testA` still records the requested duration in each `DATA` line, plus the wall time of the whole XCTest call. That call time is about 0.5–0.9 s and is not the touch duration.

## Key centres

Each letter and tone key that was tapped at its centre produced that key’s symbol. `ㄊ`, `ㄋ`, and `ㄩ` were confirmed with separate centre taps after the bulk snapshot skipped them. Space on the empty first page inserted a space. Space after `ㄅ` showed `ㄅˉ`. Delete cleared the field. The third-tone key showed `ˇ`.

Some second-page taps left a separator between the initial and the next symbol, for example `ㄅ ㄡ`. `typed()` only removes the ASCII space, so that separator remains in the recorded text.

## testB run 1

195 border and gap lines are in `data.csv`. Run 2 has not been done yet.

On run 1, every horizontal pair switched between step -3 and step 0. Step 0 is the midpoint of the two key frames. Vertical pairs `ㄉ`/`ㄑ` and `ㄐ`/`ㄕ` switched between step -6 and step -3, so the switch was 3 pt above that midpoint. Vertical `ㄠ`/`ㄧ` switched between -3 and 0.

The same switch steps appeared for `ㄨ`/`ㄩ` after `ㄅ`, `ㄐ`, and `ㄌ`; for `ㄧ`/`ㄨ` after `ㄅ` and `ㄓ`; for `ㄠ`/`ㄧ` after `ㄅ` and `ㄓ`; and for `ㄚ`/`ㄛ` after `ㄅ` and `ㄉ`.

Left of `ㄢ`, offsets -40 through -28 left the prefix `ㄅ` unchanged. Offsets -24 through +4 typed `ㄢ`.
Left of `ˊ`, offsets -28 through -12 left `ㄅㄚ` unchanged. Offsets -8 through +4 typed `ˊ`.
Right of `˙`, offsets -4 through +4 typed `˙`. Offsets +8 through +28 left `ㄅ`, which is what a delete of the unfinished `ㄅㄚ` would show. The delete key sits to the right of `˙`.

## testC candidates

The first candidate cell, taken from the accessibility label before the comma, was:

| sentence | first candidate |
| --- | --- |
| 今天晚上要一起吃飯嗎 | 今天晚上要一起吃飯嗎 |
| 我大概再十分鐘就到了 | 我大概在十分鐘就到了 |
| 這個週末你有空嗎 | 這個週末你有空嗎 |
| 明天早上記得帶雨傘 | 明天早上記得帶雨傘 |
| 我已經把錢轉給你了 | 我已經把錢轉給你了 |
| 最近天氣變冷要多穿一點 | 最近天氣變冷要多穿一點 |
| 可以幫我買一杯咖啡嗎 | 可以幫我買一杯咖啡嗎 |
| 下班以後再打電話給你 | 下班以後再打電話給你 |

Seven first candidates matched the sentence. For `我大概再十分鐘就到了`, the first candidate was `我大概在十分鐘就到了`. The editor still held the Zhuyin reading when the candidates were read; the candidate had not been committed. Screenshots of each candidate bar are in `screenshots/`.

## testA run 1

80 slide lines are in `data.csv` with run `1`. Run 2 has not been done yet. Early reading of run 1, not yet checked against a second run:

- A 15 pt slide stayed on the pressed key in every case and duration recorded.
- Longer slides sometimes typed the key under the release point. For a slide from `ㄆ` toward `ㄇ`, 25 pt at the two shorter requested durations typed `ㄇ`, while 25 pt at 200 ms and 500 ms typed `ㄆ`. At 35 pt and 50 pt every requested duration typed `ㄇ`.
- Other directions showed the same kind of split: short slides kept the pressed key, and some medium slides changed with the requested duration.

These sentences are from run 1 only. They may change after run 2.
