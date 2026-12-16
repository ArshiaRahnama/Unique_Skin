<div align="center">

<img src="docs/social-preview.png" alt="Unique Skin" width="100%" />

<br/>

[![Author](https://img.shields.io/badge/Author-Arshia%20Rahnama-e8b230?style=for-the-badge)](https://github.com/ArshiaRahnama)
[![Website](https://img.shields.io/badge/Website-arshiahub.ir-a16207?style=for-the-badge)](https://arshiahub.ir)
![FiveM](https://img.shields.io/badge/FiveM-Resource-111827?style=for-the-badge)
![ESX](https://img.shields.io/badge/ESX-Legacy%20%2B%20Old-1f2937?style=for-the-badge)
![QBCore](https://img.shields.io/badge/QBCore-Supported-1f2937?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-e8b230?style=for-the-badge)

**A premium character-customization menu for FiveM.**
Glass UI · multi-language · themeable · works on ESX (old + Legacy) and QBCore.

</div>

---

## Highlights

| Feature | Details |
|---|---|
| **Glass UI** | Frosted dark panel, accent glow, smooth motion, keyboard focus rings, reduced-motion support |
| **Multi-framework** | Auto-detects **ESX Legacy / new ESX**, **old (essentialmode) ESX** and **QBCore** through one bridge layer |
| **Multi-language** | Every string lives in one JSON file per language. English and Persian (RTL) included, with an in-menu language switch |
| **Themeable** | Gold by default. One line in `config.lua` recolours the whole UI, including glow and focus states |
| **Configurable** | Camera, commands, permissions, languages, whitelists and storage, all in `config.lua` |
| **Drop-in** | `provide 'esx_skin'` and the same `esx_skin:*` events, so scripts that depend on `esx_skin` keep working |
| **Safe by default** | The server validates every skin it saves, file dumps are staff-only, and permissions are never trusted from the client |
| **Old-CEF friendly** | Avoids `color-mix`, `:has()` and flex `gap`. `backdrop-filter` falls back to a solid panel |

## Screenshots

<p align="center">
  <img src="docs/preview-main.png" width="100%" alt="Clothes tab" />
</p>

<p align="center">
  <img src="docs/in-game.jpg" width="100%" alt="Unique Skin running in-game" /><br/>
  <sub>Running on a live server. The accent colour is pushed by the server through <code>unique_menu:settings</code>. Set <code>Config.LockColors = true</code> to keep your own theme.</sub>
</p>

<table>
  <tr>
    <td width="50%"><img src="docs/preview-face.png" alt="Face tab" /></td>
    <td width="50%"><img src="docs/preview-outfit.png" alt="Outfit editor mode (cyan theme)" /></td>
  </tr>
  <tr>
    <td align="center"><sub>Face tab: segmented sex switch, stepper and slider</sub></td>
    <td align="center"><sub>Outfit-editor mode with a custom cyan theme</sub></td>
  </tr>
</table>

<p align="center">
  <img src="docs/themes.png" width="100%" alt="Theme presets" /><br/>
  <sub>Four themes, one config line each.</sub>
</p>

<p align="center">
  <img src="docs/preview-search.png" width="100%" alt="Search" /><br/>
  <sub>Instant search across every component.</sub>
</p>

> **Try it without the game:** run `python -m http.server 8000` from the repo root, then open `http://localhost:8000/preview/index.html`.
> Query parameters: `?mode=outfit`, `?lang=fa`, `?primary=%236d28d9&secondary=%23a78bfa`. Also works on GitHub Pages.

---

## Compatibility

| Framework | Status | Notes |
|---|---|---|
| **ESX Legacy / new ESX** | Supported | Uses the stock `skinchanger`; skins are stored in `users.skin` |
| **ESX (old / essentialmode)** | Supported | The original target; behaviour unchanged |
| **QBCore** | Supported (beta) | Built-in `skinchanger` replacement; skins are stored in the `unique_skins` table (created automatically) |

**Requirements:** [`oxmysql`](https://github.com/overextended/oxmysql). ESX also needs `skinchanger`, which ships with every ESX install.

> The Lua layer (framework detection, permissions, saving and loading, callbacks, built-in skinchanger) is covered by automated tests that run against a mocked FiveM runtime. See [Development](#development). QBCore support is new, so feedback from real servers and pull requests are very welcome.

---

## Installation

1. Clone or download this repository and place it in your resources folder as **`unique_skin`**.
2. **Remove or stop** the old `esx_skin` resource. Unique Skin `provide`s it, so running both will conflict.
3. Add the following to `server.cfg`:
   ```cfg
   ensure oxmysql
   ensure unique_skin
   ```
4. *(QBCore only)* Make sure no other appearance resource (e.g. `qb-clothing`, `illenium-appearance`) controls the ped at the same time. Then call the exports below from your character creator or clothing-store scripts.
5. Restart the server. The console should print `[unique_skin] ready — framework: ...`.

---

## Configuration

All settings live in [`config.lua`](config.lua).

| Option | Default | Description |
|---|---|---|
| `Config.Framework` | `'auto'` | `'auto'`, `'esx'` (Legacy/new), `'esx_old'`, or `'qb'` |
| `Config.Languages` | `{ 'en', 'fa' }` | Languages loaded from `/locales/<code>.json` |
| `Config.Language` | `'en'` | Language of server messages (notifications) |
| `Config.UILanguage` | `'en'` | Default language of the menu |
| `Config.AllowLanguageSwitch` | `true` | Show the language button. The player's choice is remembered |
| `Config.MenuColors` | gold | `{ primary = '#a16207', secondary = '#e8b230' }` |
| `Config.LockColors` | `false` | `true` ignores live recolour events (`unique_menu:settings`) and always uses `Config.MenuColors` |
| `Config.Camera` | table | Start zoom and height, limits, rotate speed, smoothing |
| `Config.Commands` | table | Rename a command, or set it to `false` to disable it |
| `Config.Permissions` | table | Per-action rule: `level` (old ESX) or `group` (ESX Legacy, QBCore) |
| `Config.AutoLoadSkin` | `true` | Load the saved skin when the character spawns |
| `Config.SaveOnSubmit` | `false` | Menus opened without a callback (e.g. `/skin`) save to the database when **Save** is pressed |
| `Config.UseBuiltinSkinchanger` | `'auto'` | `'auto'` = QBCore only, `true` = always, `false` = never |
| `Config.WhitelistJobs` / `Config.whitelist` | see file | Hide specific values for admins or jobs |
| `Config.ShopBlacklist` | see file | Hide values per sex in shop mode |
| `Config.PostLoadServerEvents` | see file | Server events fired after the first skin load |
| `Config.QBTable` | `'unique_skins'` | QBCore storage table |

### Theme presets

Copy any of these into `Config.MenuColors`:

```lua
Config.MenuColors = { primary = '#a16207', secondary = '#e8b230' }  -- gold (default)
Config.MenuColors = { primary = '#6d28d9', secondary = '#a78bfa' }  -- violet
Config.MenuColors = { primary = '#047857', secondary = '#34d399' }  -- emerald
Config.MenuColors = { primary = '#be123c', secondary = '#fb7185' }  -- rose
Config.MenuColors = { primary = '#0e7490', secondary = '#22d3ee' }  -- cyan
```

> `primary` should be the darker tone, because button text is white and sits on it.
> To recolour live: `TriggerEvent('unique_menu:settings', { default = '#xxxxxx' })`

---

## Multi-language

All text (the menu, the 90+ component labels and server messages) lives in **one JSON file per language**: `locales/en.json` and `locales/fa.json`. The Lua side sends the dictionaries to the UI, so there is a single source of truth.

### Adding a language (about 2 minutes)

1. Copy `locales/en.json` to `locales/de.json` and translate the values.
2. Set the metadata at the top of the file:
   ```json
   { "meta": { "code": "de", "name": "Deutsch", "short": "DE", "dir": "ltr" }, "ui": { ... }, "labels": { ... }, "chat": { ... } }
   ```
   Use `"dir": "rtl"` for right-to-left languages (Arabic, Hebrew, Persian, …). The whole layout mirrors automatically.
3. Add the code to `config.lua`:
   ```lua
   Config.Languages = { 'en', 'fa', 'de' }
   ```

The in-menu button cycles through all languages and remembers the player's choice. Missing keys fall back to English. To lock the menu to one language, set `Config.AllowLanguageSwitch = false`.

---

## Commands

| Command | Who | Description |
|---|---|---|
| `/skin` | staff (`Config.Permissions.skin`) | Opens the full menu and appends your skin to `skins.txt` |
| `/saveskin` | staff | Appends your current skin to `skins.txt` |
| `/changevest <drawable> <texture>` | staff | Sets your bulletproof-vest variant |

---

## Developer API

### Client exports (recommended for QBCore and custom scripts)

```lua
exports['unique_skin']:OpenMenu(submitCb, cancelCb, restrict, shop)
exports['unique_skin']:OpenSaveableMenu(submitCb, cancelCb, restrict, shop)
exports['unique_skin']:CloseMenu()
exports['unique_skin']:GetLastSkin()
```

Example, a character creator:

```lua
exports['unique_skin']:OpenSaveableMenu(function(data, menu)
  TriggerEvent('skinchanger:getSkin', function(skin)
    TriggerServerEvent('esx_skin:save', skin)   -- persists to the database
  end)
  menu.close()
end, function(data, menu) menu.close() end)
```

`restrict` is an optional list of component names (outfit-editor mode). Set `shop = true` to enable `Config.ShopBlacklist`.

### Events (kept for ESX compatibility)

| Event | Side | Purpose |
|---|---|---|
| `esx_skin:openMenu`, `openSaveableMenu`, `openRestrictedMenu`, `openSaveableRestrictedMenu` | client | Open the menu |
| `esx_skin:save` | server | Save a skin (validated server-side) |
| `esx_skin:reloadMe` | client | Reload the saved skin |
| `esx_skin:getLastSkin` / `setLastSkin` | client | Read or write the cached skin |
| `esx_skin:changeVest` | client | Change vest variant |
| `skinchanger:getData`, `getSkin`, `change`, `loadSkin`, `loadClothes` | client | Same API as ESX `skinchanger` (built into QBCore) |

---

## Project structure

```
unique_skin/
├─ fxmanifest.lua
├─ config.lua              ← all settings
├─ locales/                ← en.json, fa.json (one file per language)
├─ shared/locale.lua       ← JSON locale loader → L('chat.no_permission')
├─ bridge/
│  ├─ shared.lua           ← framework detection (esx / esx_old / qb)
│  ├─ server.lua           ← players, permissions, storage, callbacks
│  ├─ client.lua           ← callbacks, job and loaded state
│  └─ skinchanger.lua      ← built-in skinchanger (QBCore)
├─ client/main.lua         ← menu logic, camera, NUI callbacks
├─ server/main.lua         ← save, load, commands
├─ ui/                     ← NUI (index.css = "Obsidian Glass" theme, i18n.js = translation runtime)
├─ preview/                ← in-browser preview (no game needed)
├─ tests/                  ← Lua tests against a mocked FiveM runtime
└─ docs/                   ← images used in this README
```

---

## Development

```bash
pip install lupa
python tests/test_server.py   # ESX old, ESX Legacy, QBCore: permissions, saving, callbacks, locales
python tests/test_client.py   # built-in skinchanger and menu payload
```

The UI is a pre-built NUI bundle. The look is defined in `ui/assets/index.css` (design tokens: primitive → semantic → component). Every visible string goes through `UL.t()` from `ui/assets/i18n.js`.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| `no supported framework found` in console | Start `es_extended` or `qb-core` **before** this resource, or set `Config.Framework` explicitly |
| Menu opens but nothing changes (ESX) | `skinchanger` is not running. Make sure it is started |
| Language button missing | Set `Config.AllowLanguageSwitch = false`, or check that only one valid file is listed in `Config.Languages` |
| New language shows keys like `ui.save` | The JSON is invalid, or the code is missing from `Config.Languages`. Check the server and client console |
| Skin not saved on QBCore | Call `esx_skin:save` from your submit callback, or set `Config.SaveOnSubmit = true` for `/skin` |

---

## Credits

Designed and developed by **Arshia Rahnama**

[Website: arshiahub.ir](https://arshiahub.ir) · [GitHub: @ArshiaRahnama](https://github.com/ArshiaRahnama)

Released under the [MIT License](LICENSE).
