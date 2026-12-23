# Core Data Structures

All types in `typo_core` are designed around Blood's ownership model: explicit `mut`/`move`, zero-copy `view str` / slices where possible, no hidden per-keystroke cloning, and strict UTF-8 char-boundary safety.

---

## 1. Text Buffer: UTF-8 Rope

A flat `Vec<u8>` or gap buffer struggles once you combine large files, multiple cursors editing far apart, cheap snapshots for background threads (LSP/Tree-sitter/Git diff), and undo trees. `typo_core` uses a **B-tree Rope**.

### Node Metrics
Each internal node stores aggregate summaries of its subtree:
```blood
@derive(Copy, Eq)
pub struct TextMetrics {
    bytes: u64,       // UTF-8 byte length
    chars: u64,       // Unicode scalar values
    lines: u64,       // Count of '\n' bytes
    utf16_units: u64, // Needed for zero-scan LSP position conversion!
}
```
> Tracking `utf16_units` right in the rope node makes LSP `line:character` (UTF-16) ↔ byte-offset translation `O(log N)` with zero linear line scans.

### Leaf Representation
- Leaves store UTF-8 chunks bounded to `[MIN_LEAF, MAX_LEAF]` (e.g. 512 B – 1024 B), always split on valid UTF-8 character boundaries (and preferring line boundaries when convenient).
- All public edit APIs accept/return byte offsets validated with `is_char_boundary`, rejecting invalid offsets with typed failures rather than corrupting UTF-8.

### Why a Rope Fits `typo`
- `O(log N)` insert, delete, byte-to-line, line-to-byte, and UTF-16 conversion.
- Fast iteration over visible viewport lines (`lines_in(start_line..end_line)`) returning borrowed slices without allocating whole-line copies unless a line spans a leaf boundary.
- Structural sharing (optional persistent/CoW nodes later, or compact edit deltas in the undo tree) makes snapshots for background `tree_sitter` / async save cheap.

### Transaction Model (`ChangeSet`)
Every edit operation—whether single-cursor typing or 200-cursor regex replacement—compiles into a sorted, non-overlapping **`ChangeSet`**:
```blood
pub struct Edit {
    start: u64,      // byte offset in pre-edit document
    end: u64,        // byte offset in pre-edit document
    inserted: str,   // replacement text
}
```
Applying a `ChangeSet`:
1. Validates sorted, non-overlapping char boundaries.
2. Captures the exact **inverse `ChangeSet`** (deleted slices + new ranges) for the undo tree.
3. Advances `buffer.rev: u64` monotonically.
4. Maps all marks, selections, diagnostics, and Tree-sitter `InputEdit` records forward through the same `ChangeSet` in one pass.

---

## 2. Unified Multi-Selection (`Selections`)

Emacs's `point` + `mark` and Helix's multi-cursor are unified into one type:

```blood
@derive(Copy, Eq)
pub struct Selection {
    anchor: u64,       // Emacs "mark" (byte offset)
    head: u64,         // Emacs "point" / active caret (byte offset)
    active: bool,      // true when region is highlighted (after C-Space or match-select)
    sticky_col: u32,   // preferred display column for C-n / C-p vertical motion
}

pub struct Selections {
    items: Vec<Selection>, // invariant: non-empty, sorted by range start, non-overlapping
    primary: u64,          // index into `items` (drives viewport scroll & statusline)
}
```

### Invariants
1. `items.len() >= 1` always.
2. `items` are sorted ascending by `min(anchor, head)`.
3. Overlapping selections automatically merge after motions or edits, preserving the `primary` selection's identity.
4. `active == false` implies `anchor == head` (classic unhighlighted Emacs cursor).
5. `C-g` collapses `items` to `[items[primary]]` with `active = false`, `anchor = head`.

---

## 3. Undo Tree

Rather than a linear undo stack (which silently discards redo history after any new edit) or Emacs's confusing undo-as-an-edit ring, `typo` uses a **Tree of `UndoNode`s** indexed in a flat arena `Vec<UndoNode>` (friendly to Blood ownership—no cyclic pointers or RC leaks!):

```blood
pub struct UndoNode {
    parent: Option<u64>,
    children: Vec<u64>,
    last_child: Option<u64>, // remembers active branch for C-M-/ redo
    forward: ChangeSet,      // parent -> this
    inverse: ChangeSet,      // this -> parent
    before_sels: Selections,
    after_sels: Selections,
    timestamp_ms: u64,
    group_kind: EditGroup,   // Typing, Delete, Command (for smart coalescing)
}

pub struct UndoTree {
    nodes: Vec<UndoNode>,    // node 0 is the root (initial loaded state)
    current: u64,
    saved_node: u64,         // buffer.is_dirty() == (current != saved_node)
}
```

### Coalescing Rules
- Consecutive single-character typing within a short pause (e.g. 400ms, same cursor count, no whitespace/newline boundary break) coalesces into a single undo step so `C-/` undoes natural typing bursts rather than 1 letter at a time.
- Explicit commands (`C-k`, `C-w`, `C-y`, format, multi-cursor transform) always start a fresh undo node.
- `buffer.is_dirty()` is exact: undoing back to `saved_node` automatically clears the modified indicator!

---

## 4. Keymap Trie (Single Source of Truth)

The Keymap Trie drives **input dispatch**, **Helix-style prefix hint popups**, and **`M-x` keybinding annotations** from one data structure.

```blood
@derive(Copy, Eq, Hash)
pub struct KeyChord {
    code: KeyCode,
    mods: KeyMods, // Ctrl, Meta, Shift, Super
}

pub enum KeyBinding {
    Command { id: CommandId, label_override: Option<str> },
    Prefix { title: str, children: std.OrderedMap<KeyChord, KeyBinding> },
    Unbound,
}
```

Using `std.OrderedMap` preserves deterministic display order inside prefix popups!

### Layered Resolution
When a key arrives, the server resolves it through an ordered stack of keymaps (highest priority first):
1. **Active Overlay / Modal map** (picker navigation, incremental search, prompt)
2. **Active Minor Modes** (e.g. multi-cursor helpers, diff mode, read-only mode)
3. **Active Major Mode** (e.g. `blood-mode`, `markdown-mode`, `grep-results-mode`)
4. **User Overrides** (from `config.toml` or Blood SDK `app.bind(...)`)
5. **Global Base Keymap** (default Emacs bindings)

### Prefix State Machine
- **Idle**: receive `C-x` → resolves to `KeyBinding.Prefix` → transition to `PendingPrefix { trail: [C-x], node }`, immediately emitting `OverlayModel.PrefixHint` in the next `ViewFrame`.
- **PendingPrefix**:
  - Receive `C-g` → cancel back to `Idle`.
  - Receive valid child `Prefix` (e.g. `p` for `C-x p`) → push onto `trail`, update popup to show Project subcommands.
  - Receive valid child `Command` (e.g. `C-f`) → reset to `Idle`, execute command.
  - Receive unbound key → reset to `Idle`, show clean statusline message (`C-x C-z is undefined`).

---

## 5. Command Registry

Every user-facing action in `typo` is registered as a named command:

```blood
pub struct CommandSpec {
    name: str,             // e.g. "file.find", "buffer.switch", "cursor.add-next-match"
    title: str,            // human label for M-x and prefix popups, e.g. "Find file"
    doc: str,              // short help text shown in M-x preview/description
    category: str,         // e.g. "File", "Buffer", "Search", "LSP", "Cursor"
    interactive: bool,     // whether shown in M-x by default
    run: CommandFn,
}
```

- Keymaps reference commands by `CommandId` (or name resolved at startup).
- `M-x` queries the Command Registry, scores matches with Blood's `fuzzy` package, and reverse-indexes active keymaps so every row in `M-x` displays its live keybinding (e.g. `Find project file    C-x p f`).

---

## 6. Kill Ring

```blood
pub struct KillEntry {
    // 1 slot for single-cursor kill; N slots for N-cursor kill
    slots: Vec<str>,
}

pub struct KillRing {
    entries: Vec<KillEntry>, // bounded ring (e.g. 64 entries)
    max_entries: u64,
    last_was_kill: bool,     // enables consecutive C-k accumulation
}
```
- Consecutive kill commands (`C-k`, `C-k`) append into `entries[last]` instead of polluting the ring.
- `C-y` pastes `entries[last]` (1-to-1 if `slots.len() == selections.len()`, otherwise joined with `\n` at each cursor).
- `M-y` opens a Helix-style floating picker over `entries` with full multi-line preview.

---

## 7. Pane Split Tree & Picker State

### Window / Pane Layout
Windows are a clean binary tree—no hidden heuristic split rules:
```blood
pub enum SplitAxis { Horizontal, Vertical }

pub enum PaneNode {
    Leaf(PaneId),
    Split {
        axis: SplitAxis,
        ratio: f32, // 0.1 .. 0.9
        first: Box<PaneNode>,
        second: Box<PaneNode>,
    },
}
```
Each `Pane` holds:
- `buffer_id: BufferId` (multiple panes can view the same buffer!)
- `selections: Selections` (independent per pane)
- `scroll_line: u64`, `scroll_col: u64`

### Unified Floating Picker Engine
Every Helix-style picker (`C-x p f`, `C-x b`, `M-x`, `M-s g`, `M-g s`, `M-y`, `C-c d`) is an instance of **one** reusable `PickerState`:
- `query: str` + cursor offset
- `source: PickerSource` (in-memory list or streaming async `Channel` from `walk`/grep/LSP)
- `matches: Vec<ScoredItem>` (ranked via Blood's `fuzzy` package)
- `selected: u64` + scroll offset
- `preview: PreviewMode` (file + target line/span, buffer slice, diff hunk, or command/kill-ring text)
- `on_confirm` / `on_cancel` callbacks

Because all pickers share one engine, improvements to fuzzy scoring, async streaming, or preview rendering automatically upgrade *every* picker in the editor.
