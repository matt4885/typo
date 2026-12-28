# `custom_typo` — Capability-Sandboxed Extension Example

This example shows how to extend **typo** with your own compiled Blood commands, keybindings, floating popups, custom fuzzy pickers, toggleable minor modes, and lifecycle hooks using **`typo.std`**.

## Architecture: Compile-Time Sandboxing (`caps: []`)

This example is intentionally split into two packages:

1. **`custom_typo.plugins`** (`examples/custom_typo/plugins/package.blood`)
   - Depends **only** on `typo.core` and `typo.std`.
   - Requests **zero capabilities** (`caps: []`, no `allow_ffi`).
   - The Blood compiler guarantees at compile time that no plugin function can read/write arbitrary files, spawn processes, access environment variables, or open sockets — it can only interact with the editor through `typo.std.CmdCtx`.

2. **`custom_typo`** (`examples/custom_typo/package.blood`)
   - Composes `typo.cli.default_extensions()` with `custom_typo.plugins.register_all(mut reg)` and calls `typo.cli.run_cli_with_extensions(std.os.args(), move reg)`.
   - Grants host capabilities exclusively to the core `typo` editor runtime inside `main()`.

## What's Included

| Command / Mode | Default Key | What It Does |
| --- | --- | --- |
| `M-x hello-world` | `C-c H` | Floating "Hello, World!" Helix-glass popup showing active buffer metadata |
| `M-x my.word-count` | `C-c w` | Floating popup showing line, word, and byte counts |
| `M-x my.snippets` | `C-c s` | Custom floating two-pane fuzzy picker with live Blood snippet previews |
| `M-x mode.auto-trim` | *(M-x)* | Toggleable minor mode (`[trim]` statusline badge) with an `OnBeforeSave` hook that strips trailing whitespace |

## Building & Testing

From the workspace root:

```bash
# Typecheck and run all unit tests (including custom_typo.plugins)
blood check
blood test examples/custom_typo/plugins

# Build your custom typo binary
blood build custom_typo.main --release -o ./custom-typo

# Launch your customized editor (standalone or daemon mode)
./custom-typo README.md
./custom-typo --daemon --session dev
```
