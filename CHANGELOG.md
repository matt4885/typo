# Changelog

All notable changes to Typo are documented in this file.

## [Unreleased]

### Added
- Full Emacs single-line editing & movement hotkeys inside floating pickers (`C-x p f`, `C-x C-f`, `M-x`, `C-x b`, `M-s g`, etc.) and minibuffer prompts (`M-g g`, `M-s m`, `SaveAs`, `RenameSymbol`, `WorkspaceSymbol`): `C-a`/`Home`, `C-e`/`End`, `C-b`/`Left`, `C-f`/`Right`, `M-b`/`M-f`/`C-Left`/`C-Right`/`M-Left`/`M-Right`, `C-d`/`Delete`, `C-k`, `C-u`, `C-w`/`M-Backspace`, `M-d`, `C-y` yank, cursor-aware paste, live block cursor rendering, plus `M-<`/`M->` (`C-Home`/`C-End`) first/last candidate jumps in pickers.
- Imported all official Helix editor themes (including `default`, `base16-default`, and all `runtime/themes/*.toml` palettes with inheritance, transparent, and ANSI color support), normalized to `kebab-case` (223 unique built-in themes) in the shared `typo.core` theme catalog and available via `config.toml` and the live Theme Picker (`C-x t`).
- Support for hybrid relative line numbers via `line_numbers = "relative"` in `[editor]` config (shows distance from the cursor line on surrounding lines and the highlighted 1-based absolute line number on the active cursor line).
- Typo-tolerant *"Did you mean?"* config validation warnings for invalid `line_numbers` values.

### Changed
- Changed `[editor].line_numbers` from a boolean to a string mode (`"absolute"` | `"relative"` | `"none"`, default `"absolute"`), backed by `typo.proto.LineNumbers` in `EditorConfig` and `ViewFrame`.
- Upgraded Blood toolchain and locked dependencies (`package.lock`) from `v0.0.21` to `v0.0.22`.
