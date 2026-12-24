# Changelog

All notable changes to Typo are documented in this file.

## [Unreleased]

### Added
- Persistent Zstandard-compressed undo trees (`std.compress.zstd` + `bind.Pack`) and atomic crash-recovery snapshots under `$XDG_STATE_HOME/typo/` (`~/.local/state/typo/`): saves content-hash-verified undo history on every file save so `C-/` works seamlessly across restarts (safely ignoring stale history if modified externally), automatically writes compressed crash-recovery snapshots for dirty buffers on idle debounce flush and clears them on save/revert, and adds `M-x Recover buffer snapshot` (`buffer.recover`), `M-x Discard recovery snapshot` (`buffer.discard-recovery`), and `[editor]` `persistent_undo` / `crash_recovery` config toggles.
- Built-in YAML (`.yml` / `.yaml`) syntax highlighting (comments, document markers `---`/`...`, list dashes, quoted and unquoted mapping keys, strings with escapes, booleans/null, numbers, anchors/aliases, tags, and flow collections) plus YAML/TOML support inside Markdown fenced code blocks.
- `M-x Set language` (`buffer.set-language`) floating picker with curated language catalog, `"Auto-detect"` reset option, live syntax-highlighting preview (both in-pane and in the picker preview), `C-g`/`Esc` rollback to the exact prior override, and per-buffer `Buffer.language_override` shared across attached daemon clients, statusline mode display, picker previews, and LSP sync.
- Full Emacs single-line editing & movement hotkeys inside floating pickers (`C-x p f`, `C-x C-f`, `M-x`, `C-x b`, `M-s g`, etc.) and minibuffer prompts (`M-g g`, `M-s m`, `SaveAs`, `RenameSymbol`, `WorkspaceSymbol`): `C-a`/`Home`, `C-e`/`End`, `C-b`/`Left`, `C-f`/`Right`, `M-b`/`M-f`/`C-Left`/`C-Right`/`M-Left`/`M-Right`, `C-d`/`Delete`, `C-k`, `C-u`, `C-w`/`M-Backspace`, `M-d`, `C-y` yank, cursor-aware paste, live block cursor rendering, plus `M-<`/`M->` (`C-Home`/`C-End`) first/last candidate jumps in pickers.
- Imported all official Helix editor themes (including `default`, `base16-default`, and all `runtime/themes/*.toml` palettes with inheritance, transparent, and ANSI color support), normalized to `kebab-case` (223 unique built-in themes) in the shared `typo.core` theme catalog and available via `config.toml` and the live Theme Picker (`C-x t`).
- Support for hybrid relative line numbers via `line_numbers = "relative"` in `[editor]` config (shows distance from the cursor line on surrounding lines and the highlighted 1-based absolute line number on the active cursor line).
- Typo-tolerant *"Did you mean?"* config validation warnings for invalid `line_numbers` values.

### Changed
- Optimized large-file and ultra-long single-line (e.g., 100 MB pretty/minified JSON) performance across `typo.core` and `typo.server`:
  - Upgraded `Rope.replace_range` to an O(log N + |text|) B-tree `split`/`concat` with larger leaves (2 KB target / 4 KB max, 16-way branching), eliminating full-tree rebuild spikes and reducing memory overhead.
  - Added O(log N) pure-ASCII fast paths (via `TextMetrics.special_display_bytes`) and bounded chunked fallbacks for `byte_to_display_col`, `display_col_to_byte`, `next_grapheme_boundary`, and `prev_grapheme_boundary`.
  - Switched viewport rendering on ultra-long lines (> 16 KB) to slice only the visible horizontal window with an isolated local-window syntax-highlighting pass (~2 KB resynced context), upgraded `tone_at_byte` to binary search and monotonic O(1) cursor lookup (`tone_at_byte_cursor`), and eliminated redundant full-line slicing.
  - Replaced full-buffer `rope.to_str()` allocations in `Buffer.find_next`, `Buffer.find_prev`, and `Buffer.add_cursor_next_match` with 64 KB streaming chunked search (including true reverse chunk scanning for `C-r`).
  - Bounded open-buffer picker previews (`C-x b`), `M-s o` Occur line ingestion, and synchronous Git gutter diffing (> 4 MB guard) so multi-megabyte buffers stay responsive.
- Changed `[editor].line_numbers` from a boolean to a string mode (`"absolute"` | `"relative"` | `"none"`, default `"absolute"`), backed by `typo.proto.LineNumbers` in `EditorConfig` and `ViewFrame`.
- Upgraded Blood toolchain and locked dependencies (`package.lock`) from `v0.0.21` to `v0.0.22`.
