# Word Motion & Kill (`M-Backspace`, `M-d`, `M-b`, `M-f`) — Design Notes

**Status:** Under evaluation (currently pure Emacs behavior; documenting modernization options before deciding).

---

## 1. Current Behavior

`typo` currently implements classic GNU Emacs word-motion and word-kill semantics:

- **Word boundary helpers:** `word_forward_from` and `word_backward_from` in `pkg/typo/core/selections.blood`
  - **2-class tokenization:** every byte is either a word byte (`is_word_byte`: ASCII `[0-9A-Za-z_]` or non-ASCII UTF-8, defined in `pkg/typo/core/text_util.blood`) or a non-word byte (spaces, tabs, newlines, and all punctuation).
  - **Backward scan (`word_backward_from`):**
    1. Skip all non-word characters backward (including spaces, tabs, `\n`, and punctuation like `;`, `)`, `"`, `!`).
    2. Skip all word characters backward.
  - **Forward scan (`word_forward_from`):** symmetric (skip all non-word chars forward, then all word chars forward).
- **Word kill commands:** `Buffer.kill_word_backward` (`M-Backspace`) and `Buffer.kill_word_forward` (`M-d`) in `pkg/typo/core/buffer.blood`
  - Kill between `sel.head` and `word_backward_from(b.rope, sel.head)` (or `word_forward_from`), pushing onto the kill ring (`Prepend` for backward, `Append` for forward so repeated presses coalesce into a single kill-ring slot).
  - **Active selections:** `kill_word_backward` and `kill_word_forward` ignore `sel.active` and always kill from `sel.head`, then collapse to a caret. (By contrast, plain `Backspace` / `Buffer.delete_backward` and `C-d` / `Buffer.delete_forward` delete the active selection when `sel.active && sel.start() < sel.end()`.)

### Concrete Example (Why This Came Up)

Given:

```c
int main()
{
    printf("hello world!");
    |
}
```

Pressing `M-Backspace` at `|` (line 6, col 4) results in:

```c
int main()
{
    printf("hello |
}
```

Why:
1. `word_backward_from` skips backward across the 4 spaces on line 6, `\n`, and `!");` (all non-word), then skips backward across `world` (word), stopping right after `hello `.
2. `kill_word_backward` deletes `world!");\n    `.

This matches vanilla GNU Emacs's `backward-kill-word` in C mode, where `(backward-word 1)` crosses indentation, newlines, and punctuation before killing `world`.

**Active-selection subtlety:** If the 4 spaces on line 6 are selected backwards (`anchor = col 4`, `head = col 0`, `active = true`), `M-Backspace` still kills backward from `sel.head` (col 0) — deleting `world!");\n` while collapsing the selection and leaving the 4 spaces behind as trailing whitespace after `hello `.

---

## 2. Blast Radius (What Calls These Helpers)

### Connected buffer commands (6 total)
All six buffer commands route through `word_backward_from` / `word_forward_from`:
- `edit.kill-word-backward` (`M-Backspace`)
- `edit.kill-word-forward` (`M-d`)
- `cursor.word-backward` (`M-b`, `C-Left`, `M-Left`)
- `cursor.word-forward` (`M-f`, `C-Right`, `M-Right`)
- `selection.extend-word-backward` (`C-S-Left`)
- `selection.extend-word-forward` (`C-S-Right`)

All six support prefix-argument repetition (`C-u N ...`) via `is_repeatable_command` in `pkg/typo/server/session/commands.blood` and multi-cursor execution.

### Unaffected commands
- Line / region / structural kills & motions: `C-k` (`kill-line`), `C-w` (`kill-region`), `M-m` (`back-to-indentation`), `M-^` (`join-line`), `M-{`/`M-}` (paragraph), `M-a`/`M-e` (sentence), AST selection (`ast.expand-selection`).
- Word transforms in `pkg/typo/server/emacs_cmds.blood`: `edit.transpose-words` (`M-t`), `edit.downcase-word` (`M-l`), `edit.upcase-word` (`M-u`), `edit.capitalize-word` (`M-c`).
- Single-line pickers and minibuffers: use their own `line_word_forward` / `line_word_backward` helpers in `pkg/typo/server/session/input_modes.blood` (no newlines; currently 2-class).

---

## 3. Modernization Options (VS Code / Helix Style)

Modernizing word kill/motion breaks down into **three independent behavioral changes** plus **one scope decision**:

### Change A — Line-boundary & indentation stops
- **Backward (`M-Backspace` / `M-b`):**
  - On leading whitespace (`printf("hello world!");\n    |`): stops at col 0 (`printf("hello world!");\n|`), deleting/crossing only the current line's indentation.
  - At col 0 (`printf("hello world!");\n|`): deletes/crosses only the `\n` (`printf("hello world!");|`), without eating into the previous line's code in the same press.
- **Forward (`M-d` / `M-f`):**
  - Mirror behavior at EOL: crosses/kills `\n` (and optionally the next line's leading indentation) without jumping straight through the next line's first word.
- **Tradeoff:** Prevents accidental cross-line deletion of code; costs an extra keypress when intentionally crossing a line break. Repeated `M-Backspace` still prepends into one kill-ring entry, so `C-y` yanks the combined text back cleanly.

### Change B — 3-class tokenization (word / punctuation / whitespace)
Split "non-word" into **horizontal whitespace** (`' '`, `'\t'`) vs. **punctuation** (everything else on the line):
- `printf("hello world!");|`
  - Current (2-class): 1st `M-Backspace` → `printf("hello |` (eats `world!");` together).
  - 3-class: 1st `M-Backspace` → `printf("hello world|` (eats `!");`), 2nd → `printf("hello |` (eats `world`).
- `foo.bar(baz)|`
  - Current (2-class): deletes `baz)`, then `bar(`, then `foo.`.
  - 3-class: stops at `)`, then `baz`, then `(`, then `bar`, then `.`, then `foo`.
- **Tradeoff:** Much safer in code (harder to accidentally delete closing delimiters like `));` or `", ` while editing an identifier), at the cost of extra stops when traversing punctuation. Same-line spaces adjacent to a token are still skipped/eaten cleanly (e.g., `hello world|` → `hello |`).
- **Picker/minibuffer note:** If also applied to `line_word_backward` in `input_modes.blood`, path editing like `pkg/typo/buffer.blood` would stop on `.` and `/` separately (`blood` → `.` → `buffer` → `/`) rather than eating `.buffer` together.

### Change C — Respect active selection on `M-Backspace` / `M-d`
- When `sel.active && sel.start() < sel.end()`, `kill_word_backward` and `kill_word_forward` kill the active selection (pushing it to the kill ring) instead of ignoring the selection and killing from `sel.head`.
- Matches `Backspace` / `C-d` in `typo` and Emacs's `delete-selection-mode`.

### Scope Decision
1. **Shared (kills + motions):** Apply changes to `word_backward_from` / `word_forward_from` so `M-b`/`M-f`, `C-Left`/`C-Right`, `C-S-Left`/`C-S-Right`, `M-d`, and `M-Backspace` all agree on the exact same stops.
2. **Kills only:** Apply line-boundary/punctuation rules only to `M-Backspace` and `M-d`, keeping `M-b`/`M-f` pure Emacs. (Safer deletion, though motion and kill stops will diverge.)
3. **Configurable:** Optionally gate behind a `[editor]` setting in `config.toml` (e.g., `word_motion_style = "modern" | "emacs"`) if both workflows are worth supporting.

---

## 4. Things to Test While Playing Around

Before deciding, pay attention to how the current behavior feels in these everyday situations:
- Deleting auto-indented blank lines (`\n    |`) with `M-Backspace` vs. `Backspace`.
- Fixing the last identifier before closing punctuation (`printf("hello world!");|` or `foo(bar, baz);|`).
- Navigating code with `M-b`/`M-f` and `C-Left`/`C-Right` across chained calls (`a.b(c)->d`) and blank lines.
- Selecting a range and hitting `M-Backspace` vs. `Backspace` vs. `C-w`.
- Using `M-Backspace` in floating pickers (`C-x C-f`, `M-x`, `M-s g`) on file paths and hyphenated command names.
