---
name: forgejo-pr
description: Take one task into its own git worktree, implement it, commit, push to the Forgejo remote (privorigin), and open a PR with fj. Use when asked to work a task in its own worktree and open a PR on git.hannses.de.
---

# forgejo-pr: task -> worktree -> commit -> PR

## Rules

- Never `git stash`/`pop` or `git checkout` in the main checkout (shared with other sessions).
- No local nix eval or build in dotfiles. Verify by reading, `bash -n`, or `nu --ide-check`.
- Push to `privorigin` (Forgejo), not `origin` (GitHub).
- If the task says "propose first", "confirm", or asks what it means, don't implement it.

## Decision gate

If a task needs a decision first, stop before creating anything. Return:
- the task id and one-line description,
- the open question as 2-4 options, recommended first marked "(Recommended)",
- what you already checked.

The orchestrator asks the user, then starts a new subagent with the chosen option. Never guess a choice.

## Steps

1. **Worktree:** `git -C /home/hannses/.dotfiles worktree add -b aiimpl/<slug> /home/hannses/.dotfiles/.claude/worktrees/<slug> main`. Work only there, with absolute paths.
2. **Implement:** read `task <id> info`, make the smallest change, verify.
3. **Commit:** conventional message ending with `Co-Authored-By: Claude Haiku 5.5 <noreply@anthropic.com>`.
4. **Push:** `git -C <worktree> push -u privorigin aiimpl/<slug>`.
5. **PR:** write the body to `<scratchpad>/pr-body.md`, ending with `🤖 Generated with [Claude Code](https://claude.com/claude-code)`. Then:
   `fj --host git.hannses.de pr create --repo borbitter/dotfiles --base main --head aiimpl/<slug> --body-file <scratchpad>/pr-body.md "<title>"`
   The title is positional, not a flag. The body states what changed, what was verified, and that no local nix eval or build ran.
6. **Report:** decision request, or task id, branch, worktree, commit, PR number and URL, what was verified, what was not.
