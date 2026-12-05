# Material → lumen_kit

Abridged signatures (main parameters only; an optional `accentColor`/`accent`
exists on almost every widget and defaults to `palette.primary`). When in
doubt, read the constructor in the package's `lib/src/widgets/`
(`.dart_tool/package_config.json` points to where pub checked out the git
dependency).

## Structure

| Material | Lumen | Notes |
| --- | --- | --- |
| `AppBar(title: Text(t))` | `LumenAppBar(title: t, subtitle:, leading:, actions:)` | `title` is a `String`. Implements `PreferredSizeWidget`, goes straight into `Scaffold.appBar`. |
| `Card(child:)` | `LumenCard(child:, onTap:, glow: false, padding:)` | Default padding is 20; pass `EdgeInsets.zero` if the child already has its own. |
| `Scaffold` background | `LumenAnimatedGridBackground(child: body)` | Grid/dots/plain depending on `LumenStyle`. |
| `Divider()` / `VerticalDivider()` | `LumenDivider()` / `LumenDivider(vertical: true)` | `label:` centers text on a horizontal divider. |

## Actions

| Material | Lumen | Notes |
| --- | --- | --- |
| `ElevatedButton`/`FilledButton` | `LumenButton(label:, onPressed:, icon:, busy:, expand:, tone:)` | `label` is a `String`, kept on one line with an ellipsis when narrow. `tone: LumenStatusTone.x` fills a solid button with that palette color; `accentColor` only changes its shadow. |
| destructive `FilledButton` (red, `colorScheme.error`) | `LumenButton.danger(...)` | Solid with `tone: LumenStatusTone.danger`. Don't fake it with `LumenButton.outline(accentColor: palette.danger)`. |
| `OutlinedButton` | `LumenButton.outline(...)` | `tone:` colors border, text and icon. |
| `TextButton` | `LumenButton.ghost(...)` | `tone:` colors text and icon. |
| main call to action of a screen | `LumenCta(label:, onPressed:, icon:, busy:)` | Uses the style's gradient or solid fill. |
| `IconButton` | `LumenIconButton(icon:, onPressed:, tooltip:)` | Variants `.solid`, `.ghost`; `shape: LumenIconButtonShape.rounded`. |
| `FloatingActionButton` / `.extended` | `LumenFab(icon:, onPressed:)` / `LumenFab.extended(icon:, label:, onPressed:)` | `heroTag` is optional. Use a distinct tag for each Hero-enabled FAB on the same route. |
| `PopupMenuButton` | `LumenMenuButton<T>(items:, onSelected:)` | Items: `LumenMenuItem(value:, label:, icon:, destructive:)`, `LumenMenuDivider()`. |
| `showMenu` | `showLumenMenu<T>(context:, items:, position:)` | |
| right-click menu | `LumenContextMenu<T>(items:, onSelected:, child:)` | Right click on desktop/web, long press on mobile. |

## Inputs

| Material | Lumen | Notes |
| --- | --- | --- |
| `TextField` / `TextFormField` | `LumenTextField(label:, controller:, onChanged:, validator:, errorText:, hint:, icon:, obscure:, keyboardType:, textCapitalization:, autocorrect:, enableSuggestions:, ...)` | `label` is required. Accepts `validator` (works inside a `Form`). `icon` is `IconData`, `suffix` is a `Widget`. Keep `textCapitalization` when migrating (`.words` for names, `.characters` for codes); pass `autocorrect: false, enableSuggestions: false` for codes, e-mail and login fields. |
| `SearchBar` / search field | `LumenSearchBar(onChanged:, hint:, onSubmitted:)` | Built-in clear button. |
| `Switch` / `SwitchListTile` | `LumenSwitch(value:, onChanged:, label:)` | `label` becomes the tappable label (replaces the `ListTile`). |
| `Checkbox` / `CheckboxListTile` | `LumenCheckbox(value:, onChanged:, label:, tristate:)` | |
| `Radio` / `RadioListTile` | `LumenRadio<T>(value:, groupValue:, onChanged:, label:)` | Pass the same selected value as `groupValue` to every option. |
| `Slider` | `LumenSlider(value:, onChanged:, min:, max:, divisions:, label:)` | |
| `RangeSlider` | `LumenRangeSlider(values:, onChanged:, min:, max:, divisions:, labels:, onChangeEnd:)` | |
| `DropdownButton(FormField)` | `LumenDropdown<T>(value:, items:, onChanged:, label:, validator:)` | Items: `LumenDropdownItem(value:, label:, icon:)` instead of `DropdownMenuItem`. |
| `showDatePicker` | `showLumenDatePicker(context:, initialDate:, firstDate:, lastDate:, helpText:)` | Kit dialog: month grid, year list and text input. `initialDate` is moved into range. Tests: no `DatePickerDialog`; find the day by text or semantics. |
| date field | `LumenDatePicker(value:, firstDate:, lastDate:, onChanged:, label:)` | Read-only field that opens the picker. |
| `showTimePicker` | `showLumenTimePicker(context:, initialTime:, use24HourFormat:, initialEntryMode:)` | Kit dialog: hour and minute columns, AM/PM, text input. `initialEntryMode` keeps Material's `TimePickerEntryMode`. Tests: no `TimePickerDialog`; find the value by text or semantics. |
| time field | `LumenTimePicker(value:, onChanged:, label:, use24HourFormat:)` | |
| `FilterChip` / `ChoiceChip` | `LumenChip(label:, selected:, onSelected:)` | Ready-made groups: `LumenChoiceChips<T>(items:, value:, onChanged:)` (single) and `LumenFilterChips<T>(items:, values:, onChanged:)` (`Set<T>`, returns a new Set). Items: `LumenChipItem(value:, label:)`. |
| quantity `+`/`−` | `LumenQuantityStepper(value:, onChanged:, min:, max:, step:)` | `int`. |
| stars | `LumenRating(value:, onChanged:, allowHalf:)` | `onChanged: null` = read-only, accepts fractions. |
| OTP/pin | `LumenPinField(value:, onChanged:, length:, onCompleted:, obscure:)` | One field, digits only. `onChanged: null` disables. Paste fills the cells. |

## Feedback

| Material | Lumen | Notes |
| --- | --- | --- |
| `showDialog` + `AlertDialog` | `showLumenDialog<T>(context:, title:, content:, actions:, icon:)` | `title` is a `String`, `content` is a `Widget`. Widget: `LumenDialog`. |
| `ScaffoldMessenger.showSnackBar` | `showLumenSnackBar(context:, message:, tone:, action:)` | Returns a `ScaffoldFeatureController` and requires a `ScaffoldMessenger`. |
| toast without a scaffold | `showLumenToast(context:, message:, tone:, position:)` | Overlay; the `Future` completes when it's gone. |
| `LinearProgressIndicator` | `LumenLinearProgress(value:)` | `value: null` = indeterminate. |
| `CircularProgressIndicator` | `LumenCircularProgress(value:, size:)` | |
| blocking the screen during submit | `showLumenLoading<T>(context:, task: () => ..., message:)` | Returns the task result and closes even on error. Use `LumenLoadingOverlay(loading:, child:)` for one area or `LumenLoadingPanel(message:)` to compose a loading screen. |
| shimmer/placeholder | `LumenSkeleton(width:, height:)`, `LumenSkeleton.circle(size:)` | |
| `Tooltip` | `LumenTooltip(message:, child:)` | |
| chip status | `LumenStatusChip(label:, tone:)` | |
| persistent inline alert | `LumenBanner(message:, tone:, actionLabel:, onAction:, onDismiss:)` | The parent controls visibility. Supply `onDismiss` to show a close button and update the parent state from the callback. |
| `Badge` | `LumenBadge(label:, child:)`, `LumenBadge.dot(child:)` | Small tag: `LumenTag(label:)`. |

## Navigation

| Material | Lumen | Notes |
| --- | --- | --- |
| `TabBar` + `TabController` | `LumenTabs(items:, selectedIndex:, onChanged:)` | The caller controls the index and switches the content, for example with `IndexedStack`. Items use `LumenTabItem(label:, icon:)`. |
| `SegmentedButton` | `LumenSegmentedControl(items:, selectedIndex:, onChanged:)` | Single selection. |
| `BottomNavigationBar` / `NavigationBar` | `LumenBottomNavBar(items:, selectedIndex:, onChanged:)` | Items use `LumenNavItem(icon:, label:, badge:)`. |
| `NavigationRail` | `LumenNavRail(items:, selectedIndex:, onChanged:, leading:, trailing:)` | Same `LumenNavItem`s. |
| `Drawer` + `ListTile`s | `LumenDrawer(children:, header:, footer:)` + `LumenDrawerItem(icon:, label:, onTap:, selected:)` | |
| `showModalBottomSheet` | `showLumenBottomSheet<T>(context:, builder:)` | `isScrollControlled` defaults to `true`. |
| `Stepper` | `LumenStepper(steps:, currentStep:, onStepTapped:, direction:)` | Both directions support `onStepTapped`. Vertical mode shows subtitles and the active step's content. Add any continue or cancel buttons separately. |
| `PageView` with indicator | `LumenCarousel(itemCount:, itemBuilder:, height:)` | Dots only: `LumenPageIndicator(count:, controller:)`. |
| menu/module card | `LumenNavigationCard(title:, subtitle:, icon:, accent:, onTap:)` | `accent` is required. |

## Display

| Material | Lumen | Notes |
| --- | --- | --- |
| `ListTile` | `LumenListTile(title:, subtitle:, leading:, trailing:, onTap:, selected:)` | `title` and `subtitle` are strings. The Git version adds `contentPadding` outside the tile. |
| long `ListView.builder` | `LumenList(itemCount:, itemBuilder:, separatorBuilder:, empty:)` | Builds rows on demand. `itemCount: 0` shows `empty`. Use a bounded viewport for long lists. The Git version adds scroll configuration. |
| empty placeholder | `LumenEmptyState(title:, message:, icon:, actionLabel:, onPressed:)` | The button appears when both `actionLabel` and `onPressed` are provided. |
| `ExpansionTile` | `LumenExpansionTile(title:, children:, subtitle:, leading:)` | `title` is a `String`. |
| `CircleAvatar` | `LumenAvatar(image:, initials:, radius:, statusColor:)` | `image` is a `ImageProvider`. Stack: `LumenAvatarGroup(avatars:, maxVisible:, total:)`. |
| `DataTable` | `LumenDataTable(columns:, rows:)` | Takes regular `DataColumn`/`DataRow`. Standalone row: `LumenTableRow(cells:, isHeader:)`. |

## No equivalent (keep Material)

`Autocomplete`, `PaginatedDataTable`, `SearchAnchor` with suggestions,
`ReorderableListView`, `MenuAnchor`/`MenuBar` with submenus,
`showAboutDialog`, `CupertinoX`. To make them match visually, use
`LumenDecorations.input(...)` for the `InputDecoration` or
`LumenDecorations.panel(...)` on a surrounding `Container`.
