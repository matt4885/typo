# Native GUI (`typo.ui`) Readiness & Blood Evaluation

**Status:** Deferred (paused prior to Milestone 5 while waiting for Blood's native GUI stack to mature further).  
**Last evaluated against:** `blood 0.0.22` (`#22a8a91f`), Typo `main` (`5d7f198`).

---

## 1. Typo Architecture Readiness

Typo's backend, protocol, and theme architecture are already prepared for a native desktop GUI client (`pkg/typo/ui`) without requiring server rewrites:

- **Pure Semantic Wire Protocol (`pkg/typo/proto/proto.blood`)**
  - `ClientKind.Gui` is already defined on `ClientEvent.Hello`.
  - `ViewFrame`, `LayoutView`, `PaneView`, `VisibleLine`, `TermPaneView`, `PickerOverlay`, `CompletionOverlay`, `HoverOverlay`, `PrefixHintOverlay`, `PromptOverlay`, and `SearchPrompt` carry pure semantic data—zero terminal escape sequences or TUI glyphs (`VisibleLine.indent_cols`, `VisibleLine.inline_diag: Option<InlineDiag>`, and `PaneView.{tab_width, ruler_column, indent_guides}` are all semantic metadata).
  - Pointer and overlay interactions (`PaneMouse`, `PaneScroll`, `SelectTab`, `FocusPane`, `PickerClick`, `CompletionClick`, `PrefixEntryClick`, `DismissOverlay`) operate in logical pane/row/col coordinates.
- **Shared Zero-Capability Theme & Oklab Engine (`pkg/typo/core/color_derive.blood`)**
  - `typo.core.accessible_theme_palette(name)` computes Oklab-elevated surfaces (`cursorline_bg`, `surface`, `status_bg`, `selection_bg`, `border`) and WCAG 2.1 AA contrast-checked foregrounds for all 223 built-in themes in packed `0x03RR_GGBB` format with `caps: []`.
  - A GUI frontend only needs a thin packed-`u32` → `ui.Color` converter to share 100% theme parity with `typo.tui`.
- **Pure Snapshots & Turnkey 6-Actor Runtime (`pkg/typo/server/runtime.blood`)**
  - `Session.snapshot()` is pure (zero `std.sys.Fs`), keeping frame generation fast and non-blocking on the UI thread.
  - `typo.server.run_actor_supervisor` owns all 6 background actors (lazy multi-language LSP, cancellable parallel picker/grep, live filesystem watcher, compile + decoupled `ShellPipe` worker, PTY terminal, and 150 ms debounce timer) and emits a single `ActorEvent` stream while keeping `Session` and `ExtensionRegistry` on the caller's UI thread.
- **Multi-Client Daemon Coexistence (`pkg/typo/server/daemon.blood`)**
  - `typo --daemon` serves `@derive(bind.Pack)` length-prefixed `typo.proto` frames over authenticated loopback TCP, so `typo.ui` can either embed `Session` in-process or `attach` to a live daemon alongside `typo.tui`.

---

## 2. Blood `0.0.22` GUI Stack Assessment

### What Blood Already Provides
- **`ui` + `ui.app`**: Retained immediate-style native GUI (`ui.View<Msg>`, `ui.app.run`, multi-window `ui.app.Runner`, `Style` with rounded corners, borders, opacity, overlays, transitions, springs, `v.canvas`, `RichLine`).
- **`ui.inbox`**: Cross-thread wakeup channel for delivering background actor events to the UI thread (the GUI equivalent of `terminal.WakeChannel`).
- **`ui.tokens` & `motion`**: Layout/text tokens (already used by Typo) plus spring/easing curves for Helix-style floating cards and smooth transitions.
- **`ui.terminal`**: First-party GUI terminal pane package complementing `pty` + `vt`.
- **Deterministic Headless Tests**: `ui.Window.headless(.Dark)`, `ui.FakeShell {}`, and `ui.OutlineText {}` allow `blood test` verification without a display server.

### Maturity Gates to Re-Verify Before Starting Milestone 5
1. **Linux Desktop Platform Coverage (`ui` + `ui.desktop`)**
   - In `blood 0.0.22`, `ui.desktop` lists file dialogs, links, dock badges, and notifications on macOS and dialogs/links on Windows, with no Linux coverage yet.
   - Verify live Linux Wayland/X11 window creation, HiDPI scaling, font discovery, and native clipboard read/write.
2. **Global Emacs Chord & IME Input Routing**
   - `typo.ui` needs raw keydown + modifier (`Ctrl`, `Meta`/`Alt`, `Shift`, `Super`) + text/IME events globally across the window so every Emacs chord (`C-x`, `M-x`, `C-M-%`, `C-Space`, `M-j`) maps cleanly to `typo.core.KeyEvent` without fighting widget focus or OS menu shortcuts.
3. **High-FPS Code Buffer Rendering**
   - Evaluate whether 50–100 visible lines with per-span syntax highlighting, wavy undercurls, vector indent guides, column ruler, and multi-cursor carets render best via `v.canvas` or memoized `row_rev` + `RichLine` (targeting zero steady-state frame allocations).
4. **Callback & Effect Ergonomics**
   - Note from `blood guide ui`: `ui.app.run` callback types cannot write `needs`, so stateful calls needing `std.sys.Fs` / `std.sys.Net` must use inline closures or bridge cleanly through `ui.inbox` / `ui.app.Runner`.

---

## 3. Small Typo-Side Seams Remaining for Milestone 5

When resuming Milestone 5, only four small frontend-specific bridges need to be designed in `pkg/typo/ui`:

1. **Pixel ↔ Cell Viewport Sizing & Hit-Testing**: Measure monospace glyph cell `(cell_w, cell_h)` via `v.measure_text`, send `ClientEvent.Resize { cols, rows }` on window resize/zoom, and map pointer `(x, y)` back to `(line_in_view, col_in_text)` for `ClientEvent.PaneMouse`.
2. **Smooth Scrolling (Post-MVP)**: Start line-snapped using existing `scroll_line` / `PaneScroll`, then optionally layer a client-side fractional sub-row pixel offset / spring.
3. **OS Clipboard Integration**: Wire `ViewFrame.clipboard_copy` to the native OS clipboard instead of OSC 52, and support OS paste (`Ctrl+V` / `Cmd+V` / middle-click) via `ClientEvent.Paste`.
4. **GUI Configuration (`[ui]` in `config.toml`)**: Add optional `font_family`, `font_size`, `line_height`, and `window_opacity` keys to `pkg/typo/server/config.blood` with sensible defaults.

---

## 4. Spike Checklist When Ready to Resume

Before building the full `typo.ui` frontend, run a short validation spike on the target Blood toolchain:

- [ ] Add `pkg/typo/ui` (`ui`, `ui.app`, `ui.inbox`) and verify `blood check`, `blood test` (`ui.Window.headless`), and `blood build` on Linux.
- [ ] Open a live native window rendering a `typo.proto.ViewFrame` with a monospace font and `typo.core.accessible_theme_palette`.
- [ ] Confirm global keyboard capture handles `C-f`, `C-x 3`, `M-x`, `C-M-%`, `C-Space`, and bracketed/clipboard paste cleanly.
- [ ] Benchmark a 200-line syntax-highlighted split-pane frame (compare `v.canvas` vs. `row_rev` + `RichLine`) and verify `ui.inbox` wakes the window promptly from `run_actor_supervisor`.
