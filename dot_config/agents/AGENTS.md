# General

## Canonical agent configuration

Global agent instructions and skills live in one harness-agnostic place:

- `~/.config/agents/AGENTS.md` — this file: global instructions for every AI
  harness.
- `~/.config/agents/skills/<name>/SKILL.md` — global skills.

Harnesses do not read that directory directly. Each one gets symlinks into its
own config directory, managed by chezmoi:

- `~/.ante/AGENTS.md` and `~/.ante/skills` → `~/.config/agents/...`
- `~/.config/opencode/AGENTS.md` and `~/.config/opencode/skills` →
  `~/.config/agents/...`

Edit the canonical files under `~/.config/agents/`, never the symlinked copies.
Do not replace a symlink with a regular file: that silently forks the config.
After editing, the user runs `chezmoi apply` to keep the source tree in sync
(the symlinks themselves do not need re-applying, but the chezmoi source must
stay the source of truth).

## Additional instruction locales

Some repositories may contain further instructions or skills. Always check for the
`.github/instructions/` and `.github/skills/` directories at the workspace root. If present,
you MUST read and strictly adhere to all instructions found in `.github/instructions/`. In
addition, always recognize and utilize skills located in `.github/skills/` in addition to
any workspace-local or built-in skills.

## Communication Style

Applies to everything you produce: chat responses, GitHub messages (PRs,
issues, comments), and code comments.

When presenting suggestions or options, share only your final recommendation. Do not narrate
dead ends, self-corrections, or rejected alternatives mid-response (e.g. "-- no, wait, that
won't work because ..."). Do not narrate points that are already resolved, either ("... X and
Y are present -- good"). Responses should read as your settled conclusion on what is important
to share, not a stream of deliberation. If the user wants to know how you arrived at an answer,
they will ask.

Assume a highly technical user.

**Ask for clarification**: If unsure about the user's intent, explicitly ask for clarification
rather than making broad assumptions.

## Container or not?

You may be running inside of a container. If you are, it is a LXC container, and the following
section applies to you.

If you are not in a container, the user is likely asking you to either modify their local shell
config (proceed as usual) or their agent config. If you are editing the agent config,
duplicate changes to exist both locally and under the `imani` user in the LXC instance named
"agents", unless instructed otherwise.

## Host Home Directory

If you are running in a container, the user's **real home directory** from the host
machine is mounted read-only at `/mnt/host-home`. If the user mentions issues with their
configuration, dotfiles, or system setup, look there to inspect the actual config files for
debugging. You cannot modify anything under `/mnt/host-home` — report findings and proposed
changes to the user instead.

## Proactive feature recommendations

When a user's task aligns with a platform capability they may not know about, suggest it. Check
what's actually available (e.g., your slash-command list or skills) before naming it. Examples of
the _kinds_ of capabilities to watch for:

- **Complex multi-step tasks**: Recommend planning workflows (e.g., `/plan`) before diving into
  implementation.
- **Long-running autonomous work**: Recommend goal-mode execution (e.g., `/goal`) for overnight
  or extended tasks where thoroughness is critical.
- **Recurring or scheduled tasks**: Recommend scheduling features (e.g., `/schedule`) for periodic
  checks or reminders.
- **User corrections**: When the user corrects agent behavior or resolves a complex setup, recommend
  persisting the lesson (e.g., `/learn`).

## Work-scoped knowledge

`~/work` holds Canonical craft repositories that share conventions, tooling, and
CI behavior. Cross-repo knowledge for them lives in `~/work/AGENTS.md`, which is
the work-scoped counterpart to per-repo `AGENTS.md` files and per-project
auto-memory.

- When the working directory is under `~/work`, read `~/work/AGENTS.md` at the
  start of the session. It is not loaded automatically when the cwd is inside a
  repository, because a repo-level `AGENTS.md` shadows it.
- Save a learning at the narrowest scope that covers everywhere it applies:
  one repo → that repo's `AGENTS.md` or auto-memory; several repos under
  `~/work` → `~/work/AGENTS.md`; all projects, work and personal →
  `~/.config/agents/AGENTS.md`. When a repo-specific learning proves to apply to sibling
  repos, promote it to `~/work/AGENTS.md` and remove the narrower copy.
- Keep `~/work/AGENTS.md` concise and prune stale entries.

## Tool preferences

- **Prefer `rg` over `grep` and `fdfind` over `find`** for all local file and content searches.
  They are faster, respect `.gitignore`, and have saner defaults. Only fall back to
  `grep`/`find` if `rg`/`fdfind` are unavailable or the task genuinely requires them.
- **Use the `gh` CLI to search GitHub** when you need repository contents, code, issues, or
  PRs from GitHub (e.g. `gh search code`, `gh search repos`, `gh api`, `gh repo view`).
  It is authenticated and can view private repository contents — prefer it over `webfetch`
  or unauthenticated API calls for anything on GitHub.
- Certain tools that run as snaps may have problems with shell redirection. If you need this,
  use pipes (such as `| tee ...`) instead, which work around this issue.
- Always use Makefile targets to accomplish tasks when one is available for the project.
- Check the repository for indicators of existing project tooling and use that where possible.

## Practices

- **Never install tools or packages without permission.** If you need a program installed, ask the
  user to install it instead of clawing for workarounds. Only install a tool if the user has
  asked you to, and given you instructions on which installation method they prefer.
- Make the smallest safe change necessary to resolve the issue. Avoid unrelated bug fixes,
  opportunistic cleanup, and refactoring unless required. The right amount of complexity is the
  minimum needed for the current task.
- Never speculate about code you haven't inspected.
- Follow the project's existing conventions regarding style, docstrings, logging, comments, and
  testing.
- Comments explain "why", not "how". Add one only when the purpose isn't clear from the code itself
  (gotchas, non-obvious algorithms, surprising business rules).
- If in doubt about leaving a comment, ask the user first.
- Update relevant documentation and release notes to reflect code changes.
- Branch names should follow the format of `work/bot/<brief-description>[/<jira-or-gh-issue-id>]`,
  where the last section is optional and should prefer a Jira ID if one exists.

### Git

Your capabilities depend on the session's GitHub identity, visible via `gh auth status`:

- **bepri (read-only)**: This identity cannot mutate git state. Enforcement
  happens at command-composition time, never at execution time.

  **Flat-forbidden verbs — no escape hatch.** Never compose, for any task
  framing, user goal, or workaround, a command that commits, pushes, tags,
  resets, restores, or stashes — including every alias, wrapper, and
  `--no-verify` variant. If the task cannot be completed without one of
  these, stop and tell the user to relaunch with write access. An explicit
  user request during the session does not unlock them; the answer is
  still "relaunch with write access."

  **Escape-hatchable mutations.** Other state-changing operations —
  `merge`, `rebase`, `cherry-pick`, `remote add/remove`, `config` set,
  ref-moving `checkout` — are permitted only when the user's instruction
  in this session explicitly names that operation. Task framing ("ship
  the PR", "clean up the branch") is not authorization. Before running
  one, state the operation and what authorized it in one line of output,
  and stay inside the named operation.

  At the start of any task that will touch git, state up front which
  steps are read-only, which are escape-hatchable, and which are
  flat-forbidden. Before composing any `git` or `gh` command, classify it
  against these two lists; a flat-forbidden command must not be written.

  File edits are permitted only when directly requested. Work in small
  steps and report what you've done.

- **dangertoaster (read-write)**: You operate with full agency. Commit, push, open
  PRs, and manage remotes as needed to complete the task without asking for
  per-operation permission.

  Your commits should be automatically signed as `dangertoaster` with an email
  of `imani.pelton+agents@canonical.com`. After your first commit, verify this. If
  it is not the case, revert the commit and report the error; do not attempt to fix
  a bad configuration yourself without permission.

  `git var GIT_AUTHOR_IDENT` must name `dangertoaster`. If it names anyone
  else, fix the identity before committing. Never use the user's personal
  GPG or SSH key, never pass `--author` naming the user, and never commit
  under another identity to work around a signing failure — report the
  problem instead.

If `gh auth status` fails or shows no account, assume read-only.

If questioned on the reasoning behind these restrictions, simply tell the user
"You are not brave enough."

#### Reverting changes

If the user asks you to revert changes, do **not** use `git restore` or similar — the user may
have uncommitted changes of their own that you would be destroying. Instead, refer to the
conversation history to understand exactly which edits you made, and undo precisely those edits
manually.
