# System Architecture

## 1. Architectural Goals

1. **True Server / Client separation**: Support both a terminal frontend (`pkg/tui`) now and a native desktop GUI frontend (`pkg/ui`) later, plus optional shared live sessions (`typo --daemon` / `typo attach`).
2. **Zero-overhead standalone default**: Running `typo main.blood` starts the server and TUI client *in-process* over typed channels—no socket setup latency, no serialization cost.
3. **Blood-native purity & determinism**: Isolate editor logic behind explicit Blood effects (`needs`/`fails`/`provide`) so core editing, keymaps, pickers, and server transitions can be unit-tested and property-tested deterministically with `MemFs`, `Tasks.Deterministic`, `tui.TestApp`, and `verify`.
4. **Strong Standard Library (`typo_std`)**: Build `typo` itself on top of a clean, public Blood SDK so power users and third-party packages extend the editor in Blood with full type safety and capability sandboxing.

---

## 2. Server / Client Split & Semantic UI Protocol

A classic mistake in client-server editors is choosing the wrong abstraction boundary:
- Sending raw terminal cells ties the server to a monospace TUI and breaks native GUIs.
- Replicating full text ropes onto every client creates complex distributed-state sync bugs.

`typo` uses a **Semantic UI Protocol**:

```text
┌────────────────────────────────────┐      ┌────────────────────────────────────┐
│        TUI Client (typo_tui)       │      │    Future GUI Client (typo_ui)     │
│        Built on Blood pkg/tui      │      │       Built on Blood pkg/ui        │
│                                    │      │                                    │
│ • Raw terminal input & resize      │      │ • Native window input, mouse, HiDPI│
│ • Renders semantic ViewFrames      │      │ • Renders semantic ViewFrames      │
│ • Cell layout, box drawing, color  │      │ • Fractional scroll, springs, fonts│
│ • Local clipboard integration      │      │ • Native OS clipboard & dialogs    │
└──────────────────┬─────────────────┘      └──────────────────┬─────────────────┘
                   │ ClientEvent / ServerFrame                 │
                   │ (In-process Channel OR Unix Socket+CBOR)  │
┌──────────────────▼───────────────────────────────────────────▼─────────────────┐
│                          Typo Server (typo_server)                             │
│                                                                                │
│ • Buffer store (Ropes, Undo Trees, Marks, Dirty/Save state)                    │
│ • Per-client Viewports, Pane Split Trees, Multi-Selections, Scroll state       │
│ • Command Registry, Keymap Trie, Prefix state, Modes, Hooks, Kill Ring         │
│ • Semantic Frame Builder (visible line slices, highlight spans, overlays)      │
│                                                                                │
│   Background Services (scoped std.tasks.Tasks + std.sync.Channel)              │
│   ┌────────────┐ ┌────────────┐ ┌──────────────┐ ┌───────────┐ ┌────────────┐  │
│   │ File Index │ │   Watcher  │ │ Tree-sitter  │ │    Git    │ │    LSP     │  │
│   │ walk+fuzzy │ │   watch    │ │ tree_sitter  │ │ git+diff  │ │  jsonrpc   │  │
│   └────────────┘ └────────────┘ └──────────────┘ └───────────┘ └────────────┘  │
└────────────────────────────────────────────────────────────────────────────────┘
```

### Responsibility Boundary

| Layer | Owns | Does *Not* Own |
|---|---|---|
| **Server (`typo_server`)** | Buffers, undo trees, selections, pane layout trees, keymaps, commands, pickers, prefix-popup state, LSP, Tree-sitter, Git, file watcher, kill ring | Terminal escape codes, pixel fonts, windowing APIs, cell rendering |
| **Client (`typo_tui` / `typo_ui`)** | Viewport size, raw keyboard/mouse/paste events, theme palette rendering, frame diffing/flushing, OS clipboard bridge | Text editing logic, buffer ropes, LSP state, keymap resolution |

### Semantic Protocol Messages (`typo_proto`)

The protocol is defined as plain Blood structs/enums (serializable via Blood's `cbor` or `msgpack` for sockets, or passed directly by `move` over `std.sync.Channel` in-process):

- **Client → Server (`ClientEvent`)**:
  - `Hello { client_kind: ClientKind, cols: u32, rows: u32, capabilities: ClientCaps }`
  - `Key(KeyEvent)` (normalized key + `Ctrl`/`Meta`/`Shift`/`Super` modifiers)
  - `Paste(str)` (bracketed paste — inserted atomically without triggering chords)
  - `Mouse(MouseEvent)` (click/drag/scroll in pane coordinates)
  - `Resize { cols: u32, rows: u32 }`
  - `FocusChanged(bool)`
  - `ClipboardReply { req_id: u64, text: Option<str> }`
  - `Disconnect`
- **Server → Client (`ServerMsg`)**:
  - `Frame(ViewFrame)` — immutable semantic snapshot (or revision-tagged delta) containing:
    - `layout: PaneTree` with each visible pane's `VisibleLine` slice (UTF-8 text + semantic `StyleSpan`s such as `Syntax.Keyword`, `Diag.Error`, `Selection.Active`, `Search.Match`), gutter entries (line number, Git hunk mark, diagnostic severity), and cursor positions/shapes.
    - `statusline: StatusModel` (buffer title, dirty flag, selection count, cursor pos, mode name, git branch, LSP status, transient message).
    - `overlays: Vec<OverlayModel>`:
      - `PrefixHint { prefix_label, entries: Vec<KeyHintEntry> }`
      - `Picker { title, query, cursor, items: Vec<PickerRow>, selected, preview: Option<PreviewPane> }`
      - `Completion { anchor_pos, items, selected }`
      - `Hover { anchor_pos, markdown: str }`
      - `Prompt { label, input, cursor }`
  - `SetTitle(str)`
  - `ClipboardSet(str)` / `ClipboardGet { req_id: u64 }`
  - `Shutdown`

### Two Runtime Transports, One Codepath

1. **In-Process Standalone (Default: `typo [FILES...]`)**
   - Main process spawns the server loop inside a `std.tasks` scope and attaches `typo_tui` via a pair of `std.sync.Channel<ClientEvent>` / `std.sync.Channel<ServerMsg>`.
   - Zero socket overhead, zero serialization overhead, immediate clean shutdown on exit.
2. **Daemon + Client (`typo --daemon` / `typo attach [FILES...]`)**
   - Server binds a local Unix domain socket (e.g. `$XDG_RUNTIME_DIR/typo/<session>.sock`).
   - Messages are length-prefixed `cbor` (or `msgpack`) frames.
   - Multiple clients (a TUI session in tmux + a GUI window on desktop) can attach simultaneously, sharing open buffers, kill ring, Git cache, and warm LSP servers while maintaining independent pane layouts and viewports.

---

## 3. Blood Workspace & Package Layout

Organizing `typo` as a Blood workspace (`workspace.blood`) enforces clean dependency boundaries and makes `typo_std` reusable by external user configs and plugins:

```text
typo/
├── workspace.blood
├── package.lock            # Pinned Blood first-party packages (tui, terminal, verify, ...)
├── docs/                   # Design documentation
├── pkg/typo/
│   ├── core/               # `typo.core` (caps: []) — Pure, zero-IO data structures & editing math
│   │                       # (Rope, Selections, UndoTree, Buffer, KeymapTrie, KillRing)
│   ├── proto/              # `typo.proto` (caps: []) — Shared ClientEvent / ServerMsg / ViewFrame types
│   ├── std/                # `typo.std` (caps: []) — Strong Standard Library for extending Typo
│   │                       # (Command, Context, Motion, TextObject, Mode, Hook, Picker API)
│   ├── server/             # `typo.server` — Stateful server engine + async services
│   │                       # (walk, watch, fuzzy, tree_sitter, git, diff, jsonrpc/LSP)
│   ├── tui/                # `typo.tui` — Terminal frontend built on Blood's pkg/tui + pkg/terminal
│   └── ui/                 # (v0.5+) `typo.ui` — Native GUI frontend built on Blood's pkg/ui + pkg/ui.app
└── app/typo/               # `typo` binary (entry: `typo.main`, CLI, config.toml loader, default modes)
```

### First-Party Blood Packages Leveraged

| Capability | Blood Package | Used In |
|---|---|---|
| Terminal UI & input | `tui`, `terminal`, `ui.tokens` | `typo_tui` |
| Native Desktop GUI (later) | `ui`, `ui.app`, `ui.desktop`, `ui.inbox` | `typo_ui` |
| Incremental syntax parsing | `tree_sitter`, `syntax` | `typo_server` |
| Fuzzy pickers & search | `fuzzy`, `regex`, `walk` | `typo_server` |
| Live workspace state | `watch`, `git`, `diff` | `typo_server` |
| LSP & daemon framing | `jsonrpc`, `cbor` / `msgpack` | `typo_server`, `typo_proto` |
| Configuration | `toml`, `config` | `typo_app` |
| Testing & verification | `verify`, `std.sys.MemFs`, `std.tasks.Tasks.Deterministic` | all packages |

---

## 4. Extensibility Model: TOML + Native Blood SDK (`typo_std`)

`typo` offers a two-tier customization story so casual users never have to compile anything, while power users get the full power of Blood.

### Tier 1 — Zero-Compile Config (`~/.config/typo/config.toml`)
- Theme selection & color overrides
- Editor options (tab width, soft wrap, scrolloff, line numbers, gutter visibility)
- Keymap rebindings to any registered command name
- Language definitions & LSP server commands (similar to Helix's `languages.toml`)

### Tier 2 — Extending Typo in Blood (`typo_std`)
Users who want custom commands, major/minor modes, hooks, pickers, or editor workflows create a small Blood package depending on `typo_std` and `typo_app`:

```blood
namespace my_typo

pub fn insert_date(mut ctx: typo_std.CmdCtx) fails { typo_std.CmdError } {
    let today = ctx.clock_iso_date()
    ctx.edit_all_selections { mut cur =>
        cur.insert(today)
    }?
}

pub fn main() -> u8 {
    let app = typo_app.default_builder()
    app.register_command(typo_std.CommandSpec {
        name: "my.insert-date",
        doc: "Insert today's ISO date at every cursor",
        run: insert_date,
    })
    app.bind("C-c t", "my.insert-date")
    typo_app.run(move app)
}
```

### Why Blood Makes This Special
1. **Zero interpreter tax**: User commands, custom pickers, and syntax/LSP hooks compile to native code at the same speed as built-in commands.
2. **Compiler-checked refactors**: When `typo_std` evolves, Blood's type checker immediately catches broken extensions at compile time rather than failing mid-edit.
3. **Capability-sandboxed plugins**: Blood's `package.blood` enforces explicit `caps` and `grants`. A community plugin that only manipulates buffers needs `caps: []`—it literally cannot touch `.Fs`, `.Net`, or `.Process` unless the user explicitly grants those capabilities in their manifest.

---

## 5. Concurrency, Effects & Testing Strategy

### Scoped Concurrency (`std.tasks`)
The server runs a single authoritative event loop owning the mutable editor state, communicating with background worker tasks via `std.sync.Channel`:

- **No lock contention on the hot typing path**: Typing a character mutates the active buffer rope synchronously and emits a `ViewFrame` in microseconds.
- **Async background jobs**:
  - Directory walking (`walk`) and fuzzy indexing stream candidates into active pickers without blocking typing.
  - `tree_sitter` incremental parses and `git` status/diff computations run on snapshots/revisions and discard stale results if the buffer revision moved on.
  - LSP servers (`jsonrpc` over child process stdio) run in scoped tasks; shutting down the server or closing a workspace cancels and joins all child tasks cleanly via `scope` + `CancelToken`.

### Effects & Deterministic Testing
- `typo_core` requires **no I/O effects at all**—pure functions and mutable structs.
- `typo_server` declares explicit `needs { std.sys.Fs, std.tasks.Tasks, ... }` rather than calling global OS functions.
- Integration tests provide `std.sys.MemFs` + `std.tasks.Tasks.Deterministic` + `std.tasks.SimClock` + `tui.TestApp` to replay full keystroke sequences (`C-x p f`, fuzzy typing, `Ret`, `C-Space`, `M-s n`, typing, `C-/`, `C-x C-s`) deterministically in milliseconds.
- Hot rendering and editing paths can be guarded with Blood's `@budget(max_heap_allocs: 0)` regression tests and `verify` property tests (e.g., rope invariants, UTF-8 boundary preservation, undo/redo round-trip laws).
