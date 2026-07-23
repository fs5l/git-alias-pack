# git-alias-pack

Git aliases for everyday work plus a wrapper that refuses plain force-pushes to protected branches.

## Quick start

Clone the pack and run the installer:

```sh
git clone https://github.com/fs5l/git-alias-pack.git
cd git-alias-pack
./install.sh
```

The installer adds one include entry to your global git config and prints the file it points at.

Try an alias and the guarded push path:

```sh
git lg
git pushf
```

## Guard behaviour

`git pushforce` is a thin wrapper around `git push --force`. It checks the destination branch before the push runs.

- `main`, `master`, `trunk`, and `release` are protected by default.
- Plain `--force` or `-f` is refused for those branches.
- `--force-with-lease` is allowed because it verifies the remote tip first.
- `GIT_SAFE_PUSH_ALLOW_FORCE=1` bypasses the check for one command.
- `GIT_SAFE_PUSH_PROTECTED` replaces the default branch list.

Example refusal:

```text
$ git pushforce origin main
git-safe-push: refusing plain force push to protected branch 'main'
git-safe-push: use --force-with-lease or set GIT_SAFE_PUSH_ALLOW_FORCE=1
```

## Aliases

| Alias | Command |
| --- | --- |
| `lg` | `log --oneline --graph --decorate --all` |
| `st` | `status -sb` |
| `br` | `branch -vv` |
| `unstage` | `reset HEAD --` |
| `last` | `log -1 --stat` |
| `aliases` | `config --get-regexp ^alias` |
| `pushf` | guarded `push --force-with-lease` |
| `pushforce` | guarded `push --force` |

## Layout

```text
.gitconfig              include entry for the alias file
git/aliases.gitconfig   alias definitions
bin/git-safe-push       force-push guard
install.sh              idempotent include installer
tests/test_guard.sh     guard checks
```

## Tests

Run the shell checks and the guard tests:

```sh
bash -n bin/git-safe-push install.sh tests/test_guard.sh
shellcheck -S error bin/git-safe-push install.sh tests/test_guard.sh
tests/test_guard.sh
```

## Limits

The guard reads arguments, not your full git config, so unusual refspec forms can fall through. It is a local safety net, not a server-side branch protection replacement.

Use `git push --force-with-lease` for shared branches, and keep real branch protection on the remote.
