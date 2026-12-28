This is a Blood workspace (`workspace.blood` + member `package.blood` and `.blood` files).
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check`, `blood lint typo.core typo.proto typo.std typo.server typo.tui typo.cli typo custom_typo custom_typo.plugins`, and `blood test` after edits (all auto-sync disk).
Whenever you add, change, or remove a feature, record the change in `CHANGELOG.md` under `[Unreleased]`.
Whenever you make changes to `typo` or prepare a release, build the release binary and install it locally (`blood build typo.main --release -o ./typo && install -Dm755 ./typo ~/.local/bin/typo`).
