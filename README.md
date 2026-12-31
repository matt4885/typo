# Typo

> **Emacs's Ergonomics, Helix's Glass — built from scratch in [Blood](https://github.com/anomalyco/blood).**

`typo` is a fast, native, client/server terminal text editor that pairs pure Emacs keybindings and workflows with Helix-style discoverable floating UI: live-preview fuzzy pickers, auto-flowing 2-column prefix-hint cards, multi-cursor editing, multi-language LSP, native Git integration, an integrated PTY terminal, and a multi-client daemon.

<p align="center">
  <img src="docs/assets/typo-demo.gif" alt="Typo demo: opening files, prefix-hint menus, fuzzy file finder, split panes and buffers, live toggles, command palette, live themes, and config.toml" width="100%" />
</p>

---

## Highlights

- **Pure Emacs Ergonomics + First-Class Multi-Cursor**: Full Emacs motions (`C-f/b/n/p`, `M-f/b/a/e`, `M-{/}`, `M-m`, `M-r`, `M-]`), universal & numeric prefix arguments (`C-u`, `M-0..9`, `M--`), unified point+mark & multi-cursor editing (`M-s n/m/l`), kill ring with live preview (`M-y`), interactive literal/regex query-replace (`M-%` / `C-M-%`), `M-z` zap-to-char, `M-t` transpose-words, `C-c C` case cycling, `C-c +/-` number increment/decrement, language-aware `M-;` comment DWIM, `M-q` paragraph/comment reflow, keyboard macros (`C-x (` / `)` / `e`), smart auto-indent, and region indentation (`Tab`, `C-c >/<`).
- **Helix Glass TUI & Directory / Docs Workflows**: Floating two-pane fuzzy pickers with live syntax-highlighted previews (`M-x`, `C-x p f`, `C-x p o` recent files, `C-x '` repeat last picker, ido-style directory-stepping `C-x C-f`, `C-x b`, `M-s g`, `M-s o`, `C-x t`), full interactive **Dired & Writable Dired (`wdired`)** (`C-x d` / `C-x C-j` / `C-x C-q`), go-to-path-at-point (`M-g F`), native `M-x manual` (`C-h m`) man-page viewer with xref following, clickable 2-column prefix-hint popups (`C-x`, `C-x p`, `C-x v`, `C-c`, `M-s`, `M-g`), binary split panes (`C-x 2/3/0/1/o`), soft wrap (`C-x w`) with optional visual-row navigation (`soft_wrap_visual_lines`), sub-row scrolling & hard-wrap affinity, relative line numbers, and **223 built-in themes** with automatic OS dark/light appearance tracking (`theme_mode = "auto"`, `C-c t T`), Oklab surface tinting, and WCAG 2.1 AA contrast derivation.
- **IDE Intelligence (LSP & AST)**: Lazy, multi-language async LSP supervisor (`blood lsp`, `tsc`, `rust-analyzer`, `pyright-langserver`, `clangd`, or custom `[lsp.<lang>]`) with wavy diagnostic undercurls, floating completion popup (`C-c c` / `M-/`), hover docs (`C-c h`), goto-definition & jump-back (`M-.` / `M-,`), symbols, references, code actions (`C-c a`), workspace rename (`C-c r`), formatting (`C-c f`), and `tree_sitter` AST structural motions (`C-c e/E`, `C-M-h/a/e/n/p`).
- **Native Git, Live Watcher, Compile & Integrated Terminal**: Pure-Blood zero-shell-out Git suite — staged/unstaged/conflict-aware status (`C-x v s`), working-tree & staged diffs (`C-x v d` / `D`), file & branch-vs-ref comparisons (`C-x v B` / `c`), open file at branch/ref (`C-x v o`), commit & per-file history (`C-x v l` / `h`), blame (`C-x v b`), hunk preview/revert (`C-x v p` / `u`), 3-way merge (`C-x v m`), gutter signs, and statusline ahead/behind counters (`↑N ↓M`) — plus live filesystem auto-reload watcher (`watch`), async `M-x compile` (`C-x p c/d/r`, `C-x \``), and full interactive PTY + VT terminal panes (`M-x term` / `C-x p t`) with Emacs copy/line mode (`C-x p m`).
- **Daemon/Client & Data Safety**: Multi-client authenticated loopback TCP daemon (`typo --daemon` / `typo attach`) with full parity (shared buffers, live LSP, watcher, compile, PTY term, `kv` frecency/cursor memory), atomic saves, Zstd-compressed persistent undo trees, and crash-recovery snapshots (`M-x buffer.recover`).
- **Large-File & Keystroke Performance**: O(log N) UTF-8 B-tree Rope with zero-copy single-leaf views, dirty-line viewport rendering cache (~11–14 µs/keystroke), 64 KB streaming search, non-blocking background workspace search/replace, and local-window highlighting keep both everyday editing and 100 MB files responsive at sub-millisecond latency.

---

## Screenshots

| Project File Finder (`C-x p f`) | Split Panes & Live Toggles (`C-x 3` · `C-c t`) |
| :---: | :---: |
| ![Project File Finder with live syntax-highlighted preview](docs/assets/file-picker.png) | ![Vertical split panes with multiple buffers, Git gutter, and C-c t toggles menu](docs/assets/split-panes-menus.png) |
| **Command Palette (`M-x`)** | **Live Theme Picker (`C-x t` · 223 themes)** |
| ![Floating M-x fuzzy command palette with keybinding badges and docs](docs/assets/command-palette.png) | ![Live Theme Picker previewing Catppuccin Mocha across 223 built-in themes](docs/assets/theme-picker.png) |

---

## Installation

### Prebuilt Binaries (Linux & macOS)

Download the archive for your platform from [GitHub Releases](https://github.com/matt4885/typo/releases) (`linux-x86_64`, `linux-arm64`, or `macos-arm64` for macOS 15+ Apple Silicon) — no Blood toolchain required:

```sh
tar -xzf typo-<version>-<platform>.tar.gz
cd typo-<version>-<platform>
./typo --health

# Optional: install onto your PATH
install -m 755 ./typo ~/.local/bin/typo
```

> **macOS note:** Because release binaries are unsigned, if macOS blocks the first launch run `xattr -d com.apple.quarantine ./typo`.

### Windows (via WSL2)

`typo` relies on POSIX PTYs and `/bin/sh`, so native Windows is not supported yet. On Windows 10/11, install **WSL2** (e.g. Ubuntu 24.04) with [Windows Terminal](https://aka.ms/terminal), then use either the `linux-x86_64` / `linux-arm64` prebuilt binary or build from source inside WSL2.

### Build from Source

Requires the [Blood](https://github.com/anomalyco/blood) toolchain (`v0.0.28+`) and Clang 16+ (Linux x86_64/ARM64 or macOS 15+ Apple Silicon):

```sh
# Install Blood (if not already installed)
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh && sh install.sh
export PATH="$HOME/.blood/bin:$PATH"

# Fetch locked dependencies, type-check & run the full test suite
blood pkg fetch
blood check && blood test

# Build an optimized native release binary
blood build typo.main --release -o ./typo
```

---

## Quick Start

```sh
# Run standalone (with optional flags: -c/--config, -Q/--no-config, -R/--read-only, -w/--working-dir)
./typo [OPTIONS] [FILES...]

# Print version (-v, -V, or --version) or full CLI help (-h / --help)
./typo -v

# Check config, terminal capabilities, and LSP servers on PATH
./typo --health

# Start a multi-client background daemon & attach from another terminal
./typo --daemon --session work
./typo attach --session work [FILES...]
./typo --stop --session work
```

---

## Keybinding Cheat Sheet

| Chord | Action |
|---|---|
| `M-x` | Floating fuzzy command palette (with live keybinding badges & docs) |
| `C-x` | Global prefix (2-column discoverable popup) |
| `C-x C-f` / `C-x p f` / `C-x p o` / `C-x b` | Ido-style file finder / `.gitignore`-aware project files / recent files / buffer switcher |
| `C-x d` / `C-x C-j` / `C-x C-q` | Dired directory editor / jump to current dir / toggle read-only or writable `wdired` |
| `C-x '` / `C-x =` / `C-h m` / `M-g F` | Repeat last picker / inspect char at point / `M-x manual` viewer / open path at point (`ffap`) |
| `C-u` / `M-0..9` / `M--` | Universal & numeric prefix arguments (repeat motions, edits, macros, `M-z`, `C-c +/-`) |
| `C-x C-s` / `C-x C-w` / `C-x s` | Save buffer / Save buffer as... / Save all buffers |
| `M-s g` / `M-s o` | Async parallel project grep / buffer Occur line filter |
| `C-s` / `C-r` / `M-%` (`M-s r`) / `C-M-%` (`M-s R`) | Smart-case I-search & interactive literal/regex query-replace |
| `M-s n` / `M-s m` / `M-s l` / `M-s j` | Add cursor at next match / select regex matches / cursors per line / jump add cursor |
| `C-/` / `M-_` (`C-M-/`) | Persistent Zstd undo / redo |
| `M-;` / `M-q` / `M-^` / `M-]` | Comment DWIM / fill paragraph / join line / jump matching bracket |
| `M-l` / `M-u` / `M-c` / `M-z` / `C-t` / `M-t` / `C-c C` | Downcase / upcase / capitalize / zap-to-char / transpose char & word / cycle case (`C-c +/-` numbers) |
| `C-x (` / `C-x )` / `C-x e` | Record / stop / replay keyboard macro (press `e` to repeat) |
| `C-x 2` / `3` / `0` / `1` / `o` | Horizontal split / vertical split / close / only / other pane |
| `C-x p c` / `d` / `r` / `k` / `e` / `s` | Compile / compile in dir / recompile / kill / errors picker / show `*compilation*` |
| `C-x p t` / `T` / `m` / `K` | Open terminal / new terminal / toggle char & copy mode / kill terminal |
| `C-x v s` / `d` / `D` / `B` / `c` / `o` / `l` / `h` / `b` / `m` | Git status / diff / staged diff / diff vs ref / compare branch / open at ref / log / file history / blame / 3-way merge |
| `C-c c` / `h` / `d` / `a` / `f` / `r` / `l` | LSP complete / hover / diagnostics / code actions / format / rename / restart |
| `C-c t` (`w` `l` `c` `i` `r` `d` `p` `g` `a` `Tab` `t` `T` `,` `R`) | Live Toggles & Settings submenu (wrap, line numbers, cursorline, guides, ruler, inline diags, auto-pairs, git gutter, auto-complete, tabs/spaces, theme, theme mode, settings picker, reload) |
| `M-.` / `M-,` / `M-g s` / `M-g w` / `M-g r` / `M-g e` / `E` | Goto definition / jump back / doc symbols / workspace symbols / references / next & prev compile error |
| `C-c e` / `C-c E` / `C-M-h` / `C-M-a/e/n/p` | AST expand/shrink selection, select function, definition/sibling jumps |
| `C-x t` / `C-x .` / `C-x ,` | Live Theme Picker (223 themes) / Live Settings Picker / open `config.toml` |
| `C-g` | Cancel popup, prompt, or macro / collapse multi-cursors |

---

## Configuration (`config.toml`)

Press `C-x ,` inside `typo` to open `~/.config/typo/config.toml` (auto-created with a starter template), or add a workspace-local `.typo.toml` to override settings per project. Saving automatically reloads live.

```toml
[editor]
theme = "tokyo-night"      # 223 built-in themes (C-x t to preview)
# theme_mode = "auto"      # "manual" | "auto" | "dark" | "light" (tracks OS appearance live)
# theme_dark = "tokyo-night"
# theme_light = "one-light"
tab_width = 4
use_tabs = false
line_numbers = "absolute"  # "absolute" | "relative" | "none"
soft_wrap = false
soft_wrap_visual_lines = false
fill_column = 80
git_gutter = true
auto_complete = true
persistent_undo = true
crash_recovery = true
# compile_command = "blood check"
# shell = "/bin/bash"

[keys]
# "C-c s" = "file.save"

# [lsp.rust]
# command = ["rust-analyzer"]
```

![Split pane showing config.toml opened live alongside code with C-x ,](docs/assets/config-split.png)

---

## Workspace Layout

```text
pkg/typo/core    Pure data structures (Rope, ChangeSet, UndoTree, Selections, KeymapTrie, 223 themes; caps: [])
pkg/typo/proto   Versioned @derive(bind.Pack) ClientEvent / ServerMsg / ViewFrame wire protocol (caps: [])
pkg/typo/std     Capability-sandboxed Blood extension SDK (Milestone 4.4; caps: [])
pkg/typo/server  Authoritative Session, DaemonHub, lazy LSP supervisor, Git, watcher, compile, PTY/VT term, kv memory
pkg/typo/tui     Full-screen terminal client on Blood's tui + terminal + color packages
pkg/typo/cli     Reusable CLI & TUI/daemon runtime library shared by `typo` and `custom_typo`
app/typo         Native binary entrypoint (`typo.main`: standalone, --daemon, attach, --stop, --health)
```

---

## Documentation

- [Design Docs Index](docs/README.md) — [Vision](docs/VISION.md), [Architecture](docs/ARCHITECTURE.md), [Data Structures](docs/DATA_STRUCTURES.md), and [Roadmap](docs/ROADMAP.md)
- [Changelog](CHANGELOG.md) — Full release history and detailed changes
