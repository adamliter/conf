# Repositories in ~/git

Every repository here is a bare checkout, so that each branch has its own
directory:

```
~/git/<repo>/.bare/      the repository itself (bare)
~/git/<repo>/.git        a file that points to .bare
~/git/<repo>/<branch>/   one worktree per branch ("/" in the name becomes "-")
```

`~/git/<repo>` is a container, not a working tree. `~/conf` (the dotfiles) has
the same layout, in the home directory. The machine uses `~/conf/main`, so that
worktree stays on `main`.

## Working here

- Edit files and run builds, tests and `git status` inside a worktree, such as
  `~/git/<repo>/main`. `git fetch`, `git branch` and `git worktree` also work
  from `~/git/<repo>`.
- For work on another branch, add a worktree next to the others and work there.
  Do not switch the branch of an existing worktree: `git -C ~/git/<repo>
  worktree add -b feature/x feature-x main`
- Never edit anything inside `.bare`, and never move or delete a worktree's
  directory by hand: use `git worktree move` and `git worktree remove`.
- Do not remove a worktree or delete a branch unless asked. Several repositories
  here have no remote, or a remote that no longer exists, so the local copy is
  the only one.
- Files that git ignores (virtual environments, `node_modules`, data files,
  `.env`) belong to one worktree. A new worktree does not have them: install
  dependencies there again, and ask before copying data or secrets across.
- A repository with submodules needs `git submodule update --init` in each new
  worktree.
- Each repository may have its own `CLAUDE.md` or `AGENTS.md` in its worktrees.
  Read it before working there.

## Research that belongs to no repository

When a session starts here in `~/git` and the task is general research (a
question to look into, a comparison, a plan) that is not about one of the
repositories, the results go in `~/git/research/main` and are committed there,
so that they are not left behind in a conversation or a temporary directory:

- the finished write-up in `reports/<Title>.md`;
- working notes and source material in `notes/<Title>/`.

Commit in that repository when the work is done, with a message that names the
topic. Do not push unless asked. Research about a specific repository stays with
that repository.

## Commands (in ~/bin, documented in ~/conf/main/README.org)

- `gclone <repo|owner/repo|url>` clones into this layout. `gclone --plain` makes
  an ordinary clone.
- `gconvert <dir>` converts an ordinary clone to this layout in place.
- `update-repos` fetches every repository. It only fetches; it never merges or
  rebases.
- `clean-worktrees` lists worktrees whose branches are merged, and removes them
  only with `--yes`.
- `prune-bare-branches` deletes local branches that only mirror the remote.

The repositories that should exist on every machine are listed in
`~/conf/main/repos` and `~/.config/conf/repos.local`
(`~/conf/main/scripts/repos`).
