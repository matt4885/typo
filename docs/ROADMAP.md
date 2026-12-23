# Development Roadmap

The roadmap is structured so that **`typo` becomes usable for editing its own Blood source files as early as possible**, then layers in Helix-grade UI polish, daemon mode, language intelligence, and native Blood extensibility.

---

## Milestone 0 — Workspace & Foundation (Completed)

**Goal**: Set up the Blood workspace and establish strict CI/testing habits.

- Convert single-package scaffold into a Blood workspace (`workspace.blood`) with initial members:
  - `pkg/typo/core` (`typo.core`, `caps: []`)
  - `pkg/typo/proto` (`typo.proto`, `caps: []`)
  - `pkg/typo/std` (`typo.std`, `caps: []`)
  - `pkg/typo/server` (`typo.server`)
  - `pkg/typo/tui` (`typo.tui`)
  - `app/typo` (`typo`, entry `typo.main`)
- Add and lock `tui`, `terminal`, and `verify` dependencies (`package.lock`) and verify `blood check`, `blood test`, and `blood run typo.main`.
- Establish baseline test helpers: deterministic server harness (`MemFs` + `Tasks.Deterministic` + in-process `Channel`), `verify.property` tests, and `tui.TestApp` frame snapshot tests.

---

## Milestone 1 (v0.1) — Minimal Daily-Driver TUI Editor (Completed)

**Goal**: Open, edit, search, undo, and save a real Blood file smoothly in the terminal.

- **`typo_core`**:
  - UTF-8 **Rope** with `TextMetrics` (bytes, chars, lines, UTF-16 units) + property tests (`verify`).
  - **`ChangeSet`** atomic edits and **Undo Tree** (`C-/`, `C-M-/`).
  - **`Selections`** (single cursor + Emacs mark/region `C-Space`, `C-x C-x`, plus core multi-cursor mechanics).
  - **Kill Ring** (`C-k`, `C-w`, `M-w`, `C-y`).
  - **Keymap Trie** + **Command Registry** with pure Emacs default bindings.
- **`typo_proto` & `typo_server` (in-process mode)**:
  - `ClientEvent` / `ServerMsg` / `ViewFrame` semantic protocol over `std.sync.Channel`.
  - Basic file load/save (`std.sys.Fs`), dirty tracking, incremental search (`C-s` / `C-r`).
- **`typo_tui`**:
  - Full-screen terminal app on `pkg/tui`: line-numbered editor viewport, cursor & region highlighting, clean statusline, and transient message area.
  - Proper UTF-8 display width handling (`str_width`) and bracketed paste.

**Exit criteria**: You can comfortably edit and save `.blood` files in `typo` with Emacs chords, undo/redo, region kill/yank, and `C-s` search.

---

## Milestone 2 (v0.2) — "Helix Glass" UI, Multi-Buffer, Splits & Multi-Cursor (Completed)

**Goal**: Deliver the signature Emacs + Helix experience.

- **Instant Prefix Key-Hint Popups**:
  - Bottom-right floating overlay rendered directly from the live Keymap Trie whenever `C-x`, `C-c`, `M-g`, `M-s`, or nested prefixes are active.
- **Unified Floating Picker Engine (with Live Preview)**:
  - `M-x` — fuzzy command palette with live keybindings & docstrings.
  - `C-x b` — buffer switcher with live preview.
  - `C-x C-f` — path-aware file finder / creator with preview.
  - `C-x p f` — project-wide fuzzy file picker (`walk` + `fuzzy`) streamed asynchronously.
  - `M-s g` / `C-x p g` — project-wide regex/text search (`walk` + `regex`) with live match preview.
  - `M-y` — kill-ring picker with preview.
- **Buffers & Binary Split Panes**:
  - Multiple buffers (`*scratch*`, `*messages*`, file buffers), multiple panes on the same buffer (`C-x 2`, `C-x 3`, `C-x 0`, `C-x 1`, `C-x o`).
- **First-Class Multi-Cursor Commands**:
  - `M-s n` (add cursor at next match), `M-s m` (select regex matches in region), `M-s l` (cursors on each line in region), multi-cursor kill/yank, `C-g` collapse.
- **Zero-compile `config.toml`**:
  - Themes, editor options (scrolloff, tab width, line numbers), and user keybinding overrides.

**Exit criteria**: `typo` feels unmistakably like "Emacs chords + Helix menus & pickers" and is genuinely fun to work in across a multi-file repo.

---

## Milestone 3 (v0.3) — Daemon/Client Mode, Syntax Highlighting & Git

**Goal**: True client/server sessions plus rich visual context in the buffer.

- **Daemon & Client Transport**:
  - `typo --daemon` listening on a Unix domain socket with framed `cbor`/`msgpack` `typo_proto` messages.
  - `typo attach [FILES...]` connecting TUI clients to a running daemon with independent viewports/pane layouts and shared buffers/kill ring.
- **Syntax Highlighting**:
  - Incremental `tree_sitter` parsing in background tasks (with `syntax` fallback for quick highlighting), emitting semantic highlight spans in `ViewFrame`.
  - Tree-sitter-powered structural motions / text objects (expand selection to AST node, jump to function/struct).
- **Git & File Watching**:
  - `git` + `diff` integration for live gutter signs (`+`, `~`, `-`), statusline branch, and `C-x v` menu (changed files picker with diff preview, next/prev hunk).
  - `watch` integration for detecting external file changes cleanly.

---

## Milestone 4 (v0.4) — LSP Intelligence & `typo_std` Blood SDK

**Goal**: Make `typo` a full IDE-grade editor for Blood (and other languages) and stabilize the Blood extension API.

- **LSP Client (`jsonrpc`)**:
  - Language server lifecycle management per project root (starting with `blood lsp`!).
  - Diagnostics gutter + `C-c d` diagnostics picker + `M-g n`/`p` navigation.
  - Floating completion popup, `C-c h` hover docs, `M-g d`/`r`/`i`/`t` goto definition/references/implementation, `M-g s`/`S` document & workspace symbol pickers, `C-c a` code actions, `C-c r` rename, `C-c f` formatting.
- **`typo_std` Extension SDK**:
  - Stabilize public Blood APIs for custom commands, modes, hooks, keymaps, pickers, and overlays.
  - Document and test a sample custom user package (`examples/custom_typo/`) showing capability-sandboxed Blood extensions.

---

## Milestone 5 (v0.5) — Native Desktop GUI Client (`typo_ui`)

**Goal**: Prove out the Server/Client semantic protocol with a native GPU desktop frontend.

- Build `packages/typo_ui` on Blood's `pkg/ui` + `pkg/ui.app` + `pkg/ui.tokens`.
- Consume the *exact same* `typo_proto` `ViewFrame` stream (in-process or attached to `typo --daemon`).
- Native typography, HiDPI rendering, smooth scrolling, rounded floating pickers & prefix-hint cards, and OS clipboard/file dialogs (`ui.desktop`).
- Seamless coexistence: attach both `typo_tui` and `typo_ui` to the same live `typo --daemon` session.

---

## Non-Goals (For Now)

To keep scope sharp and shipping velocity high:
- No embedded Lisp/Lua scripting VM (Blood + `typo_std` + `config.toml` is the extensibility story).
- No Vim modal Normal/Insert layer in core (though someone could build one as a Blood minor mode later!).
- No kitchen-sink built-in email client, web browser, or org-mode clone in core—keep the core tight and let Blood packages build rich modes on top of `typo_std`.
