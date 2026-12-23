# Typo Editor — Syntax Showcase

> **Emacs's ergonomics, Helix's glass** — built natively in [Blood](https://blood-lang.org/).

Try pressing `C-x t` to preview themes live, `C-x 3` to split vertically, or `C-x p f` to fuzzy-jump across files with highlighted previews!

---

## Embedded Fenced Code Blocks

### Blood

```blood
pub fn greet(name: str) -> str {
    let count: u64 = 42
    "Hello ${name}, build #${count}"
}
```

### TypeScript

```ts
export async function ping(url: string): Promise<boolean> {
  const res = await fetch(url);
  return res.ok;
}
```

### SQL

```sql
SELECT plan_tier, COUNT(*) AS active_users
FROM accounts
WHERE active = TRUE
GROUP BY plan_tier;
```

- **Private RAM**: `< 1 MB` (`RssAnon`)
- **Multi-client daemon**: `typo --daemon` + `typo attach`
- **Native Git gutter**: live `▎` markers + `C-x v` menu
