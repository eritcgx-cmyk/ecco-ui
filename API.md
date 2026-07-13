# Ecco UI — API Reference

This document defines the complete public API for Ecco UI. The library is structured hierarchically, and objects should be instantiated and used in the order documented below.

---

## 📌 Protected System Pages

The **Home**, **Movement**, and **Settings** tabs are built-in library-owned pages. Developers may reference them but **cannot** call any component creation methods (`Create*`) against them. 
*   **Enforcement:** Attempting to modify protected pages throws a standard error:
    ```
    "Cannot modify protected system tab '<TabName>'"
    ```

---

## 1. Root Library (`Ecco`)

The global object returned by the initial loadstring.

### `Ecco:CreateWindow(options) -> Window`
Creates and returns the main window interface.

| Field | Type | Required | Description |
|---|---|---|---|
| `Name` | string | **Yes** | The title of the main UI window frame. |
| `Subtitle` | string | No | Subtitle next to the main title. If omitted, no subtitle is displayed. |
| `LogoID` | string | No | Roblox asset ID for a custom logo overlay in the top-left title bar. If omitted, no logo is displayed. |
| `LoadingEnabled` | boolean | No | Enables the startup loading screen animation. If omitted, defaults to `true`. |
| `LoadingTitle` | string | No | Header text shown during the loading screen. If omitted, defaults to the library name. |
| `LoadingSubtitle` | string | No | Subtitle text shown during the loading screen. If omitted, defaults to `"by eritcgx-cmyk"`. |
| `ConfigSettings` | table | No | Options for saved settings profiles. Accepts a table with `{ RootFolder: string, ConfigFolder: string }`. If omitted, profile saving features are disabled. |
| `KeySystem` | boolean | No | Enables a key-gate prompt on startup. If omitted, defaults to `false`. |
| `KeySettings` | table | No | Settings block for key verification. Accepts a table with `{ Title: string, Subtitle: string, Note: string, SaveKey: boolean, Key: string[], SecondAction: table }`. **Caveat:** Storing plain text strings in `Key` is vulnerable to simple string pool inspection. |

---

### `Ecco:Notification(options) -> void`
Pushes a toast notification onto the screen.

| Field | Type | Required | Description |
|---|---|---|---|
| `Title` | string | **Yes** | Header text of the notification card. |
| `Content` | string | **Yes** | Main body message text. |
| `Icon` | string | No | Icon graphic theme. Must be one of: `"success"`, `"info"`, `"warning"`, or `"error"`. If omitted, defaults to `"info"`. |
| `Duration` | number | No | Display duration in seconds before the notification auto-dismisses. If omitted, defaults to `5`. |

---

## 2. Window Object (`Window`)

Returned by `Ecco:CreateWindow`.

### `Window:CreateTab(options) -> Tab`
Creates and appends a custom tab page to the bottom taskbar.

| Field | Type | Required | Description |
|---|---|---|---|
| `Name` | string | **Yes** | The label name of the tab. Must not conflict with reserved tab names (`Home`, `Movement`, `Settings`). |
| `Icon` | string | No | Tab icon emoji or asset ID. If omitted, defaults to `"📄"`. |

---

### `Window:CreateHomeTab(options) -> ProtectedTab`
Initializes and displays the built-in Home page showcase. Returns a read-only ProtectedTab proxy.

| Field | Type | Required | Description |
|---|---|---|---|
| `SupportedExecutors` | string[] | No | List of executor names shown in the client compatibility section. If omitted, defaults to a standard list. |
| `DiscordInvite` | string | No | Invite code for your Discord server. **Strict rule:** Do not include the `discord.gg/` prefix. If omitted, the Discord join widget is hidden. |

---

### `Window:Confirm(title, text, onConfirm, onCancel) -> void`
Opens an overlays confirmation dialog modal.

*   `title` (string): Header text of the modal.
*   `text` (string): Body message text.
*   `onConfirm` (function): Executed when the user clicks the confirm button.
*   `onCancel` (function, optional): Executed when the user clicks the cancel button. If omitted, the modal closes silently.

---

## 3. Tab Object (`Tab`)

Returned by `Window:CreateTab`.

### `Tab:CreateSection(text) -> Component`
Adds a horizontal section header label. *Cannot be called against Home, Movement, or Settings — throws on attempt.*
*   `text` (string): Title text of the section.

---

### `Tab:CreateDivider() -> Component`
Adds a thin separating line. *Cannot be called against Home, Movement, or Settings — throws on attempt.*

---

### `Tab:CreateLabel(options) -> Component`
Adds a text label. *Cannot be called against Home, Movement, or Settings — throws on attempt.*

| Field | Type | Required | Description |
|---|---|---|---|
| `Text` | string | **Yes** | Label text content. |
| `Style` | number | No | Semantic theme styling. Accepts `1` (Default gray text), `2` (Accent color Info label), or `3` (Warning color label). If omitted, defaults to `1`. |

---

### `Tab:CreateParagraph(options) -> Component`
Adds a card with a bold title and multi-line body text. Supports auto-wrapping. *Cannot be called against Home, Movement, or Settings — throws on attempt.*

| Field | Type | Required | Description |
|---|---|---|---|
| `Title` | string | **Yes** | Header text of the paragraph card. |
| `Text` | string | **Yes** | Body text content. Supports long strings. |

---

### `Tab:CreateButton(options) -> Component`
Adds an interactive button. *Cannot be called against Home, Movement, or Settings — throws on attempt.*

| Field | Type | Required | Description |
|---|---|---|---|
| `Name` | string | **Yes** | Text label shown inside the button. |
| `Description` | string | No | Sub-label subtitle text. If omitted, no description is shown. |
| `Callback` | function | **Yes** | Function executed when the user clicks the button. |

---

### `Tab:CreateToggle(options, flag) -> Component`
Adds a binary toggle switch. *Cannot be called against Home, Movement, or Settings — throws on attempt.*

| Field | Type | Required | Description |
|---|---|---|---|
| `Name` | string | **Yes** | Text label shown next to the toggle. |
| `Description` | string | No | Subtext description. If omitted, no subtext is shown. |
| `CurrentValue` | boolean | No | Initial boolean state of the toggle. If omitted, defaults to `false`. |
| `Callback` | function | **Yes** | Callback receiving `(Value: boolean)` when state changes. |

*   `flag` (string, required): The unique configuration identifier.

---

### `Tab:CreateSlider(options, flag) -> Component`
Adds a draggable slider. *Cannot be called against Home, Movement, or Settings — throws on attempt.*

| Field | Type | Required | Description |
|---|---|---|---|
| `Name` | string | **Yes** | Slider label text. |
| `Range` | number[] | **Yes** | Array containing `{min, max}` values. |
| `Increment` | number | No | Stepping interval of the slider. If omitted, defaults to `1`. |
| `CurrentValue` | number | No | Initial slider value. If omitted, defaults to the range minimum value. |
| `Suffix` | string | No | Visual suffix appended to the displayed value (e.g. `"%"`). If omitted, displays raw value. |
| `Callback` | function | **Yes** | Callback receiving `(Value: number)` on drag. |

*   `flag` (string, required): The unique configuration identifier.

---

### `Tab:CreateDropdown(options, flag) -> Component`
Adds a selection dropdown menu. *Cannot be called against Home, Movement, or Settings — throws on attempt.*

| Field | Type | Required | Description |
|---|---|---|---|
| `Name` | string | **Yes** | Dropdown label text. |
| `Description` | string | No | Dropdown subtitle text. If omitted, no subtext is shown. |
| `Options` | string[] | **Yes** | Array of string selections. |
| `CurrentOption` | string[] | No | Initial selected options. If omitted, defaults to empty when multi-select, or first option when single-select. |
| `MultipleOptions` | boolean | No | Enables multi-option select toggles. If omitted, defaults to `false`. |
| `Callback` | function | **Yes** | Callback receiving `(Options: string[])` when selections change. |

*   `flag` (string, required): The unique configuration identifier.

---

### `Tab:CreateColorPicker(options, flag) -> Component`
Adds a theme-reactive color picker. *Cannot be called against Home, Movement, or Settings — throws on attempt.*

| Field | Type | Required | Description |
|---|---|---|---|
| `Name` | string | **Yes** | Color picker label. |
| `Color` | Color3 | No | Initial color state. If omitted, defaults to white (`Color3.fromRGB(255, 255, 255)`). |
| `Callback` | function | **Yes** | Callback receiving `(Value: Color3)` when color changes. |

*   `flag` (string, required): The unique configuration identifier.

---

### `Tab:CreateInput(options, flag) -> Component`
Adds a text box input. *Cannot be called against Home, Movement, or Settings — throws on attempt.*

| Field | Type | Required | Description |
|---|---|---|---|
| `Name` | string | **Yes** | Text input label. |
| `PlaceholderText` | string | No | Text shown when the input box is empty. If omitted, defaults to `"Enter text..."`. |
| `CurrentValue` | string | No | Initial text box value. If omitted, defaults to empty string `""`. |
| `Callback` | function | **Yes** | Callback receiving `(Text: string)` on enter key or change. |

*   `flag` (string, required): The unique configuration identifier.

---

### `Tab:CreateBind(options, flag) -> Component`
Adds a keybind re-assigner. *Cannot be called against Home, Movement, or Settings — throws on attempt.*

| Field | Type | Required | Description |
|---|---|---|---|
| `Name` | string | **Yes** | Keybind label. |
| `CurrentBind` | string\|KeyCode | No | Initial key. Can be a string name (e.g. `"F"`) or a `KeyCode` object. If omitted, defaults to `Enum.KeyCode.RightControl`. |
| `Callback` | function | **Yes** | Callback run when the keybind is triggered. |
| `OnChangedCallback` | function | No | Callback receiving `(Bind: KeyCode)` when key is re-bound. If omitted, changes bind silently. |

*   `flag` (string, required): The unique configuration identifier.

---

### `Tab:CreateProgressBar(label, defaultPercent) -> Component`
Adds a progress indicator bar. *Cannot be called against Home, Movement, or Settings — throws on attempt.*
*   `label` (string): Text shown above the bar.
*   `defaultPercent` (number, optional): Initial percentage (0 to 100). If omitted, defaults to `0`.

---

### `Tab:CreateGroupBox(title) -> GroupBox`
Creates and returns a visual border container. *Cannot be called against Home, Movement, or Settings — throws on attempt.*
*   `title` (string): Header text of the box.
*   **Returns:** A `GroupBox` object inheriting all component creation methods on `Tab`.

---

### `Tab:CreateContainer(height) -> Container`
Creates a scroll container. *Cannot be called against Home, Movement, or Settings — throws on attempt.*
*   `height` (number): Fixed vertical pixel height.
*   **Returns:** A `Container` object inheriting all component creation methods on `Tab`.

---

### `Tab:CreateBadge(label, badgeText, color) -> Component`
Adds a badge row. *Cannot be called against Home, Movement, or Settings — throws on attempt.*
*   `label` (string): Main text label.
*   `badgeText` (string): Label displayed inside the badge capsule.
*   `color` (Color3, optional): Capsule background color. If omitted, defaults to State's Accent color.

---

### `Tab:CreateImageButton(assetId, callback) -> Component`
Adds an image-based button. *Cannot be called against Home, Movement, or Settings — throws on attempt.*
*   `assetId` (string): Roblox asset ID (e.g. `"rbxassetid://..."`).
*   `callback` (function): Executed on click.

---

### `Tab:CreateSearchBar(placeholder, callback) -> Component`
Adds a search/filter text input box. *Cannot be called against Home, Movement, or Settings — throws on attempt.*
*   `placeholder` (string, optional): Input placeholder. If omitted, defaults to `"Search..."`.
*   `callback` (function): Executed when the search query changes. Receives `(Query: string)`.

---

### `Tab:BuildThemeSection() -> void`
Appends theme configuration widgets (Theme theme selector, Accent color picker, Animation toggle, and Blur toggle). *Cannot be called against Home, Movement, or Settings — throws on attempt.*

---

### `Tab:BuildConfigSection() -> void`
Appends profile configuration widgets (Save, Load, and Reset). *Cannot be called against Home, Movement, or Settings — throws on attempt.*

---

## 4. GroupBox Object (`GroupBox`)

Returned by `Tab:CreateGroupBox`. Inherits all component creation methods from **Tab**. Instantiating components through this object automatically parents and wraps them inside the GroupBox's border frame.

---

## 5. Container Object (`Container`)

Returned by `Tab:CreateContainer`. Inherits all component creation methods from **Tab**. Instantiating components through this object automatically parents them inside the Container's scroll view.
