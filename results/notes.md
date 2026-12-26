# Zhuyin Dynamic probe

Black-box taps and slides on the iPhone 17 simulator. Each measurement is the text left in the editor, or the candidate bar label.

## Environment

Xcode 26.6 is not installed on this Mac. The build and the simulator runs used Xcode 27.2 with an iPhone 17 simulator on iOS 26.5. `ConnectHardwareKeyboard` was off. Details are in `environment.txt`.

General → Keyboard in Settings stayed blank. `test1Settings` opened Keyboard Settings from a long press on Next keyboard. The installed list then showed `Chinese, Traditional – Zhuyin`, and the layout page listed Standard, Grid, and Dynamic. After the runs, the simulator still reported the last keyboard as `zh_Hant-Zhuyin@sw=ZhuyinDynamic`.

## What changed

- `test1Settings` uses the keyboard-switcher path when General → Keyboard does not show the Keyboards row, and it selects the Dynamic layout.
- The bulk accessibility snapshot sometimes omitted keys that were on screen. `MeasureTests` looks those labels up directly. The third-tone key is labeled `三聲、`; that frame is also stored as `ˇ`.
- A missing key now writes a `DATA` line and continues, so one lookup failure does not stop the rest of the run. No key was missing in the recorded runs.
- A plain view, launched with `-calibrate`, records touch-down and touch-up time and position for the same press-and-drag call `testA` uses.
- `testKeyCenters` taps each visible key centre once. It is a check, and its lines are not in `data.csv`.

The slide distances, requested durations, border steps, gap offsets, and sentences are the ones already in `MeasureTests`.

## Drag speed

The same press-and-drag call was timed on the plain view with `UITouch.timestamp`.

| requested | measured touch-down to touch-up |
| --- | --- |
| 50 ms | 66.6–66.7 ms |
| 100 ms | 116.6–116.7 ms |
| 200 ms | 216.6–216.7 ms |
| 500 ms | 500.0 ms |

The start and end points matched the requested coordinates. The fastest touch measured with this call was 66.6 ms. A requested 50 ms slide lasted about 67 ms, and a requested 100 ms slide lasted about 117 ms. These times were measured on the plain view. The keyboard runs recorded only the wall time of the whole XCTest call, which was about 0.45–0.93 s.

## Key centres

A centre tap on each Zhuyin letter key and each tone key typed that key’s symbol. `ㄊ`, `ㄋ`, and `ㄩ` were tapped separately after one bulk snapshot skipped them. Space on the empty first page inserted a space. Space after `ㄅ` showed `ㄅˉ`. The third-tone key showed `ˇ`. Delete cleared the field.

Some second-page results contained a separator between symbols, for example `ㄅ ㄡ`. `typed()` removes only the ASCII space, so that separator stays in `data.csv`.

## Runs that were repeated

`testA_slides` and `testB_borders` each ran twice. `data.csv` has a `run` column and one `data` column holding the text after `DATA|`.

`testB` run 1 and run 2 produced the same 195 lines.

`testA` typed text differed in three slides. Every other slide typed the same text in both runs. The `call` field, which times the XCTest invocation, differed on 52 of the 80 slides.

| slide | run 1 | run 2 |
| --- | --- | --- |
| `ㄊ`, down 35 pt, requested 50 ms | `ㄧ` | `ㄊ` |
| after `ㄅ`, `ㄠ`, down 35 pt, requested 50 ms | `ㄅㄨ` | `ㄅㄠ` |
| after `ㄅ`, `ㄠ`, down 35 pt, requested 100 ms | `ㄅㄠ` | `ㄅㄨ` |

## (a) Quick slide: key pressed or key released on

A 15 pt slide typed the key that was pressed, in every direction, context, and requested duration, in both runs.

Longer slides often typed the key under the release point. The change depended on both distance and requested duration.

From `ㄆ` toward `ㄇ`:
- 15 pt: `ㄆ` at every requested duration
- 25 pt: requested 50 ms and 100 ms typed `ㄇ`; requested 200 ms and 500 ms typed `ㄆ`
- 35 pt and 50 pt: `ㄇ` at every requested duration

From `ㄊ` downward:
- 15 pt and 25 pt: `ㄊ`
- 35 pt: requested 50 ms typed `ㄧ` in run 1 and `ㄊ` in run 2; the longer requested durations typed `ㄧ` in both runs
- 50 pt: `ㄧ`

After `ㄅ`, from `ㄡ` leftward:
- 15 pt: `ㄡ`
- 25 pt: requested 50 ms typed `ㄠ`; the longer requested durations typed `ㄡ`
- 35 pt and 50 pt: `ㄠ`

After `ㄅ`, from `ㄠ` downward:
- 15 pt and 25 pt: `ㄠ`
- 35 pt: requested 50 ms typed `ㄨ` in run 1 and `ㄠ` in run 2; requested 100 ms typed `ㄠ` in run 1 and `ㄨ` in run 2; requested 200 ms and 500 ms typed `ㄨ` in both runs
- 50 pt: `ㄨ`

After `ㄒ`, from `ㄩ` leftward:
- 15 pt: `ㄩ`
- 25 pt: requested 50 ms typed `ㄨ`; the longer requested durations typed `ㄩ`
- 35 pt and 50 pt: `ㄨ`

## (b) Border between neighbouring keys

The accessibility frames of the measured neighbours touch, so the midpoint of the gap and the shared edge are the same line. Taps stepped by 3 pt, so each border is known only to that step.

On both runs, every horizontal pair typed the first key at step -3 and the second key at step 0. That places the horizontal border between 3 pt before the shared edge and the shared edge.

The vertical pairs `ㄉ`/`ㄑ` and `ㄐ`/`ㄕ` typed the upper key at step -6 and the lower key at step -3. That border is 3 to 6 pt above the shared edge.

The vertical pair `ㄠ`/`ㄧ` typed `ㄠ` at step -3 and `ㄧ` at step 0, the same step pattern as the horizontal pairs.

## (c) Border after different preceding letters

The switch step stayed the same when the preceding letters changed:

- `ㄨ`/`ㄩ` after `ㄅ`, `ㄐ`, and `ㄌ`: first key through step -3, second key from step 0
- `ㄧ`/`ㄨ` after `ㄅ` and `ㄓ`: same
- `ㄠ`/`ㄧ` after `ㄅ` and `ㄓ`: same
- `ㄚ`/`ㄛ` after `ㄅ` and `ㄉ`: same

Both runs agreed.

## (d) Empty space left of ㄢ

`ㄢ` starts at x = 48.3. Offsets are measured from that left edge, at the vertical middle of `ㄢ`.

- Offsets -40, -36, -32, and -28 (x = 8.3 through 20.3) left the prefix `ㄅ` unchanged. Those taps added no symbol, so this measurement does not name an owner for that strip.
- Offsets -24 through +4 (x = 24.3 through 52.3) typed `ㄢ`.

`ㄢ` therefore received taps from 24 pt left of its accessibility frame. The taps 28 to 40 pt left of the frame did not type `ㄢ`.

Left of `ˊ`, offsets -28 through -12 left `ㄅㄚ` unchanged, and offsets -8 through +4 typed `ˊ`.
Right of `˙`, offsets -4 through +4 typed `˙`. Offsets +8 through +28 left `ㄅ`.

## (e) First candidate

The first candidate is the text before the comma in the first candidate cell’s accessibility label.

| sentence typed | first candidate |
| --- | --- |
| 今天晚上要一起吃飯嗎 | 今天晚上要一起吃飯嗎 |
| 我大概再十分鐘就到了 | 我大概在十分鐘就到了 |
| 這個週末你有空嗎 | 這個週末你有空嗎 |
| 明天早上記得帶雨傘 | 明天早上記得帶雨傘 |
| 我已經把錢轉給你了 | 我已經把錢轉給你了 |
| 最近天氣變冷要多穿一點 | 最近天氣變冷要多穿一點 |
| 可以幫我買一杯咖啡嗎 | 可以幫我買一杯咖啡嗎 |
| 下班以後再打電話給你 | 下班以後再打電話給你 |

The editor still showed the Zhuyin reading when the candidate bar was read. Screenshots of the keyboard and of each candidate bar are in `screenshots/`.

## Uncertain

- Touch duration on the keyboard itself was not recorded. The 66.6 ms figure is from the plain view.
- Borders are located only to the 3 pt step.
- The strip 28 to 40 pt left of `ㄢ` produced no new symbol, so its owner was not identified.
- `testC` was run once.
