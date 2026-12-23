# The family template

Every ismoil widget looks and behaves the same way. `check-style.sh` checks the rules a script can
see; the rest are for review. Change a rule here first, then the kit, then the widgets.

## Bar

- Icon and label: `BarIconButton { slotSize: Style.bar.iconSlot }`. Omarchy 4.6 adds the label's width
  itself (`fixedWidth = slotSize + labelExtent`), so a widget never adds it again.
- The bar is as wide as its text: no width reserved for "100%" or "00.0G". Figures use tabular digits.
- No glyph-only buttons on the bar.

## Popup frame

- The popup hangs from `Kit.PopupAnchor { target: button; open: root.opened }`, never from the bar
  button itself: the shell re-centres a popup whenever its anchor moves or changes width (this
  widget's label, or a neighbour's), so an open popup would jump.
- Width: `skin.popupWidth` (420 × text size). A popup that lists apps or processes may use
  `skin.popupWidthWide` (560 × text size). No other number.
- The content is a `Flickable` with `Kit.ScrollFade { anchors.fill: scroller; flick: scroller }` over it.
- One `Column`, `spacing: Style.space(12)`, in this order: `Kit.Header`, cards (`Kit.Section`,
  `Kit.Card`, `Kit.Tile`, `Kit.TileRow`), `Kit.ActionRow`, `Kit.Signature` last.

## Header

- Always `Kit.Header`: the mark is as tall as the NAME's line and the big figure together, level with
  them. The mark and its glyph are the same size in every widget: never size them yourself.
- The big figure is one number. The chip says the state in one word.
- No third line: what explains the figure stands beside it, on its line. A short helper figure goes
  in `aside`, the sentence in `say`; the kit stacks them right of the figure (two lines at most, one
  under an `aside`) and ends them on its baseline. Only a sentence too long for that goes below, so
  keep `say` short ("saved, 14% of tokens", "21 of 31 GB · 9.6 free"). Never `sayBeside: false`,
  never a Text of your own under the Header.
- The header is two lines: the NAME, then the figure with its words. What is about the account or
  the data, not the figure, is not the header's: the plan goes beside the NAME ("CLAUDE · ULTRA"),
  "updated 14:53" on one quiet line (`skin.small`, `skin.dim`) right above `Kit.Signature`. A
  sentence may run below the figure only to say something is wrong or still loading.

- What the bar shows (a label mode) is picked with a `Kit.Segmented` in `Header.nameSide`, on the
  NAME's line right after it, level with the chip; never a row or a button of its own. Its segments
  show what the bar would show ("19.3G", "38%").

## Type and colour

- Sizes only from the Look: `skin.small` (13+), `skin.body`, `skin.strong`, `skin.big`, `skin.hero`,
  `skin.heroLarge`. No pixel numbers in the popup.
- Colours only from the Look (`ink`, `dim`, `accent*`, `good/warn/bad` and their `…Text`): they are
  held to contrast. CAPTIONS are upper case, bold, letter-spaced, `skin.dim`.

## Nothing jumps

- Numbers: `font.features: { "tnum": 1 }`.
- Hover, press and selection change colour, never weight or size: no `font.bold` bound to a state.
- A colour that fades in on hover starts from the same colour with no alpha
  (`Util.alpha(look.surfaceHover, 0)`), never `"transparent"`: that is black with no alpha,
  so the fade passes a dark grey and the button looks pressed before the hover colour.
- A button whose label changes: `sizeSamples` with every label. Buttons side by side: `Kit.ActionRow`,
  not `Flow`, when they fit on one line.
- Text that wraps and ticks: hold its height with `Kit.Steady`; a line that comes and goes keeps its place.
- What appears on hover takes the place of what it replaces (same width), it does not push.
- List rows have one height; icons in a list are `Kit.AppIcon`, one size, no tile behind them
  (the owner: "do not wrap them, just make them bigger").

## Code

- `kit/` is a copy: change it in omarchy-widget-kit and run `./sync.sh <widget>`.
- Check after `omarchy restart shell`, not after a hot reload.
