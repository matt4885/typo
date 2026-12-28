# Typo — Architecture & Design Docs Index

This directory holds the living design blueprint for `typo`.

- [`VISION.md`](./VISION.md) — Core identity ("Emacs's Ergonomics, Helix's Glass"), pure Emacs prefixes, floating pickers & prefix popups, unified point+mark/multi-cursor model, and modernized Emacs-isms.
- [`ARCHITECTURE.md`](./ARCHITECTURE.md) — Server/Client split, Semantic UI protocol (in-process + authenticated loopback TCP daemon), Blood workspace layout, concurrency/effects/testing, and the two-tier extensibility model (`config.toml` + `typo.std` Blood SDK).
- [`DATA_STRUCTURES.md`](./DATA_STRUCTURES.md) — UTF-8 B-tree Rope (with UTF-16 LSP metrics), `ChangeSet`, `Selections`, arena-based persistent Zstd Undo Tree, layered Keymap Trie, Command Registry, Kill Ring, Pane Tree, and unified Picker state.
- [`ROADMAP.md`](./ROADMAP.md) — Phased delivery plan from Milestone 0 (workspace setup) and v0.1 (daily-driver TUI) through Milestone 5 (future native `pkg/ui` desktop GUI client).
- [`GUI_READINESS.md`](./GUI_READINESS.md) — Assessment of Blood's native `pkg/ui` stack (`0.0.22`), Typo's GUI-ready architecture seams, and the spike checklist for resuming Milestone 5.
- [`WORD_MOTION_AND_KILL.md`](./WORD_MOTION_AND_KILL.md) — Design notes on current Emacs-style word motion/kill (`M-Backspace`, `M-d`, `M-b`, `M-f`) vs. modernized VS Code/Helix-style alternatives under evaluation.

See the project root [`README.md`](../README.md) for quickstart, keybindings, and configuration, and [`CHANGELOG.md`](../CHANGELOG.md) for detailed release notes.
