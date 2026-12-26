# CueGuard

[![CI](https://github.com/wbs777/cueguard/actions/workflows/ci.yml/badge.svg)](https://github.com/wbs777/cueguard/actions/workflows/ci.yml)

MoonBit library for comparing SRT and WebVTT timelines without assuming a one-to-one mapping between subtitle cues. It reports missing **time coverage**, not translation accuracy. It never rewrites media or subtitle files.

双语字幕交付前，用原文时间轴找出译文可能漏掉的时段。原文一句可能被拆成两句，几句也可能合并。工具先合并译文各段的时间范围，再计算每条原文实际被覆盖的毫秒数。即使译文片段互相重叠，也不会重复计时。报告只输出段落位置、时间和状态，不包含字幕正文。

## Try it

Use the [official MoonBit toolchain](https://www.moonbitlang.com/download/). Tested with moon 0.1.20261218 and Node 22+. No third-party runtime packages.

```sh
git clone https://github.com/wbs777/cueguard.git
cd cueguard
moon check
moon build
moon test
moon test --target js
moon run cmd/demo
```

The demo splits the first translation into two cues and omits the second. With an explicit target shift of −400 ms, expect the following tab-separated rows.

```text
cue  start_ms  end_ms  covered_ms  gap_ms  status
1    0         1000    1000        0       covered
2    2000      3000    0           1000    missing
```

In this tiny example two shifts are equally good. The estimator reports the tie instead of choosing one. A human needs to listen before applying a correction.

### Offline browser tool

```sh
moon build --target js --release
node scripts/bundle.mjs
```

Open `dist/cueguard.html` locally. Paste tracks or load UTF-8 files (8 MiB each). Select per-cue coverage, bidirectional gaps, single-track warnings (500/80 ms), or local drift (60 s windows). The browser demo is a different three-cue example with one missing cue. Try −400 and export the TSV. Text stays on the device. The bundle uses a data module and needs a modern browser. No web server or account required.

### Local CLI

After the release JS build above, run from the repository root. Provide UTF-8 files up to 8 MiB each. A report goes to stdout, errors to stderr with exit status 2. The final arguments below are milliseconds. No files are modified by these commands.

```sh
node scripts/check.mjs report original.srt translation.vtt -400
node scripts/check.mjs gaps original.srt translation.vtt 0
node scripts/check.mjs drift original.srt translation.vtt 60000
node scripts/check.mjs timing original.srt 500 80
node --test scripts/*.test.mjs
```

### Batch triage

`node scripts/batch.mjs originals translations` pairs exact, case-sensitive filename stems in two directories, ignoring subdirectories and links. A missing or ambiguous partner is reported without guessing. The TSV includes JSON-quoted stems (which may be sensitive) and unmatched milliseconds on each native clock at zero shift. Exit code 0 means equal timing unions throughout, 1 means review, 2 means incomplete or invalid input. An error on one pair does not suppress other pairs. Timing alone cannot certify translation quality.

## API

- `parse_track` auto-detects WEBVTT or SRT. VTT accepts a header followed by a blank line, optional IDs, NOTE blocks, `mm:ss.mmm` or `hh:mm:ss.mmm` and ignores positioning settings. STYLE, REGION and header metadata blocks are unsupported. Mixed formats work in all comparison reports.
- `parse_srt(s)` returns ordered time pairs and an error line. Zero indicates success. UTF-8 BOM, CRLF, LF and multi-line dialogue are accepted. Numbering is syntactic only.
- `drift_report(source, target, window_ms)` searches ±2 seconds at 100 ms steps independently in each non-silent source window (minimum 10 seconds). Baseline and best are covered milliseconds. Only unique winners have a shift. Adjacent changes suggest where to listen for edits. Repeated patterns and very short windows can mislead.
- `timing_report(track, min_duration, min_pause)` checks a single track for short cues, overlaps and positive pauses below the threshold in milliseconds. Zero disables the corresponding threshold. `related_cue` is one-based and points to the earlier cue with the furthest end. Multiple warnings can refer to the same cue.
- `gap_report(original, translation, delta)` lists exact unmatched windows on both sides. Each row uses the native clock of the track in `only_in`. A header alone means the unions agree. `gaps` returns one direction as intervals.
- `coverage(source, target, shift_ms)` returns the number of covered milliseconds per source cue. Positive shifts delay the target. Invalid or unsorted intervals yield None.
- `offsets(source, target, candidates)` maximizes intersection between the **unions** of both tracks. It returns all tied optima and a duration. No overlap produces an empty candidate list. The convenience function `estimate` searches ±2 seconds in 100 ms steps.
- `report(original, translation, delta)` returns TSV or a line-level error. The output cue is a one-based position. `scan` diagnoses nested overlaps within one track, referring to a zero-based owner index.

All times are half-open integer millisecond intervals. Union construction is linear for sorted tracks. Prefix sums on the target union and two binary searches per source cue bound coverage to O(m + n log(m + 1)) even for nested cues. Candidate scoring on disjoint unions takes O(c × (n + m)) plus tie deduplication. The browser report and estimator limit each input to 10,000 cues. The tests include an independent 46,080-case occupancy oracle plus regressions for adjacency, nesting, bad clocks, split/merged cues, ties and shifts.

## Limits and provenance

For SRT, require numeric IDs, two-digit hours (00–99), comma milliseconds, ascending starts and blank lines between cues. No style positioning, malformed timestamps or dialogue lines containing the arrow token. An offset cannot model speed changes or scene cuts. Unrelated speech at the same time may look fully covered.

Original implementation with AI-assisted coding, documentation and synthetic tests. No customer files or third-party subtitle corpus. See [project rationale](PROPOSAL.md) for scope and remaining validation. MIT, see [LICENSE](LICENSE).
