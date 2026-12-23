# Changelog

## 2.9.1

- `ActionButton`, `Segmented`: hover no longer looks pressed for a moment. The fade started from
  `"transparent"`, which is black with no alpha, so it passed a dark grey; it now starts from the
  hover colour with no alpha. STYLE.md and check-style.sh say so.

## 2.9.0

- `Header`: the square and the glyph in it are the same size in every widget. The top line is as
  tall with a switch as without one, and `Glyph.fit` sizes the drawing itself, because icon fonts
  draw some glyphs smaller than others.
- `Header`: the NAME, the switch and the chip share one middle. The NAME used to stand above it.
- `Segmented`: each choice has its own `sample`, so the room around "64%" is the same as around
  "11.1G". The digits stand in the middle of the pill.

## 2.8.3

- `ActionButton` measures the text's advance, not its ink: labels such as «Выгрузить» and
  «Не предлагать» lost their last letters to "…" though there was room.

## 2.8.2

- `Header.nameSide`: the figure starts a little below a switch beside the NAME, not touching it
  ("19,3 ГБ" touched the switch's frame in memory).

## 2.8.1

- `Header.nameSide` never starts above the header's top: a scroller's clip cut the switch's top edge.

## 2.8.0

- `Header.nameSide`: small controls on the NAME's line, right after it, level with the chip. The
  bar's label switch goes there: the header stays two lines, no row of its own. STYLE.md says so.

## Docs (after 2.7.3, no code change)

- STYLE.md: the header is two lines. Plan, account and "updated …" go on a quiet line above the
  Signature; a sentence runs below the figure only for an error or "loading".

## 2.7.3

- `Header`: the mark's size comes from the fonts, not from the laid-out figure: no more
  "Binding loop detected for property width" on the figure (seen in memory).

## 2.7.2

- STYLE.md: the bar's label mode is a `Segmented` in a small "ON THE BAR" section above the buttons,
  not in `Header.trailing`: there it pushed the words to a third line.

## 2.7.1

- `Header`: two lines beside the figure start below the chip instead of running under it (seen in
  phone: "По кабелю: лучшая картинка" under "Кабель"). One line still sits on the baseline.

## 2.7.0

- `Header`: no third line. The `aside` and the sentence stand beside the big figure, stacked, ending
  on its baseline; the sentence wraps there onto two lines (one under an `aside`) and goes below only
  when even that is too little. `sayBeside` is on by default. STYLE.md and check-style.sh forbid
  `sayBeside: false`.

## 2.6.0

- `Segmented`: a small switch of a few choices, one picked; every segment as wide as `sample` or its
  widest label, the picked one changes colour only.
- `Header.trailing`: small controls at the right end of the big figure's line, under the chip.
- STYLE.md: the bar's label mode is picked with a `Segmented` in the header; list icons have no tile.

## 2.5.0

- `PopupAnchor`: the popup keeps the place it opened at; a label that changes width on the bar (its
  own or a neighbour's) no longer moves it. From memory 2.2.3. STYLE.md and check-style.sh require it.

## 2.4.0 — the template

- `docs/STYLE.md`: the family's rules in one place (bar, popup frame, header, type, nothing jumps).
- `check-style.sh <widget>`: checks what a script can see — kit copy, popup width, Header,
  Signature, ScrollFade, Omarchy 4.6 bar width, pixel sizes, bold that follows a state, buttons in a Flow.
- `Look.popupWidthWide` (560 × text size) for popups that list apps or processes.

## 2.3.1

- `Header`: the mark is as tall as the NAME and the figure together and sits level with them, so
  the icon and the text read as one block; the glyph grows with it.

## 2.3.0 — nothing jumps

- `ActionButton.sizeSamples`: the button is as wide as the widest of its labels, so a label that
  changes ("Show details" → "Hide details", "9%" → "10%") moves nothing beside it. Labels use
  tabular figures.
- `StatRow`: a picked row no longer turns its name bold (the name widened and the row jumped);
  `note` puts a quiet word after the name ("×3").
- `Steady`: a height that only grows while the popup is open, for sentences that wrap differently
  as a figure ticks.
- `Header.aside`: a short figure on the big figure's line (time left, "21 of 31 GB").
- `Look.popupWidth`: one popup width for the family (420, scaled with the text).

## 2.1.2

- `Header.sayBeside`: the sentence sits on the figure's line, after it, when it fits there (it may run
  under the chip, which is above that line); otherwise below, as before. Off by default, so other
  widgets do not change.
- `AppIcon.framed`: a real icon sits in a rounded tile of the letter tile's size and corners, so all
  icons in a list have one shape. Off by default.
- `Tile.aside`: a short live figure on the caption's line, right-aligned; it changes nothing else in
  the tile when it changes.
- `Tile.detailLines`: the detail keeps that many lines, so a changing detail does not change the
  tile's height.
- `ScrollFade`: content of a scrolling popup fades into the background at the top (once scrolled)
  and at the bottom (while more is below), instead of a hard cut.

## 2.1.0 — audit

- Rows: `ActionRow` no longer forces its height (a closed popup measured 0 and resized on every open),
  never gives a negative width; `TileRow` is an `ActionRow` with a wider gap; `Card` is a `Section`
  without a caption.
- `Look` uses `Commons.Color`, qualified: QtQuick's own `Color` type shadowed the test stub, so colour
  assertions passed vacuously. They are real now. `Look.line` and `Tile.actionTip` removed (unused).
- `AppIcon` finds the first letter in any script (Ё, Tajik, CJK). `AreaChart` accepts colour names and
  repaints only while `live`. `SegmentBar` no longer leaves a gap for an empty segment.
  `ThemePalette` reads again when the shell's accent changes.

## 2.0.x

- 2.0.4 `Glyph` centres icons on their ink. 2.0.3 rows skip their Repeaters. 2.0.2 the header sentence
  runs under the chip. 2.0.1 `ActionButton` sized from measured text (no polish loop), tests fail on
  polish warnings. 2.0.0 the family look: `Header`, `Section`, `ActionButton`, `ActionRow`, `Signature`.

## 1.2.x

- `TileRow`; theme colours, `Card`, `Tile`, `Chip`, `AreaChart`, `SegmentBar`, `AppIcon`.

## 1.1.0

- `BarChart`: the quiet and the picked columns are both solid 3:1 graphics (`Look.accentSoft` /
  `accentText`); before, the quiet ones were 55% transparent and fell below 3:1 on most themes.
- `Look`: a translucent popup background is judged over the theme's own background, not as if opaque
  (`Contrast.flatten`).

## 1.0.0

First version, extracted from the rtk widget: `Look`, `StatRow`, `BarChart`, `Meter`, `InfoPair`,
`MoreButton`, `Contrast.js` (shared by several widgets until now as copies) and `I18n.js`.
