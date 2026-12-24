# Vision & User Experience

## 1. Core Identity: "Emacs's Ergonomics, Helix's Glass"

`typo` is an Emacs-inspired editor built for modern software engineering in Blood.

- **Modeless, chord-driven editing (Emacs)**: Open a file and type immediately. Movement and editing rely on classic `Ctrl` (`C-`) and `Meta`/`Alt` (`M-`) chords and pure Emacs prefixes (`C-x`, `C-c`, `M-g`, `M-s`, `M-x`).
- **Discoverable, floating UI (Helix)**: Every prefix key opens a crisp, zero-latency key-hint popup. Global commands open centered floating fuzzy pickers with live, syntax-highlighted previews instead of cramped single-line minibuffers.
- **Batteries included (Helix)**: Tree-sitter syntax highlighting, project-wide fuzzy search, Git gutters/status, and LSP support work out of the box with sane defaults and zero required boilerplate.
- **Programmable in Blood (Emacs / XMonad)**: Rather than embedding a slow custom scripting VM, `typo` exposes a strong Blood standard library (`typo_std`) so users and plugin authors can extend commands, modes, hooks, and pickers directly in type-checked, capability-sandboxed Blood.

---

## 2. UI Philosophy ("Helix Glass")

The visual language aims to stay calm and minimal during editing, then surface rich, contextual overlays the moment you ask for navigation, commands, or code intelligence:

1. **Main Workspace**
   - Clean viewport with optional line numbers, Git change gutter (`+`, `~`, `-`), and diagnostic indicators.
   - Subtle buffer bar / tab indicators when multiple buffers are open.
   - Single-row statusline showing: buffer name & dirty state, cursor/selection count (`1 sel` or `4 sels`), `line:col`, active major mode, Git branch, and LSP status.
2. **Instant Prefix Key-Hint Popups (Built-in `which-key`)**
   - Pressing any prefix (`C-x`, `C-c`, `M-g`, `M-s`, `C-x p`, `C-x v`, etc.) opens a floating bottom-right panel listing every valid continuation key, its command title (or `+submenu` label), and optional short hint.
   - Driven directly from the live **Keymap Trie**—popups can never drift out of sync with user bindings or active modes.
3. **Centered Floating Pickers with Live Preview**
   - Two-pane floating modal: fuzzy input + ranked candidate list on the left; live syntax-highlighted preview (scrolled to the target line/match) on the right.
   - Used uniformly for files, buffers, project search, symbols, diagnostics, commands (`M-x`), kill ring (`M-y`), and undo history.
   - Navigation inside pickers respects Emacs muscle memory (`C-n`/`C-p`, `C-v`/`M-v`, `Ret`, `C-g` to cancel).
4. **Contextual Code Overlays**
   - Floating completion menu at cursor, LSP hover documentation box, signature help, and inline/virtual diagnostic annotations.
5. **Universal `C-g` (`keyboard-quit`)**
   - Always safe, always predictable. Pressing `C-g` walks one step back toward calm editing:
     1. Dismisses an open picker, hover popup, or active prefix sequence.
     2. Cancels incremental search (restoring prior viewport/selection).
     3. Collapses multiple cursors back to the primary cursor and deactivates the mark.

---

## 3. Pure Emacs Keymap & Prefix Design

`typo` commits to **pure Emacs prefixes** rather than introducing Vim-style modal Normal/Insert states or a separate Space leader.

### Core Motion & Editing Chords

| Key | Command | Notes |
|---|---|---|
| `C-f` / `C-b` | Forward / backward char | Arrow keys also work identically |
| `C-n` / `C-p` | Next / previous line | Preserves desired visual column |
| `C-a` / `C-e` | Line start / line end | Smart toggle between indentation and col 0 optional |
| `M-f` / `M-b` | Forward / backward word | Unicode word-boundary aware |
| `M-a` / `M-e` | Backward / forward sentence | Paragraph-aware sentence motion |
| `M-{` / `M-}` | Backward / forward paragraph | Blank-line delimited blocks |
| `M-m` | Back to indentation | First non-whitespace char on current line |
| `M-r` | Move to window line | Cycles cursor center → top → bottom without scrolling |
| `C-v` / `M-v` | Page down / page up | Half/full-page configurable |
| `M-<` / `M->` | Start / end of buffer | |
| `C-l` | Recenter viewport | Cycles center → top → bottom |
| `C-d` / `Backspace` | Delete char forward / backward | |
| `M-d` / `M-Backspace` | Kill word forward / backward | Pushes to kill ring |
| `C-k` | Kill to end of line | Consecutive kills append to top kill-ring slot |
| `C-Space` | Set / toggle mark | Activates region on all cursors |
| `C-w` / `M-w` | Kill / copy region | |
| `C-y` | Yank (paste) | Multi-cursor aware |
| `M-y` | Kill ring picker | Opens floating picker with live preview (modernized `yank-pop`) |
| `C-/` (and `C-_`) | Undo | Traverses undo tree |
| `C-M-/` (and `M-_`) | Redo | Explicit redo on active undo branch |
| `C-s` / `C-r` | Incremental search forward / backward | Highlights all matches + match counter |
| `M-x` | Command palette | Floating fuzzy picker of all commands + bound keys |
| `C-g` | Universal cancel / quit | |

### Prefix Families (All Show Helix-Style Hint Popups)

| Prefix | Domain | Key Subcommands |
|---|---|---|
| `C-x` | Files, buffers, windows, global | `C-x C-f` find file (path-aware picker + preview), `C-x C-s` save, `C-x s` save all, `C-x b` buffer picker, `C-x k` kill buffer, `C-x 2`/`3` split horizontal/vertical, `C-x 0`/`1` close pane/only pane, `C-x o` cycle panes, `C-x C-x` swap point & mark, `C-x C-c` quit client |
| `C-x p` | Project | `C-x p f` project fuzzy file picker, `C-x p g` project grep picker, `C-x p b` project buffers, `C-x p s` switch project |
| `C-x v` | Version Control (Git) | `C-x v s` changed files picker + diff preview, `C-x v d` buffer diff, `C-x v b` blame popup, `C-x v ]`/`[` next/prev hunk |
| `C-c` | Mode-local & LSP / Code | `C-c a` code actions picker, `C-c r` LSP rename, `C-c f` format buffer, `C-c d` diagnostics picker, `C-c h` hover docs popup, `C-c c` toggle comment |
| `M-g` | Goto & Navigation | `M-g g` goto line, `M-g d` goto definition, `M-g t` type definition, `M-g i` implementation, `M-g r` references picker, `M-g s` document symbols picker, `M-g S` workspace symbols picker, `M-g n`/`p` next/prev diagnostic |
| `M-s` | Search & Multi-Cursor | `M-s g` project grep picker, `M-s o` buffer line/occur picker, `M-s r` query-replace, `M-s m` select regex matches in region (spawns multi-cursors), `M-s n` add cursor at next match, `M-s l` split region into per-line cursors |

> **Terminal compatibility note**: Default bindings stick to chords reliably decoded across standard terminals (`C-a..z`, `C-Space`, `C-/`, `M-<key>`, arrows), while automatically taking advantage of the Kitty keyboard protocol / CSI-u when the host terminal supports it (enabling chords like `C-;`, `C-.`, `C-S-<key>` for user customization).

---

## 4. Unified Selection Model (Point + Mark + First-Class Multi-Cursor)

Emacs's `(mark, point)` and Helix's `(anchor, head)` are the exact same abstraction. `typo` unifies them into first-class **multi-selections**:

- Every cursor is a `Selection { anchor, head, active }`.
- A buffer view always holds a non-empty, sorted, non-overlapping list of selections plus a `primary` index.
- **Classic single-cursor Emacs feel**: With 1 selection and `active: false`, `head` is point. Pressing `C-Space` sets `anchor = head` and `active = true`, turning movement into region selection. `C-x C-x` swaps `anchor` and `head`.
- **Seamless multi-cursor**:
  - `M-s n` adds a new selection at the next occurrence of the current word or active region.
  - `M-s m` splits/selects every regex match inside the current region (Helix's `s`, natively in Emacs).
  - `M-s l` turns a multi-line region into one cursor per line.
  - Every motion, insert, delete, kill, and yank runs across *all* selections atomically as a single undo transaction.
- **Multi-cursor kill ring**:
  - Killing with `N` cursors saves `N` text slots in one kill-ring entry.
  - Yanking with `N` cursors pastes 1-to-1; yanking with 1 cursor joins the slots with newlines.

---

## 5. Modernized Emacs-isms (What We Keep vs. What We Rethink)

| Concept | Keep (Timeless) | Modernize |
|---|---|---|
| **Buffers & Windows** | Buffers are decoupled from files and windows (`*scratch*`, `*messages*`, `*diagnostics*`, multiple windows on one buffer). | Predictable binary-tree split panes instead of heuristic window splitting. |
| **Completion & Search** | `M-x`, `C-x C-f`, `C-x b`, `C-s`/`C-r`. | Replace cramped 1-line minibuffer completion with Helix-style floating fuzzy pickers + live preview. |
| **Discoverability** | Self-documenting commands & keymaps. | Instant key-hint popups on every prefix; searchable `M-x` showing live bindings and docstrings. |
| **Undo** | Never silently lose edited history. | Modern **Undo Tree** with linear `C-/` undo + explicit redo (`C-M-/`) rather than Emacs's undo-as-an-edit loop. |
| **Kill Ring** | `C-k`, `C-w`, `M-w`, `C-y`. | `M-y` opens a floating kill-ring picker with preview (and multi-cursor slot support). |
| **Files & Defaults** | Reliable saving, encoding awareness, auto-revert options. | UTF-8 by default, no `foo~`/`#foo#` clutter in working directories (centralized recovery dir if enabled), smooth scrolloff margin, Git gutter, Tree-sitter + LSP out of the box. |
| **Extensibility** | Everything is a named command; modes and hooks compose behavior. | Zero-compile `config.toml` for everyday settings + native Blood SDK (`typo_std`) for deep customization. |
