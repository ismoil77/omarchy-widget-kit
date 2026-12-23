import QtQuick
import QtTest
import "../kit" as Kit
import "../kit/Contrast.js" as Contrast

// The kit's components, built in Qt's own engine against a stub of the shell's
// Style/Color/Util. Catches binding errors and layout regressions that Node can't see.
Item {
  id: scene
  width: 420
  height: 600

  Kit.Look { id: skin }
  Kit.Look { id: big; textSize: "Extra large"; animations: false }
  Kit.Look { id: large; textSize: "LARGE" }
  Kit.Look { id: themedLook; themeColors: ({ green: "#879a39", red: "#d14d41", yellow: "#d0a215" }) }

  Component {
    id: sidedHeader
    Kit.Header { look: skin; width: 520; name: "Memory"; value: "38%"; say: "19 of 31 GB"; chip: "calm"
      nameSide: Rectangle { width: 160; height: 24 } }
  }

  TestCase {
    name: "Kit"
    when: windowShown

    // A layout that feeds its own size froze the shell once: any polish loop fails the run.
    function init() { failOnWarning(/polish/) }

    function test_look_type_scale_has_a_floor_and_scales() {
      verify(skin.small >= 13)
      compare(skin.textScale, 1)
      compare(big.textScale, 1.5)
      verify(big.small > skin.small)
      compare(big.fade, 0)
      compare(skin.fade, 240)
    }

    function test_look_colours_reach_contrast_on_the_popup() {
      // Dark ink on a cream popup: AAA for text, dim text still AA, accent fill is a graphic.
      verify(skin.ink.hslLightness < 0.2)
      verify(skin.dim.hslLightness < 0.5)
      verify(skin.accentText.hslLightness < 0.5)
    }

    function test_look_text_size_is_case_insensitive() {
      compare(large.textScale, 1.25)
    }

    Component {
      id: rowComponent
      Kit.StatRow {
        look: skin
        width: 400
        name: "a-very-long-project-name-that-has-to-be-elided-somewhere"
        cells: ["×11170", "1.0M", "21%"]
        cellWidths: [60, 50, 40]
        dimCells: [true, false, true]
        share: 0.5
      }
    }

    function test_statrow_keeps_cells_in_their_columns_and_elides_the_name() {
      var row = createTemporaryObject(rowComponent, scene)
      verify(row !== null)
      compare(row.cellsWidth, 60 + 50 + 40 + 3 * 8)
      verify(row.implicitHeight > 0)
    }

    function test_statrow_share_is_clamped() {
      var row = createTemporaryObject(rowComponent, scene, { share: 7 })
      verify(row !== null)
      row.share = -3
      verify(row.implicitHeight > 0)
    }

    function test_statrow_click_only_when_clickable() {
      var row = createTemporaryObject(rowComponent, scene, { clickable: true })
      var clicks = 0
      row.clicked.connect(function() { clicks++ })
      mouseClick(row, 10, 5)
      compare(clicks, 1)
      var quiet = createTemporaryObject(rowComponent, scene, { clickable: false, y: 100 })
      quiet.clicked.connect(function() { clicks++ })
      mouseClick(quiet, 10, 5)
      compare(clicks, 1)
    }

    Component {
      id: pairComponent
      Kit.InfoPair { look: skin; width: 300; label: "Label"; value: "42" }
    }

    function test_infopair_takes_its_parents_width() {
      var holder = Qt.createQmlObject("import QtQuick; Item { width: 250; height: 30 }", scene)
      var pair = pairComponent.createObject(holder)
      verify(pair.implicitHeight > 0)
      compare(pair.width, 300)
    }

    function test_morebutton_hides_when_empty_and_emits_clicks() {
      var more = createTemporaryObject(Qt.createComponent("../kit/MoreButton.qml"), scene, { look: skin, text: "" })
      compare(more.visible, false)
      more.text = "3 more"
      compare(more.visible, true)
      var clicks = 0
      more.clicked.connect(function() { clicks++ })
      mouseClick(more, 5, 5)
      compare(clicks, 1)
    }

    function test_meter_fraction_is_clamped() {
      var m = createTemporaryObject(Qt.createComponent("../kit/Meter.qml"), scene, { look: big, width: 200, fraction: 5 })
      compare(m.children[0].width, 200)
      m.fraction = -1
      compare(m.children[0].width, 0)
    }

    Component {
      id: chartComponent
      Kit.BarChart {
        look: skin
        width: 400
        values: [0, 5, 10, 2]
        ticks: ["a", "", "", "d"]
        current: 2
      }
    }

    function test_chart_peak_shown_and_hover() {
      var chart = createTemporaryObject(chartComponent, scene)
      compare(chart.count, 4)
      compare(chart.peak, 10)
      compare(chart.shown, 2)
      chart.cursor = 1
      compare(chart.shown, 1)
      chart.cursor = 99
      compare(chart.shown, 2)
      chart.cursor = -1
      chart.current = -1
      compare(chart.shown, -1)
    }

    function test_chart_maps_x_to_a_column() {
      var chart = createTemporaryObject(chartComponent, scene)
      compare(chart.columnAt(-50), 0)
      compare(chart.columnAt(chart.width + 50), 3)
      compare(chart.columnAt(chart.columnWidth * 1.5 + chart.gap), 1)
    }

    function bars(item, found) {
      for (var i = 0; i < item.children.length; i++) {
        var c = item.children[i]
        if (c.objectName === "bar") found.push(c)
        bars(c, found)
      }
      return found
    }

    function test_chart_bars_grow_from_nothing_and_never_pass_the_plot() {
      var chart = createTemporaryObject(chartComponent, scene)
      compare(bars(chart, []).length, 4)
      // Another period brings bigger numbers: no column may be taller than the plot, at any moment.
      chart.values = [900, 1000, 40, 7, 500, 3, 1]
      chart.ticks = ["", "", "", "", "", "", ""]
      var now = bars(chart, [])
      compare(now.length, 7)
      for (var i = 0; i < now.length; i++) verify(now[i].height <= chart.plotHeight)
      tryVerify(function() { return bars(chart, [])[1].height === chart.plotHeight })
      var settled = bars(chart, [])
      for (var j = 0; j < settled.length; j++) verify(settled[j].height <= chart.plotHeight && settled[j].height > 0)
    }

    function test_chart_without_columns_has_no_column_under_the_pointer() {
      var chart = createTemporaryObject(chartComponent, scene, { values: [], ticks: [] })
      compare(chart.columnAt(10), -1)
    }

    function test_chart_signals() {
      var chart = createTemporaryObject(chartComponent, scene)
      var seen = []
      chart.columnHovered.connect(function(i) { seen.push(i) })
      mouseMove(chart, chart.columnWidth * 2.5 + chart.gap * 2, chart.implicitHeight / 2)
      verify(seen.indexOf(2) >= 0)
    }

    function test_chart_readout_wraps_instead_of_cutting_off() {
      var chart = createTemporaryObject(chartComponent, scene, { title: "15:00–16:00", detail: "short", detailSample: "short" })
      var oneLine = chart.implicitHeight
      chart.detailSample = "a very long figures line that cannot fit beside the title in four hundred pixels at all"
      verify(chart.implicitHeight > oneLine)
      chart.detailSample = ""
      compare(chart.implicitHeight, oneLine)
    }

    function test_chart_layout_does_not_follow_the_title_under_the_pointer() {
      var chart = createTemporaryObject(chartComponent, scene, { title: "x", detail: "figures", detailSample: "figures", titleSample: "a title as wide as any of them" })
      var height = chart.implicitHeight
      chart.title = "a much longer title that is on show while the pointer is over another column of this chart"
      compare(chart.implicitHeight, height)
    }

    function test_chart_with_no_data_does_not_divide_by_zero() {
      var chart = createTemporaryObject(chartComponent, scene, { values: [], ticks: [], current: -1 })
      compare(chart.count, 0)
      compare(chart.peak, 0)
      compare(chart.columnWidth, 0)
      compare(chart.shown, -1)
    }

    function test_look_levels_follow_the_palette_and_read_on_the_popup() {
      var plain = skin
      var themed = themedLook
      verify(String(themed.good) !== String(plain.good), "green from the palette")
      // The stub's popup is cream: text colours must be dark enough on it.
      compare(String(themed.background), "#fffcf0")
      verify(Contrast.ratio(String(themed.badText), "#fffcf0") >= 4.5)
      verify(Contrast.ratio(String(themed.warnText), "#fffcf0") >= 4.5)
      verify(Contrast.ratio(String(themed.good), "#fffcf0") >= 3)
      verify(String(themed.surface) !== String(themed.background))
      compare(String(themed.levelFill("bad")), String(themed.bad))
      compare(String(themed.levelText("warn")), String(themed.warnText))
      compare(String(themed.levelFill("anything")), String(themed.good))
    }

    function test_card_and_tile_grow_with_content() {
      var tile = createTemporaryObject(Qt.createComponent("../kit/Tile.qml"), scene, { look: skin, width: 180, caption: "Swap", value: "41%" })
      var bare = tile.implicitHeight
      tile.fraction = 0.4
      tile.mark = 0.9
      tile.detail = "limit 90%"
      tryVerify(function() { return tile.implicitHeight > bare })
      var clicks = 0
      tile.action = "Free up"
      tile.activated.connect(function() { clicks++ })
      tile.activated()
      compare(clicks, 1)
    }

    function test_chip_hides_without_text() {
      var chip = createTemporaryObject(Qt.createComponent("../kit/Chip.qml"), scene, { look: skin, text: "" })
      verify(!chip.visible)
      chip.text = "calm"
      verify(chip.visible)
      verify(chip.implicitWidth > 20)
    }

    function test_segment_bar_sums_and_ignores_bad_values() {
      var bar = createTemporaryObject(Qt.createComponent("../kit/SegmentBar.qml"), scene, { look: skin, width: 300,
        segments: [{ value: 3, color: "red", label: "a" }, { value: -5, color: "blue", label: "b" }, { value: "x", color: "green", label: "c" }, { value: 1, color: "gray", label: "d" }] })
      compare(bar.total, 4)
      verify(bar.implicitHeight > 12)
    }

    function test_area_chart_paints_short_and_empty_series() {
      var chart = createTemporaryObject(Qt.createComponent("../kit/AreaChart.qml"), scene, { look: skin, width: 300, capacity: 10,
        series: [{ values: [0.1, 0.5, 2, -1], color: skin.accentFill, fill: true, label: "mem" }, { values: [], color: skin.bad, dashed: true }] })
      verify(chart.implicitHeight >= chart.chartHeight)
      chart.series = []
      wait(20)
      // A colour given by name paints too, and a chart that is not live is left alone.
      chart.live = false
      chart.series = [{ values: [0.2, 0.4], color: "red", fill: true }]
      wait(20)
      chart.live = true
      wait(20)
    }

    function test_app_icon_falls_back_to_a_letter() {
      var icon = createTemporaryObject(Qt.createComponent("../kit/AppIcon.qml"), scene, { look: skin, name: "chromium", size: 24 })
      compare(icon.implicitWidth, 24)
      verify(icon.tint.a > 0)
      compare(icon.initial, "C")
      icon.name = "  «Ёлка»"; compare(icon.initial, "Ё")
      icon.name = "微信"; compare(icon.initial, "微")
      icon.name = "7zip"; compare(icon.initial, "7")
      icon.name = "…"; compare(icon.initial, "")
    }

    Component {
      id: tileRowComponent
      Kit.TileRow {
        width: 400
        property alias a: tileA
        property alias b: tileB
        Kit.Tile { id: tileA; look: skin; caption: "short"; value: "1" }
        Kit.Tile { id: tileB; look: skin; caption: "tall"; value: "2"; detail: "one\ntwo\nthree"; fraction: 0.5 }
      }
    }

    function test_tile_row_lines_tiles_up_and_shares_room() {
      var row = createTemporaryObject(tileRowComponent, scene)
      tryVerify(function() { return row.a.height > 0 && row.a.height === row.b.height })
      verify(row.b.implicitHeight > row.a.implicitHeight)
      compare(row.a.width, row.b.width)
      row.a.visible = false
      tryCompare(row.b, "width", 400)
    }

    function test_header_shows_name_value_and_chip() {
      var h = createTemporaryObject(Qt.createComponent("../kit/Header.qml"), scene, { look: skin, width: 380, glyph: "x", name: "memory", value: "73%", say: "calm", chip: "ok" })
      verify(h.implicitHeight > 0)
      h.chip = ""
      verify(h.implicitHeight > 0)
    }

    function test_header_puts_the_sentence_beside_the_figure_when_it_fits() {
      var h = createTemporaryObject(Qt.createComponent("../kit/Header.qml"), scene, { look: skin, width: 600, glyph: "x", name: "memory", value: "73%", say: "21 GB used of 31", chip: "ok", sayBeside: true })
      tryVerify(function() { return h.sayIsBeside })
      h.sayBeside = false
      verify(!h.sayIsBeside)
      // Too long for two lines beside the figure: it goes below, as without sayBeside.
      h.sayBeside = true
      h.say = "a sentence much too long to sit beside the figure on one line of this header, nor on two lines of it, however wide the popup is made by the user, so it goes below"
      verify(!h.sayIsBeside)
    }

    function test_tile_detail_lines_keep_its_height() {
      var t = createTemporaryObject(Qt.createComponent("../kit/Tile.qml"), scene, { look: skin, width: 200, caption: "cache", value: "7 GB", detail: "short", detailLines: 2 })
      var h = t.implicitHeight
      t.detail = "a much longer detail that wraps onto two lines and then a third and a fourth"
      compare(t.implicitHeight, h)
      t.detail = ""
      compare(t.implicitHeight, h)
      t.aside = "↓641k/s"
      compare(t.implicitHeight, h)
    }

    Component {
      id: fadeComponent
      Item {
        width: 200; height: 100
        property alias flick: flick
        property alias fade: fade
        Flickable { id: flick; anchors.fill: parent; contentHeight: 400; Item { width: 200; height: 400 } }
        Kit.ScrollFade { id: fade; anchors.fill: flick; flick: flick; size: 20 }
      }
    }

    function test_scroll_fade_shows_only_where_something_is_hidden() {
      var box = createTemporaryObject(fadeComponent, scene)
      compare(box.fade.above, 0)
      compare(box.fade.below, 1)
      box.flick.contentY = 10
      compare(box.fade.above, 0.5)
      box.flick.contentY = 300
      compare(box.fade.above, 1)
      compare(box.fade.below, 0)
    }

    function test_segmented_keeps_one_width_and_reports_the_pick() {
      var seg = createTemporaryObject(Qt.createComponent("../kit/Segmented.qml"), scene, { look: skin, sample: "00.0G",
        options: [{ key: "free", text: "8.9G" }, { key: "percent", text: "71%" }], current: "free" })
      var w = seg.implicitWidth
      verify(w > 0)
      seg.options = [{ key: "free", text: "10.1G" }, { key: "percent", text: "9%" }]
      compare(seg.implicitWidth, w)
      seg.current = "percent"
      compare(seg.implicitWidth, w)
      var spy = createTemporaryObject(spyComponent, scene, { target: seg, signalName: "picked" })
      seg.picked("free")
      compare(spy.count, 1)
    }

    Component { id: spyComponent; SignalSpy {} }

    function test_header_trailing_leaves_room() {
      var h = createTemporaryObject(headerTrailing, scene)
      verify(h.trailingRoom > 0)
    }

    Component {
      id: headerTrailing
      Kit.Header {
        look: skin; width: 500; glyph: "x"; name: "memory"; value: "71%"; chip: "calm"
        trailing: [Kit.Segmented { look: skin; options: [{ key: "a", text: "A" }]; current: "a" }]
      }
    }

    function test_framed_app_icon_keeps_its_size() {
      var icon = createTemporaryObject(Qt.createComponent("../kit/AppIcon.qml"), scene, { look: skin, name: "node", size: 30, framed: true })
      compare(icon.implicitWidth, 30)
      compare(icon.corner, Math.round(30 * 0.28))
    }

    Component {
      id: sectionComponent
      Kit.Section {
        width: 300
        look: skin
        caption: "Apps"
        trailing: [Kit.ActionButton { look: skin; text: "5"; compact: true }]
        Text { text: "row" }
      }
    }

    function test_section_takes_trailing_controls_and_content() {
      var s = createTemporaryObject(sectionComponent, scene)
      tryVerify(function() { return s.implicitHeight > 30 })
    }

    Component {
      id: actionRowComponent
      Kit.ActionRow {
        width: 300
        property alias first: one
        Kit.ActionButton { id: one; look: skin; text: "Send"; primary: true }
        Kit.ActionButton { look: skin; text: "Apply changes now" }
        Kit.ActionButton { look: skin; text: "x"; visible: false }
      }
    }

    Component { id: plainButtonComponent; Kit.ActionButton { look: skin; text: "Plain" } }

    // Hover fades from the clear colour to surfaceHover. The clear colour must be the
    // hover colour itself with no alpha, not black: from black the fade passes a dark
    // grey, and the button looks pressed for a moment.
    function test_button_hover_fades_from_its_own_colour_not_black() {
      var b = createTemporaryObject(plainButtonComponent, scene)
      compare(b.fillColor.a, 0)
      fuzzyCompare(b.fillColor.r, skin.surfaceHover.r, 0.01)
      fuzzyCompare(b.fillColor.g, skin.surfaceHover.g, 0.01)
      fuzzyCompare(b.fillColor.b, skin.surfaceHover.b, 0.01)
    }

    function test_action_row_shares_width_and_buttons_click() {
      var r = createTemporaryObject(actionRowComponent, scene)
      tryCompare(r.first, "width", (300 - r.spacing) / 2)
      var clicks = 0
      r.first.clicked.connect(function() { clicks++ })
      mouseClick(r.first)
      compare(clicks, 1)
      compare(String(r.first.labelColor), "#ffffff")
    }

    function test_signature_reads_like_the_family() {
      var sig = createTemporaryObject(Qt.createComponent("../kit/Signature.qml"), scene, { look: skin, width: 300, widget: "Memory", version: "2.0.0" })
      verify(sig.implicitHeight > 0)
    }

    Component {
      id: repeatedRowComponent
      Kit.ActionRow {
        width: 300
        Repeater { model: 3; delegate: Kit.ActionButton { look: skin; text: "x" } }
      }
    }

    function test_action_row_shares_width_among_repeated_buttons() {
      var r = createTemporaryObject(repeatedRowComponent, scene)
      tryCompare(r, "cell", (300 - r.spacing * 2) / 3)
      tryCompare(r.children[0], "width", r.cell)
    }

    function test_glyph_centres_its_ink() {
      var g = createTemporaryObject(Qt.createComponent("../kit/Glyph.qml"), scene, { width: 40, height: 40, text: "W", pixelSize: 20 })
      tryVerify(function() { return g.ink.width > 0 })
      // The ink's centre lands within a pixel of the item's centre.
      var lbl = g.drawn
      var cx = lbl.x + g.ink.x + g.ink.width / 2
      var cy = lbl.y + lbl.baselineOffset + g.ink.y + g.ink.height / 2
      verify(Math.abs(cx - 20) <= 0.5, "x " + cx)
      verify(Math.abs(cy - 20) <= 0.5, "y " + cy)
    }

    function test_action_button_is_as_wide_as_its_widest_label() {
      var b = createTemporaryObject(Qt.createComponent("../kit/ActionButton.qml"), scene,
                                    { look: skin, text: "Hide", sizeSamples: ["Show all details", "Hide"] })
      tryVerify(function() { return b.implicitWidth > 0 })
      var w = b.implicitWidth
      b.text = "Show all details"
      compare(b.implicitWidth, w)
      b.text = "x"
      compare(b.implicitWidth, w)
    }

    function test_statrow_highlight_does_not_change_the_name() {
      var row = createTemporaryObject(rowComponent, scene, { name: "grep", note: "×3" })
      var name = row.children[2].children[0].children[0]
      var w = name.width
      row.highlighted = true
      compare(name.width, w)
      verify(!name.font.bold)
    }

    Component {
      id: steadyComponent
      Item {
        property alias held: s
        width: 10; height: 10
        Kit.Steady { id: s; value: 10 }
      }
    }

    function test_steady_only_grows_until_hidden() {
      var box = createTemporaryObject(steadyComponent, scene)
      var s = box.held
      compare(s.size, 10)
      s.value = 30
      compare(s.size, 30)
      s.value = 12
      compare(s.size, 30)
      box.visible = false
      compare(s.size, 12)
      box.visible = true
      s.value = 11
      compare(s.size, 12)
    }

    function test_look_has_one_popup_width() {
      verify(skin.popupWidth >= 400)
      verify(big.popupWidth > skin.popupWidth)
    }

    function test_header_aside_and_a_short_sentence_both_stand_beside_the_figure() {
      var h = createTemporaryObject(Qt.createComponent("../kit/Header.qml"), scene,
                                    { look: skin, width: 400, name: "AI", value: "45%", aside: "2h 13m", say: "Max · updated now" })
      verify(h !== null)
      tryVerify(function() { return h.sayIsBeside })
      var tall = h.implicitHeight
      h.aside = "12h 59m"
      compare(h.implicitHeight, tall)
    }

    function test_header_sentence_wraps_beside_the_figure_instead_of_a_third_line() {
      // The rtk case: a big figure and a sentence a bit longer than one line beside it.
      var h = createTemporaryObject(Qt.createComponent("../kit/Header.qml"), scene,
                                    { look: skin, width: 380, name: "rtk", value: "47,9K", say: "сэкономлено, это 14% токенов", chip: "1 234" })
      tryVerify(function() { return h.sayIsBeside })
      var oneRow = h.implicitHeight
      h.say = "сэкономлено"
      compare(h.implicitHeight, oneRow)
      // Three lines' worth: then, and only then, it goes below.
      h.say = "a sentence much too long to sit beside the figure even when it wraps onto two short lines there, so it goes below"
      verify(!h.sayIsBeside)
      tryVerify(function() { return h.implicitHeight > oneRow })
    }

    function test_header_two_lines_beside_the_figure_stay_below_the_chip() {
      // The phone case: a chip, and a sentence that wraps onto two lines beside the figure.
      var h = createTemporaryObject(Qt.createComponent("../kit/Header.qml"), scene,
                                    { look: skin, width: 330, name: "Phone", value: "A32", say: "По кабелю: лучшая картинка. 83 мс", chip: "Кабель" })
      tryVerify(function() { return h.sayIsBeside })
      var chip = h.children[2]
      verify(h.besideTop >= chip.y + chip.height, h.besideTop + " vs " + (chip.y + chip.height))
    }

    function test_header_name_side_sits_on_the_name_line() {
      var plain = createTemporaryObject(Qt.createComponent("../kit/Header.qml"), scene,
                                        { look: skin, width: 520, name: "Memory", value: "38%", say: "19 of 31 GB", chip: "calm" })
      var h = createTemporaryObject(sidedHeader, scene)
      verify(h.nameSideRoom > 160)
      var side = h.nameSide[0]
      verify(side.mapToItem(h, 0, 0).y >= 0)
      // The figure starts below the switch, not under it.
      var row = h.children[1].children[1]
      verify(row.y >= side.y + side.height + 2, row.y + " vs " + (side.y + side.height))
    }

    function test_header_mark_and_glyph_are_the_same_size_in_every_widget() {
      var make = function(glyph, extra) {
        var p = { look: skin, width: 520, glyph: glyph, name: "Memory", value: "38%" }
        for (var k in extra) p[k] = extra[k]
        return createTemporaryObject(Qt.createComponent("../kit/Header.qml"), scene, p)
      }
      var plain = make("M", {}), chip = make("o", { chip: "calm" }), sided = createTemporaryObject(sidedHeader, scene)
      compare(chip.children[0].width, plain.children[0].width)
      compare(sided.children[0].width, plain.children[0].width)
      var side = function(h) { var ink = h.children[0].children[0].ink; return Math.max(ink.width, ink.height) }
      fuzzyCompare(side(plain), plain.children[0].width / 2, 1.5)
      fuzzyCompare(side(chip), side(plain), 1.5)
    }

    function test_header_name_switch_and_chip_share_one_middle() {
      var h = createTemporaryObject(sidedHeader, scene)
      var middle = function(item) { return item.mapToItem(h, 0, item.height / 2).y }
      fuzzyCompare(middle(h.nameSide[0]), middle(h.children[2]), 1)
      fuzzyCompare(middle(h.nameSide[0]), h.topLine / 2, 1)
    }

    function test_segmented_gives_every_label_the_same_room() {
      var seg = createTemporaryObject(Qt.createComponent("../kit/Segmented.qml"), scene, { look: skin, current: "a",
        options: [{ key: "a", text: "11.1G", sample: "00.0G" }, { key: "b", text: "64%", sample: "00%" }] })
      var cells = seg.children[0].children
      var room = function(cell) { return cell.width - cell.children[0].implicitWidth }
      fuzzyCompare(room(cells[0]), room(cells[1]), 1)
      verify(cells[1].width < cells[0].width)
    }

    function test_header_mark_is_as_tall_as_the_name_and_figure() {
      var h = createTemporaryObject(Qt.createComponent("../kit/Header.qml"), scene,
                                    { look: skin, width: 400, name: "Memory", value: "69%", say: "21 of 31 GB", sayBeside: true })
      var mark = h.children[0]
      verify(mark.width >= mark.block - 1, mark.width + " vs " + mark.block)
      verify(mark.width <= mark.block + 2)
      compare(mark.width % 2, 0)
    }
  }
}
