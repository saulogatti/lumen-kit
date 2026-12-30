# Changelog

## Unreleased

- The example gallery accepts custom colors: a primary and optional secondary
  and tertiary accents, applied to every component through
  `LumenPalette.fromSeed`.
- **Visible change in light mode:** neutral outlines are darker. Unselected
  `LumenCheckbox`, `LumenRadio`, `LumenSwitch`, and empty `LumenPinField` cells
  reach 3:1 contrast, including in `LumenStyle.flat`. List tiles, tables,
  and other containers that use `outlineAlpha` are also easier to see.
  `outlineAlpha` now caps faint neutral colors at 50% instead of 28%.
  ([#67](https://github.com/saulogatti/lumen-kit/issues/67))
- **Visible change in light mode:** resting and focused field borders are
  darkened when the accent does not reach 3:1 on the surface.
  `enabledBorderAlpha` in `LumenDecorations.input` is now nullable. An explicit
  value is used as given. `LumenSearchBar` now uses the same resting border as
  the other fields.
  ([#67](https://github.com/saulogatti/lumen-kit/issues/67))
- **Visible change in light mode:** `LumenPalette.light()` and light `fromSeed`
  palettes default to the darker `AppColors.successLight` and
  `AppColors.warningLight`, which reach 4.5:1. This also darkens the default
  `LumenRating` stars. Dark defaults and custom colors are unchanged.
  ([#67](https://github.com/saulogatti/lumen-kit/issues/67))
- **Visible change in light mode:** pale accents are darkened where they were
  hard to see, keeping their hue. Text and icons of outline and ghost
  `LumenButton` and `LumenIconButton`, selected `LumenChip`, `LumenStatusChip`,
  `LumenTag`, and `LumenNavigationCard` reach 4.5:1. Borders reach 3:1 on
  buttons, chips, and `LumenQuantityStepper`, and 2:1 on status chips, tags,
  `LumenCard`, `LumenPanel`, `LumenNavigationCard`, and `LumenActionList`.
  This includes an `accentColor` set by the app. `LumenCard.borderOpacity` is
  now nullable. An explicit value is used as given.
  ([#67](https://github.com/saulogatti/lumen-kit/issues/67))
- **Visible change in light mode:** the same correction now covers accent icons
  in fields, tiles, navigation, menus, dialogs, and messages, which reach 3:1.
  Borders of selected and focused items reach 3:1, and those of menus, dialogs,
  sheets, drawers, tooltips, and messages reach 2:1. `borderAlpha` in
  `LumenDecorations.panel` and `LumenDecorations.selectable` is now nullable.
  An explicit value is used as given. Dark mode is unchanged.
- Fixed the mark in `LumenCheckbox` and the active text and icons in
  `LumenSegmentedControl` and `LumenStepper`, which ignored the accent fill in
  light and dark mode. When no text color is readable across the whole
  gradient, the segment and the step soften the gradient.
  ([#67](https://github.com/saulogatti/lumen-kit/issues/67))
- Added `minOpacity` to `LumenStyle.borderAll`, `kLumenControlBorderOpacity`, and
  `Color.trackAlpha`, which keeps slider and progress tracks and stepper
  connectors as light as before.
  ([#67](https://github.com/saulogatti/lumen-kit/issues/67))

## 1.7.0

- Added `LumenGrid`, a scrollable grid that builds cells on demand. Use a
  fixed `crossAxisCount`, or `LumenGrid.extent` to fit as many columns as the
  width allows. It shows `empty` for zero items and takes the same scroll
  options as `LumenList`.
  ([#54](https://github.com/saulogatti/lumen-kit/issues/54))
- Added `LumenGridTile`, the vertical counterpart of `LumenListTile`:
  `leading` on top, then `title` and `subtitle`, with selection glow,
  `accentColor`, and text cut by an ellipsis.
  ([#54](https://github.com/saulogatti/lumen-kit/issues/54))
- Added `LumenSliverAppBar`, an app bar for `CustomScrollView` that scrolls
  with the body. It can stay pinned, float back when the user scrolls up, and
  start at `expandedHeight` with a large title that collapses into the
  toolbar. It pads the status bar and gains a background once content scrolls
  under it.
  ([#54](https://github.com/saulogatti/lumen-kit/issues/54))
- Added seven color presets. `plasma`, `volt`, and `aurora` are intense, like
  the original neon. `peach`, `sky`, `sage`, and `lavender` use pastel accents
  for a calmer look on the same components. `LumenPreset.intense` and
  `LumenPreset.soft` list each group.
  ([#54](https://github.com/saulogatti/lumen-kit/issues/54))
- Added `LumenStyle.vivid`, neon with a stronger glow and thicker, brighter
  borders. It is listed in `LumenStyle.presets`.
  ([#54](https://github.com/saulogatti/lumen-kit/issues/54))
- `LumenAppBar` takes its title and subtitle colors from the active palette,
  so a `LumenScope` with a different brightness from the app theme keeps the
  text readable.
- Added `LumenSliverList` and `LumenSliverGrid`, the sliver versions of
  `LumenList` and `LumenGrid`, with `empty` and `padding`.
  ([#54](https://github.com/saulogatti/lumen-kit/issues/54))
- Added `LumenPanel`, a surface for a group of components with optional
  decorative layers behind the content. `LumenPanelEffect` offers `grid`,
  `dots`, `orb`, `gradientBorder`, and `glow`. Styles without gradients skip
  the orb and draw the plain accent border.
  ([#54](https://github.com/saulogatti/lumen-kit/issues/54))
- `LumenTextField` accepts `textCapitalization`, `autocorrect`, and
  `enableSuggestions`, passed to the inner `TextFormField` with Flutter's
  defaults (`TextCapitalization.none`, `true`, `true`).
  ([#62](https://github.com/saulogatti/lumen-kit/issues/62))

## 1.6.0

- Solid actions and badge labels choose a foreground that contrasts with their
  fill. Material themes honor the palette tertiary color and choose contrasting
  foregrounds for primary, secondary, tertiary, and error colors.

- With only a primary color, `AppTheme.fromSeed` and `LumenPalette.fromSeed`
  now generate a same-hue gradient. The secondary uses 80% of the primary's
  HSL lightness.

- Added `LumenActionList`, a scrollable list that builds rows on demand. Each
  `LumenActionListItem` supports an optional leading icon, a subtitle, and
  up to two icon buttons with accessible labels. The buttons move below
  the text in narrow layouts. Omit `onPressed` to disable an action.
  `primary`, `padding`, and `spacing` configure the list. See the gallery
  for an example. ([#51](https://github.com/saulogatti/lumen-kit/pull/51))

## 1.5.0

- Added `LumenFileUpload`, a list of files with name, percentage, progress
  bar, and a status label colored by `LumenUploadStatus` (pending, uploading,
  completed, failed). Each file is an immutable `LumenUploadItem`; the app
  picks and uploads the files and rebuilds the list with `copyWith` as
  progress changes. Screen readers announce each file name with its
  percentage. Picking and dropping files stay with the app, so the kit adds no
  plugin dependency.
  ([#41](https://github.com/saulogatti/lumen-kit/issues/41))
- Added `LumenFileUploadPanel`, a framed upload area with an app-supplied
  icon, title, and hint, an add button that calls `onPick`, and the
  `LumenFileUpload` list below. `onPick: null` disables the button, `busy`
  shows its spinner, and `highlighted` draws the drag-over state (accent
  border, tinted fill, and glow, following `LumenStyle`, instant with reduced
  motion). The app still opens the picker and handles drops.
  `LumenFileUpload` gained `onRemove` (every row) and `onRetry` (failed rows),
  both called with the row index, plus `removeLabel` and `retryLabel`.
  ([#44](https://github.com/saulogatti/lumen-kit/issues/44))
- `showLumenDatePicker` and `LumenDatePicker` now open a dialog drawn by the
  kit instead of Material's date picker: the selected date, a month grid with
  previous and next month buttons, a year list opened from the month title,
  and a text field for typing the date. The parameters are unchanged. The
  grid follows the palette and style in the five styles, light and dark, and
  works without a registered theme. Arrow keys move the day, Page Up and Page
  Down the month (Shift for a year), Enter confirms and Escape cancels.
  Screen readers read each day as a full date. Labels and date formats come
  from `MaterialLocalizations`, as before. `initialDate` outside the range is
  now moved to the nearest end by the helper too, not only by the field.
  Tests that looked for `DatePickerDialog` or `CalendarDatePicker` need to
  look for the text or semantics instead.
  ([#40](https://github.com/saulogatti/lumen-kit/issues/40))
- `showLumenTimePicker` and `LumenTimePicker` now open a dialog drawn by the
  kit instead of Material's time picker: the selected time, an hour column
  and a minute column with up and down buttons, an AM/PM toggle in 12-hour
  format, and two text fields for typing the time. The parameters are
  unchanged; `initialEntryMode` `dial` opens the columns, `input` the fields,
  and the `*Only` modes hide the switch. 12 or 24 hours follow
  `use24HourFormat`, or `MediaQuery.alwaysUse24HourFormat` of the caller.
  In 12-hour format the hour column moves like a clock: up from 11 AM gives
  12 PM. Up and Down change the focused column, Left and Right move between
  columns, Enter confirms and Escape cancels. Screen readers adjust the hour
  and the minute as separate values. Tests that looked for `TimePickerDialog`
  or `TimePickerTheme` need to look for the text or semantics instead.
  ([#40](https://github.com/saulogatti/lumen-kit/issues/40))
- `LumenCircularProgress.glowColor` now colors the blurred glow behind the
  arc. It used to be ignored. Without it the glow still follows the arc
  gradient, so the default look is unchanged; apps that already pass
  `glowColor` will see that color in the glow.
  ([#42](https://github.com/saulogatti/lumen-kit/issues/42))

## 1.4.0

- Added `LumenTimeline`, a vertical list of events with markers joined by a
  line, for order and activity history. Each `LumenTimelineEntry` takes a
  title, optional subtitle, description, preformatted timestamp, icon, tone or
  accent color, extra child and `onTap`. `highlightedIndex` marks the current
  event. The default constructor doesn't scroll, so it fits inside cards and
  dialogs; `LumenTimeline.builder` builds long histories on demand. Screen
  readers announce a list whose items read the title, timestamp, subtitle and
  description.
- Added `showLumenColorPicker`, a dialog with a saturation and brightness area,
  a hue track, the original color next to the new one, a hex field, and
  swatches (palette accents by default). It supports keyboard arrows and
  screen reader adjustments. OK returns the color and Cancel returns null.
- Added `showAlpha` to `showLumenColorPicker`, an opacity track below the hue
  track over a checkerboard, with the same keyboard and screen reader support
  (`alphaLabel`). It is off by default. Translucent colors in the comparison
  and the swatches are drawn over the checkerboard too.
- Added `LumenColorField`, a read-only field that shows a color swatch and its
  hex code and opens `showLumenColorPicker` on tap. Cancel leaves `onChanged`
  uncalled.
- Added `LumenNumberField`, a numeric text field controlled by `double?` with
  configurable decimals, decimal and group separators, prefix and suffix text,
  and `min`/`max` applied when focus leaves or the field is submitted.
- Added `LumenEntrance` and `LumenAnimatedSwitcher` with configurable duration,
  easing, and slide offset, reduced motion support, and gallery examples.
- `LumenDialog` content now scrolls when it does not fit (keyboard open,
  short or landscape windows), while the title and actions stay in view.
  Content is still laid out with unbounded height, so lists inside it need
  `shrinkWrap: true` or a bounded height, as before.
- Minimum `material_ui` is now `1.11.1`.
- Fixed `LumenAnimatedGridBackground` throwing an infinite size error inside a
  `Column`, `Row`, `ListView` or `SingleChildScrollView`. In an axis without a
  bound, the child now sets the size and the background covers it; with
  bounds it still fills the space. It also reports its intrinsic size from the
  child. `gridSpacing` must be greater than zero (it used to hang the painter),
  and `gridOpacity`, `LumenGlowOrbSpec.size` and `LumenGlowOrbSpec.opacity`
  are checked in debug.
- Fixed `LumenLinearProgress` with a `value`: the filled part was laid out
  with zero height, so the bar looked empty and did not follow the value. It
  now fills the bar's height and grows from the start side, right to left in
  RTL.

## 1.3.0

- Added optional `success`, `warning`, and `danger` parameters to
  `LumenPalette.fromSeed`, so apps can set their own semantic colors. Omitted
  values keep the `AppColors` defaults.
  ([#27](https://github.com/saulogatti/lumen-kit/issues/27))
- A custom `danger` passed to `LumenPalette.fromSeed` becomes 20% more
  saturated when its hue is within 30 degrees of `primary` and its saturation
  is below 50%, so it stays distinct from the primary color. Other colors are
  kept as given, and the default `danger` is never changed.
  ([#27](https://github.com/saulogatti/lumen-kit/issues/27))
- Added `AppColors.dangerLight`, a darker `danger` with about 5:1 contrast on
  white. `LumenPalette.light()` and light `LumenPalette.fromSeed` palettes use
  it by default, so danger text, outlines and chips meet WCAG AA on light
  surfaces. Dark palettes keep `AppColors.danger`.
  ([#27](https://github.com/saulogatti/lumen-kit/issues/27))
- `AppTheme.fromSeed` accepts `success`, `warning`, and `danger` and passes
  them to `LumenPalette.fromSeed`.
- Raised the minimum Dart SDK to `3.14.0` and Flutter to `3.50.0`.
- Raised the minimum `material_ui` version to `1.11.0`.

## 1.2.0

- Added `LumenButton.tone`, a `LumenStatusTone` that gives any variant a
  semantic palette color. Solid buttons with a tone fill with a gradient
  derived from that color, or the plain color in styles without gradients,
  and pick `backgroundDeep` or `textPrimary` for the text, whichever contrasts
  more. Buttons without a tone look the same as before. ([#25](https://github.com/saulogatti/lumen-kit/issues/25))
- Added `LumenButton.danger`, a solid button with `LumenStatusTone.danger` for
  destructive actions. ([#25](https://github.com/saulogatti/lumen-kit/issues/25))
- Fixed `LumenActionContent` overflowing when its label doesn't fit. The label
  now stays on one line and ends with an ellipsis, which applies to
  `LumenButton`, `LumenCta` and the extended `LumenFab`, busy or not.
  ([#24](https://github.com/saulogatti/lumen-kit/issues/24))

## 1.1.0

- Added standalone foundation demos, control state comparisons, and independent
  horizontal and vertical steppers to the example gallery.

- Standardized documentation, gallery text, and default widget labels in English.

- The example gallery can toggle Lumen colors and styles independently.
- The example includes a **Default Material** gallery that uses native Material
  widgets and theme defaults for comparison.
- Added `LumenListTile.contentPadding` to control padding outside the tile.
- Added scroll configuration to `LumenList`, including `shrinkWrap`,
  `physics`, `scrollDirection`, and `reverse`.
- Kept `LumenDivider` visible when the selected style uses solid fills.
- Raised the minimum `material_ui` version to `1.10.0`.

## [1.0.0]

- Initial release
