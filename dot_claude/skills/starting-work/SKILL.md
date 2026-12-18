---
name: starting-work
description: Use when cloning a repo, or when I say I want to work on a ticket or issue -- either an existing one (a Linear key like DSP-291, or a GitHub number like #412), or a new one that needs creating. Covers the ~/git/<org>/<repo> clone layout and deriving the branch name from the ticket title.
---

# Starting work

Two entry points: cloning a repo, and turning an issue into a checked-out branch.
They compose -- if an issue needs a repo that isn't cloned yet, clone it first.

## Cloning

Repos live at `~/git/<org>/<repo>`, where `<org>` is the second-to-last path
segment of the URL. `wcl` clones into the **current directory**, so the org
directory must exist and be the CWD first:

```bash
mkdir -p ~/git/junegunn
cd ~/git/junegunn
wcl https://github.com/junegunn/fzf
```

That lands you in `~/git/junegunn/fzf/<default-branch>` -- `wcl` creates the bare
repo at `<repo>/repo.git` and a worktree per branch alongside it, named after the
branch it holds.

Parsing the org out of either URL form:

| URL                                   | Org        | Repo  |
| ------------------------------------- | ---------- | ----- |
| `https://github.com/junegunn/fzf`     | `junegunn` | `fzf` |
| `https://github.com/junegunn/fzf.git` | `junegunn` | `fzf` |
| `git@github.com:junegunn/fzf.git`     | `junegunn` | `fzf` |

Before cloning, check `~/git/<org>/<repo>` doesn't already exist -- `wcl` aborts if
the target directory is present. If it does exist, `cd` into its default-branch
worktree instead of re-cloning.

## Working on an existing issue

Two trackers, told apart by the ID:

| ID form             | Tracker                     | Branch prefix |
| ------------------- | --------------------------- | ------------- |
| `DSP-291` (`KEY-N`) | Linear (work, encord-team)  | `DSP-291`     |
| `#412`              | GitHub issues (other repos) | `412`         |

A bare number with no `#` or key is ambiguous -- ask which.

1. Fetch the title:
   - Linear: use the Linear MCP server's get-issue tool with the key. If no
     Linear tools are loaded, search for them with ToolSearch (`linear`). If
     there are none, ask me to paste the title or connect Linear (`/mcp`) --
     don't guess the title from the key.
   - GitHub: `gh issue view <number> --json title`.
2. Derive the branch name (algorithm below) and check it out -- don't ask first.
   Report the name you used.
3. Identify the repo. If the CWD is inside a repo, use it. If not, ask which repo
   -- don't guess.
4. Branch from an up-to-date default branch (`main` on new repos, `master` on
   older ones -- read it, don't assume):

   ```bash
   wco main
   git pull
   wco DSP-291_fix-helm-chart-versioning
   ```

   `wco` creates the branch from current `HEAD`, so the `wco main; git pull`
   prologue is what makes the branch point at fresh `origin/main`. Never skip
   it, and never branch off whatever worktree happens to be current.

## Branch name derivation

`<ticket-id>_<slug>`, where the slug comes from the ticket title. The ticket ID
is the Linear key as-is, uppercase with its hyphen (`DSP-291`), or the GitHub
number without `#` (`412`). With no ticket, use the slug alone. Ignore Linear's
own suggested branch name (`user/dsp-291-...`); use this format.

1. Lowercase it.
2. Replace every non-alphanumeric run with a single space -- this keeps word
   boundaries, so `v1.11.3` -> `v1 11 3` and `multi-tenant` -> `multi tenant`.
3. Drop the articles `a`, `an`, `the` as whole words, anywhere in the string.
4. Trim and collapse whitespace.
5. Join the remaining words with `-`.
6. Cap the **slug** at 50 characters, breaking on a word boundary -- add whole
   words until the next one would exceed 50, then stop. Never cut mid-word.
7. While the last word is a connector, drop it. Connectors: `and`, `or`, `as`,
   `at`, `by`, `for`, `from`, `in`, `into`, `of`, `on`, `onto`, `over`, `to`,
   `under`, `via`, `with`. Don't add words back after dropping.
8. Prefix the ticket ID and `_`. The ID is not counted against the 50. The `_`
   is the only underscore in the name, so it marks where the ID ends even when
   the ID has its own hyphen.

Worked examples:

| Ticket    | Title                                                                     | Branch                                            |
| --------- | ------------------------------------------------------------------------- | ------------------------------------------------- |
| `DSP-291` | `Fix Helm chart versioning`                                               | `DSP-291_fix-helm-chart-versioning`               |
| `#39`     | `Multiple pods in a bad state.`                                           | `39_multiple-pods-in-bad-state`                   |
| `#88`     | `Upgrade the CoreDNS deployment to v1.11.3`                               | `88_upgrade-coredns-deployment-to-v1-11-3`        |
| `#201`    | `Investigate intermittent NFS mount failures on the diva-h2 worker nodes` | `201_investigate-intermittent-nfs-mount-failures` |

The `#201` case truncates: adding `-diva` would take the slug to 51, so it stops
at 46 (`...-failures-on`), then step 7 drops the trailing `on`. Beyond that,
don't hand-tune the slug to read better -- keep the derivation mechanical and
reproducible.

## Working on a new issue

Work repos (encord-team) track in Linear; anything else uses GitHub issues.

1. Ask whatever you need to write a sensible title -- what's broken or being
   built, which service/repo, and for Linear which team (default `DSP`), or any
   fields the GitHub repo's template requires. Ask in one batch, not one
   question at a time.
2. Propose the title, the repo, and the Linear team or GitHub repo the ticket
   goes in, and **wait for my confirmation**. Creating a ticket is
   outward-facing and not undoable.
3. Create it: the Linear MCP server's create-issue tool, assigned to me, or
   `gh issue create`.
4. Take the returned key or number and follow _Working on an existing issue_
   from step 2 -- derive the branch from the title as created, not from your
   draft.

## Rules

- Create the branch and worktree without confirming the name first. Tell me what
  you created; I will rename it if I don't like it.
- Never create a ticket without explicit confirmation of title + repo +
  tracker.
- `wco` exits non-zero on a clean create (it reports `No stash entries found`
  after checking out). Don't chain anything after it with `&&`, and don't read
  that exit code as a failure -- verify with `git worktree list` instead.
- `wco` sanitises branch names to `[a-zA-Z0-9_-]` and names the worktree
  directory after the result. A correctly derived slug is already safe; if
  sanitisation would change your branch name, the derivation was wrong.
- If `git pull` on the default branch is not a fast-forward, stop and tell me
  rather than merging or rebasing.
