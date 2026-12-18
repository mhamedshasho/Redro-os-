# Redro OS — Branch Archive

This branch is a preservation snapshot. It does not replace `main`, delete branches, or rewrite existing history.

Each source branch's complete Git tree (all tracked files, including binary assets) is copied under `_branch-backups/`. Branch slashes are represented as double underscores in folder names.

| Original branch | Source commit | Snapshot directory |
|---|---|---|
| `main` | `47c99472861c3328b92fa0a375e0d3bd9bc2fe25` | `_branch-backups/main/` |
| `develop` | `b3ff52f47e89a01e28212be68abdfde11c3b4adc` | `_branch-backups/develop/` |
| `work/core-iso-build` | `c7e8bf1bc0343a78f0efc11fc19d67b38e656da3` | `_branch-backups/work__core-iso-build/` |
| `core/fedora-kde` | `9775c73a1b0b41c3ff3a6806052388ee16af6efa` | `_branch-backups/core__fedora-kde/` |
| `core-light/debian-xfce` | `e8095d565206b3dde221c956298d83a558797958` | `_branch-backups/core-light__debian-xfce/` |
| `docs/ai-developer-onboarding` | `05cda7588b77fb750d9addfeacbc087adacec93f` | `_branch-backups/docs__ai-developer-onboarding/` |
| `fix/core-build-diagnostics` | `e9f7c2822f57812d6ced341668b845bf431c6442` | `_branch-backups/fix__core-build-diagnostics/` |
| `fix/core-iso-under-2gb` | `519b1100334ff2b2a0077dc3dc3649841227d928` | `_branch-backups/fix__core-iso-under-2gb/` |
| `fix/core-light-trixie-packages` | `6abad623288b4da5b3bcde67273dd866a4f15a35` | `_branch-backups/fix__core-light-trixie-packages/` |
| `fix/core-lmc-diagnostics` | `35ee30cf6f4f933b1fc619fc781951d0b7f343ee` | `_branch-backups/fix__core-lmc-diagnostics/` |
| `fix/fedora45-kde-background-deps` | `eef4ba8554cf13d22a2cc4ccaca2e7aa889bb832` | `_branch-backups/fix__fedora45-kde-background-deps/` |
| `redesign/mint-inspired` | `7b1ead3cfc86303be30f77970e72bc93125dddaa` | `_branch-backups/redesign__mint-inspired/` |

## Important

- The root of this branch starts from the original `main` snapshot.
- All 12 branch trees are preserved as files in separate directories to avoid filename collisions and accidental overwrites.
- This is a file-level archive, not a merge of unrelated branch histories. Original branches and commit histories remain available.
- Use this branch as the recovery point before starting a new implementation.
