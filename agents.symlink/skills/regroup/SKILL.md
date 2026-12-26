---
name: regroup
description: Synchronize git repositories across connected Superego machines — fetch, pull, push, rebase, and reconcile branches, worktrees, and submodules without stranding or clobbering work. Use when the user asks to regroup, sync repos across machines, or make sure all machines are up to date.
---

# Regroup

Bring the current repository — or a user-specified set of repositories and
machines — into sync across all connected Superego machines. Fetch, fast-forward and rebase clean idle checkouts.
Follow each project's push rules on every machine. This skill grants no push
permission. If approval is required, ask before pushing and continue with
independent local checks while waiting.

Run every SSH command with `timeout 60 ssh -o BatchMode=yes …`. If it times
out, check the remote state before retrying any operation that changes it.

## Scope

- **Repositories**: default to the current repository; if the user names
  multiple repositories or "all", apply the workflow to each.
- **Machines**: discover dynamically via `superego machines --json` (local plus
  every enabled, answering machine and its SSH target). Narrow to the user's
  named subset when specified. Never hardcode machine names.

## Workflow

1. **Discover machines and locate checkouts**
   - Run `superego machines --json` to get local and remote machines, their SSH
     targets (`config.target`), and reachability (`state`). Note unreachable
     machines and continue with the rest.
   - Determine the canonical remote URL and trunk (`origin/HEAD`, falling back
     to `main`, then `master`) from the local repo.
   - Locate the matching checkout on each reachable machine: check
     `superego project list --json -m <machine>` first (matching `remote`),
     falling back over SSH to the matching path under `~/dev` or searching by
     remote URL.
   - List extra worktrees (`git worktree list --porcelain`) and submodules
     (`.gitmodules` / `git submodule status`) on each checkout.

2. **Audit every machine before changing anything**
   - Check active Superego threads on each machine
     (`superego threads --json -m <machine>`) and flag any checkout or worktree
     with a thread currently working in it.
   - On every reachable checkout (read-only first), run `git fetch --all --prune`
     and inspect:
     - current branch and `HEAD` commit
     - `git status --short --branch` (staged, unstaged, untracked)
     - stashes (`git stash list`)
     - ahead/behind counts vs. `origin/<trunk>` and upstream tracking branch
     - extra worktrees and submodule state (`git submodule status`)
   - Note the starting state per machine before mutating anything (only print a
     separate pre-flight summary if you need to pause and ask the user).

3. **Reconcile dirty work and unpushed commits**
   - Skip any checkout or worktree where an active thread is currently working.
   - **Local machine**: commit uncommitted local work only when appropriate
     (e.g., the user asked to ship/push local changes too, following
     `ship`-style logical commits); otherwise leave ambiguous WIP alone and
     note it.
   - **Other machines**: never silently commit dirty WIP on a remote machine —
     another session or agent may be mid-edit. Report it and ask before
     committing.
   - When authorized, push commits and local-only branches from idle, clean checkouts to
     `origin` (`git push origin <branch>` or `-u origin <branch>`) so work is
     not stranded on one machine. Never force-push.

4. **Sync trunk and active branches across machines**
   - Fetch `origin` again on machines that need commits just pushed from
     another machine.
   - On clean, idle checkouts, fast-forward (`git pull --ff-only`) when
     possible; otherwise rebase onto `origin/<trunk>` (or the branch's tracking
     branch).
   - Resolve straightforward, mechanical conflicts carefully and continue the
     rebase. Never resolve conflicts wholesale with `ours` or `theirs`.
   - For any substantive conflict (both sides changed behavior, intent is
     ambiguous, data could be lost, or a design choice is needed), leave the
     rebase paused, explain the competing changes, and ask the user.
   - **Submodules**: fetch and inspect submodule state. When a submodule
     working tree is clean and behind the commit pinned by the superproject,
     update it with `git submodule update --init`. Never silently advance a
     superproject's pinned submodule pointer without explicit intent.

5. **Report**
   - Keep the report compact and narrow-pane friendly — **avoid wide Markdown
     tables** (especially with paths, long notes, or 5+ columns; they overflow
     horizontally and wrap into tall empty rows).
   - Lead with a one-line outcome (e.g., `All synced at main @ ccbf133f — nothing to push.`).
   - Follow with a tight bullet list, one bullet per machine:
     `- **<machine>** — \`<branch>\` @ \`<short-sha>\` (<actions taken, e.g. fast-forwarded 10 commits / already up to date / skipped: no checkout>)`
   - Put extra details only when actionable or noteworthy (dirty WIP, active
     threads, stashes, conflicts, unreachable machines, unpushed branches) as a
     short sub-bullet or a brief **Notes** line underneath. Omit hostnames,
     full checkout paths (unless ambiguous), `0/0` noise, and lists of stale
     already-merged branches.

## Guardrails

- Never discard local work, run `git reset --hard`, or clean untracked files.
- Never force-push or use `--force-with-lease`.
- Never touch a checkout or worktree where an active agent thread is working.
- Never silently commit WIP on another machine without asking.
- Do not abort the whole regroup when one machine is unreachable or dirty;
  sync what is safe and report the rest.
