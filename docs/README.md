# Typo — Architecture & Design Docs Index

This directory holds the living design blueprint for `typo`.

- [`VISION.md`](./VISION.md) — Core identity ("Emacs's Ergonomics, Helix's Glass"), pure Emacs prefixes, floating pickers & prefix popups, unified point+mark/multi-cursor model, and modernized Emacs-isms.
- [`ARCHITECTURE.md`](./ARCHITECTURE.md) — Server/Client split, Semantic UI protocol (in-process + Unix socket daemon), Blood workspace layout, concurrency/effects/testing, and the two-tier extensibility model (`config.toml` + `typo_std` Blood SDK).
- [`DATA_STRUCTURES.md`](./DATA_STRUCTURES.md) — UTF-8 Rope (with UTF-16 LSP metrics), `ChangeSet`, `Selections`, arena-based Undo Tree, layered Keymap Trie, Command Registry, Kill Ring, Pane Tree, and unified Picker state.
- [`ROADMAP.md`](./ROADMAP.md) — Phased delivery plan from Milestone 0 (workspace setup) and v0.1 (daily-driver TUI) through v0.5 (native `pkg/ui` desktop GUI client).
