# Development Roadmap & Checklist

This is the living progress tracker for `typo`. Milestones are structured so `typo` is usable for editing its own Blood source files from v0.1 onward, then layers in Helix-grade UI polish, daemon mode, language intelligence, and native Blood extensibility.

---

## Milestone 0 — Workspace & Foundation

**Goal**: Set up the Blood workspace and establish strict CI/testing habits.

- [x] Convert single-package scaffold into a Blood workspace (`workspace.blood`) with member packages:
  - `pkg/typo/core` (`typo.core`, `caps: []`)
  - `pkg/typo/proto` (`typo.proto`, `caps: []`)
  - `pkg/typo/std` (`typo.std`, `caps: []`)
  - `pkg/typo/server` (`typo.server`)
  - `pkg/typo/tui` (`typo.tui`)
  - `app/typo` (`typo`, entry `typo.main`)
- [x] Lock first-party Blood dependencies (`tui`, `terminal`, `verify`) in `package.lock` and verify `blood check`, `blood test`, and `blood build`.
- [x] Establish deterministic test harnesses (`MemFs`, `PoolTasks`, `verify.property`, `tui.TestApp`).

---

## Milestone 1 (v0.1) — Minimal Daily-Driver TUI Editor

**Goal**: Open, edit, search, undo, and save real Blood files smoothly in the terminal.

- [x] **`typo.core`**:
  - [x] UTF-8 B-tree **Rope** with `TextMetrics` (`bytes`, `chars`, `lines`, `utf16_units`) + `verify.property` tests
  - [x] Atomic multi-cursor **`ChangeSet`** edits with exact inverse generation and forward offset mapping
  - [x] Flat-arena **Undo Tree** (`C-/`, `C-M-/`) with exact dirty tracking + `verify.property` round-trip tests
  - [x] Unified **Point+Mark / Multi-Selection** engine (`C-Space`, `C-x C-x`, full Emacs motion chords)
  - [x] Multi-cursor-aware **Kill Ring** (`C-k`, `C-w`, `M-w`, `M-d`, `M-Backspace`, `C-y`)
  - [x] **Keymap Trie** (`std.OrderedMap`) + **Command Registry** with pure Emacs default bindings
- [x] **`typo.proto` & `typo.server` (in-process mode)**:
  - [x] Semantic `ClientEvent` / `ServerMsg` / `ViewFrame` protocol over `std.sync.Channel`
  - [x] File load/create/save (`std.sys.Fs`), dirty tracking, incremental search (`C-s` / `C-r`), viewport scrolloff, `C-l` recenter
- [x] **`typo.tui` & `app/typo`**:
  - [x] Full-screen terminal UI on `pkg/tui`: line numbers, cursor/region/search spans, escape sanitization, statusline, bracketed paste
  - [x] Live native binary (`./typo [FILES...]`, `--help`, `--version`)

---

## Milestone 2 (v0.2) — "Helix Glass" UI, Multi-Buffer, Splits, Pickers & Mouse

**Goal**: Deliver the signature Emacs + Helix experience.

- [x] **Instant Prefix Key-Hint Popups**:
  - [x] Bottom-right floating rounded overlay rendered directly from the live Keymap Trie (`C-x`, nested `C-x p`, `M-s`, `M-g`)
- [x] **Unified Floating Two-Pane Picker Engine (with Live Preview)**:
  - [x] `M-x` — fuzzy command palette with live keybinding badges & doc preview
  - [x] `C-x b` — buffer switcher with live buffer preview
  - [x] `C-x C-f` — path-aware file finder / creator with preview
  - [x] `C-x p f` — project-wide fuzzy file picker (`fuzzy`)
  - [x] `M-s g` / `C-x p g` — live project-wide regex/text grep (`regex`) with match-highlighted preview
  - [x] `M-s o` — buffer occur (line filter) picker with preview
  - [x] `M-y` — kill-ring picker with full preview before yanking
- [x] **Multi-Buffer & Binary Split Panes**:
  - [x] Multiple buffers (`*scratch*`, `*messages*`, open files) + subtle top buffer tab bar
  - [x] Binary split pane layout (`C-x 2`, `C-x 3`, `C-x 0`, `C-x 1`, `C-x o`), `C-x k` kill buffer, `C-x s` save all
  - [x] Multiple panes editing the same buffer simultaneously with independent selections/scroll
- [x] **First-Class Multi-Cursor & Goto**:
  - [x] `M-s n` (add cursor at next match), `M-s m` (select regex matches in region), `M-s l` (cursors on each line), `M-g g` (goto line), `C-g` collapse
- [x] **First-Class Mouse & Terminal Input Polish**:
  - [x] Clickable buffer tabs, clickable picker rows (double-click confirm + backdrop dismiss), clickable prefix-hint entries
  - [x] Exact split-pane hit-testing (`rt.node_inner_rect`): click, drag-select with edge auto-scroll, double-click word, triple-click line, Shift+click extend, Alt/Ctrl+click multi-cursor, hovered-pane wheel scroll
  - [x] Kitty keyboard protocol compatibility (`M-<` / `M->` shifted chords, ignoring standalone modifier/functional PUA keycodes)
- [x] **Zero-compile `config.toml`**:
  - [x] `.typo.toml` / `~/.config/typo/config.toml` parsing (`tab_width`, `use_tabs`, `scrolloff`, `line_numbers`, `[keys]` overrides)
- [x] **Emoji, Unicode, & Stability Polish Pass**:
  - [x] Full grapheme-cluster motion/deletion & wide-character display-column support (ZWJ/skin-tone emojis, CJK, literal `\t` expansion, exact mouse click & `sticky_col` alignment, CRLF `\r\n`)
  - [x] Rope B-tree uniform balancing, undo typing coalescing, multi-cursor safety (adjacent cursors, same-line kills, `M-s n` wraparound), backward kill prepend
  - [x] Dirty-buffer safety (`C-x C-c` / `C-x k` confirmation, `SaveAs` for `*scratch*`), paste routing into pickers/prompts/search, per-pane horizontal & vertical scrolling, dynamic line-number gutter, per-buffer cursor memory, vertical split dividers
- [x] **Remaining Polish (can fold into M3/M4)**:
  - [x] Configurable color themes in `config.toml` + live Theme Picker (`C-x t` / `M-x theme`)
  - [x] Non-blocking, cancellable parallel grep & workspace indexing (`std.tasks.par_map_dynamic` + `scope` + `CancelToken`)
  - [x] Replace hardcoded directory skip list in `picker.blood` with real `.gitignore`-aware project walking (`walk.Ignore`)
  - [x] Highlight matched characters in picker rows (`fuzzy.Matcher.match_indices`)
  - [x] Smart-case incremental search (`std.text.find_fold_from`) for `C-s` / `C-r`
  - [x] Typo-tolerant *"Did you mean?"* suggestions (`std.text.damerau_levenshtein`) for `config.toml` warnings and unknown `M-x` commands
  - [x] Optional soft line wrapping & middle-ellipsis truncation (`ui.tokens.wrap_break` / `next_wrapped_line` / `fit`)

---

## Milestone 3 (v0.3) — Daemon/Client Mode, Syntax Highlighting & Git

**Goal**: True client/server sessions plus rich visual context in the buffer.

- [x] **Daemon & Client Transport**:
  - [x] Multi-client `DaemonHub` with `@derive(bind.Pack)` length-prefixed binary wire protocol (`typo.proto`) + 128-bit random session token auth
  - [x] `typo --daemon [--session NAME]` listening on loopback TCP (`127.0.0.1:0` via `std.sys.Net`, writing `$XDG_RUNTIME_DIR/typo/<NAME>.session`), `typo --stop [--session NAME]`
  - [x] `typo attach [--session NAME] [FILES...]` connecting live TUI clients via `terminal.WakeChannel` wakers with independent pane layouts/viewports, shared buffers/kill ring, and live cross-client frame broadcasts
- [x] **Syntax Highlighting & Themes**:
  - [x] Multi-language stateful syntax highlighting via Blood's `syntax` package (Blood, Rust, TypeScript/JS, Python, Shell, JSON, C/C++, SQL, Diff) + Markdown (including fenced code block delegation!) & TOML, emitting semantic `SyntaxTone` spans in `ViewFrame` and picker previews
  - [x] Built-in theme palette system (`tokyo-night`, `catppuccin-mocha`, `gruvbox-dark`, `rose-pine`, `nord`, `one-light`) configurable via `config.toml` and live-switchable via `C-x t` / `M-x`
  - [x] Optional `tree_sitter` AST structural motions / text objects (expand selection to AST node, jump to function/struct)
- [x] **Git Integration & `C-x v` Menu**:
  - [x] Native `git` + `diff` integration (zero shelling out!) for live colored gutter signs (`▎` Added/Modified, `▁` Deleted), statusline Git branch (`[git:main]`), and `C-x v` menu (`C-x v s` changed files picker with syntax-highlighted unified diff preview, `C-x v d` buffer diff, `C-x v ]` / `C-x v [` next/prev hunk, `C-x v r` refresh)
  - [x] Commit log picker `C-x v l` (`git.rev.Walk`)
  - [x] Incremental live Git gutter diffs (`diff.Differ`) and 3-way merge / external-edit conflict resolution (`diff.merge_lines_3way`)
  - [x] Live filesystem watcher (`watch`) for auto-reloading clean buffers on external edits and refreshing Git status / workspace index

---

## Blood Stdlib & Terminal Polish Backlog

**Goal**: Leverage Blood's built-in `std` and first-party packages for data safety, terminal ergonomics, persistence, and power-user workflows.

- **Data Safety & Persistence (`std`)**:
  - [x] Crash-safe atomic saves (`std.sys.Fs.write_atomic`) for buffer writes, config creation, and daemon session files
  - [x] External-modification guard (`std.sys.Fs.stat` mtime/size tracking before save) + `M-x revert-buffer`
  - [x] Safe bounded previews & binary skipping (`std.sys.Fs.read_regular_bounded` + `diff.is_binary`)
  - [x] Persistent compressed undo trees & crash-recovery snapshots (`std.compress.zstd` + `bind.Pack`, `M-x buffer.recover` / `buffer.discard-recovery`)
  - [x] Debounced LSP `didChange` / Git diff refresh (`poll_host` idle timer + instant pre-query flush + adaptive LSP actor polling)
- **Terminal & Theme Ergonomics (`terminal`, `ui.tokens`, `color`)**:
  - [x] System clipboard sync via OSC 52 with tmux/screen passthrough (`terminal.clip_seq_for`)
  - [x] Wavy diagnostic undercurls (`ui.tokens.ATTR_UNDERCURL`) for LSP errors and warnings
  - [x] Dynamic window title (`rt.set_title`) & per-mode cursor shapes (`rt.set_cursor_shape`)
  - [x] Perceptually uniform surface tinting & contrast-checked theme derivation (`color` Oklab + WCAG 2.1 AA across all 223 themes)
- **Extended Workspace Capabilities (`pty`/`vt`, `kv`/`bsqlite`)**:
  - [x] Integrated terminal pane (`pty` + `vt`) (`M-x term` / `C-x p t` split terminal buffer inside `typo` panes and daemon sessions, with char/line copy mode & live `SIGWINCH` resize)
  - [x] Persistent MRU/frecency ranking in pickers, cross-session cursor/scroll memory, and workspace caches (`kv`)

---

## Milestone 4 (v0.4) — LSP Intelligence & `typo.std` Blood SDK

**Goal**: Make `typo` a full IDE-grade editor for Blood (and other languages) and stabilize the Blood extension API.

- **LSP Client (`jsonrpc` + `std.sys.spawn_io`)**:
  - [x] **4.1 — Transport, Lifecycle & Live Diagnostics**:
    - [x] Background async LSP actor (`pkg/typo/server/lsp.blood`) over piped stdio with `Content-Length` JSON-RPC framing, waking the TUI via `terminal.WakeChannel`
    - [x] Default `blood lsp` integration + `[lsp.<lang>]` overrides in `config.toml`
    - [x] Document sync (`initialize`/`initialized`, `didOpen`, `didChange`, `didSave`, `didClose`, clean `shutdown`/`exit`)
    - [x] Live diagnostics gutter (`●`/`▲`/`i`), UTF-16 token underlines (`DiagError`/`DiagWarning`), statusline badge (`[lsp:blood E:N W:M]`), `C-c d` Diagnostics Picker with live preview, and `M-g n`/`p` navigation
  - [x] **4.2 — Navigation & Hover**: `C-c h` Markdown/code-highlighted hover docs popup, `M-.` / `M-g d` goto definition + `M-,` / `M-g b` jump-back stack, `M-g s` document symbols picker, `M-g w` workspace symbols picker, `M-g r` references picker
  - [x] **4.3 — Interactive Editing Intelligence**: floating completion popup (`C-c c` / `M-/` / `M-Tab` with live fuzzy filtering, Markdown/code doc previews, click/Tab/Ret accept & atomic `C-/` undo), `C-c r` multi-file workspace rename, `C-c a` code actions picker (with `WorkspaceEdit` + `workspace/executeCommand` + `workspace/applyEdit`), and `C-c f` document formatting
- [x] **4.4 — `typo.std` Extension SDK**:
  - [x] Stabilize public Blood APIs for custom commands, modes, hooks, keymaps, pickers, and overlays
  - [x] Document and test a sample custom user package (`examples/custom_typo/`) showing capability-sandboxed Blood extensions

---

## Milestone 5 (Future) — Native Desktop GUI Client (`typo.ui`)

**Goal**: Prove out the Server/Client semantic protocol with a native GPU desktop frontend.  
**Status**: Deferred while Blood's native GUI stack (`pkg/ui` / `pkg/ui.desktop`) matures; Typo's semantic protocol, pure snapshots, shared Oklab palette engine, and 6-actor `ServerRuntime` are ready. See [`GUI_READINESS.md`](./GUI_READINESS.md) for the full Blood `0.0.22` assessment and resume spike checklist.

- [ ] Build `pkg/typo/ui` (`typo.ui`) on Blood's `pkg/ui` + `pkg/ui.app` + `pkg/ui.tokens` + `motion`
- [ ] Consume the exact same `typo.proto` `ViewFrame` stream (in-process or attached to `typo --daemon`)
- [ ] Native typography, HiDPI rendering, smooth spring scrolling, rounded floating pickers & prefix-hint cards, and OS clipboard/file dialogs (`ui.desktop`)
- [ ] Seamless coexistence: attach both `typo.tui` and `typo.ui` to the same live `typo --daemon` session

---

## Non-Goals (For Now)

To keep scope sharp and shipping velocity high:
- No embedded Lisp/Lua scripting VM (Blood + `typo.std` + `config.toml` is the extensibility story).
- No Vim modal Normal/Insert layer in core (though someone could build one as a Blood minor mode later!).
- No kitchen-sink built-in email client, web browser, or org-mode clone in core—keep the core tight and let Blood packages build rich modes on top of `typo.std`.
