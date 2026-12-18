---
name: brew-install
description: Use when asked to install a package, CLI tool or GUI app on this Mac via Homebrew -- the install goes through the chezmoi-managed brew script, never a bare `brew install`
---

# Installing a Homebrew package

Homebrew packages are declared in the chezmoi source tree, in
`run_onchange_11-brew-packages.sh`. A bare `brew install` works but is lost on
the next machine. Add the package to the script and let `chezmoi apply` install
it.

## Sequence

1. **Go to the chezmoi source root.** `chezmoi cd` spawns an interactive
   subshell, which does not work from a non-interactive tool call. Use the
   equivalent:

   ```bash
   cd "$(chezmoi source-path)"
   ```

2. **Formula or cask?** Check before editing:

   ```bash
   brew info --formula <name>
   brew info --cask <name>
   ```

   CLI tools and libraries are formulae -> `packages` array. GUI apps and fonts
   are casks -> `casks` array. If both exist, ask which one is wanted. If
   neither exists, search with `brew search <name>` and confirm the right name
   rather than guessing. Third-party taps use the full `<user>/<tap>/<name>`
   form (e.g. `hashicorp/tap/terraform`).

3. **Check it isn't already there:**

   ```bash
   grep -n '<name>' run_onchange_11-brew-packages.sh
   ```

4. **Edit the array.** Add one entry per line, two-space indent, in
   alphabetical order where the surrounding entries are sorted. Do not touch
   the rest of the script.

5. **Syntax check and preview:**

   ```bash
   bash -n run_onchange_11-brew-packages.sh
   chezmoi diff
   ```

   The diff should show only the brew script change. If it shows other pending
   changes, stop and ask before applying -- `chezmoi apply` applies everything.

6. **Apply:**

   ```bash
   chezmoi apply
   ```

   Because the script is `run_onchange_`, changing it re-runs the whole thing:
   `brew update`, then `brew install` over every listed package. Expect it to
   take a while; already-installed packages are skipped.

7. **Verify** and show the output: `brew list --versions <name>` for a formula,
   `brew list --cask --versions <name>` for a cask.

## Rules

- Never `brew install` directly as the fix; the script is the source of truth.
- Do not commit the chezmoi change unless asked.
- If `chezmoi apply` fails partway, the brew error is in its output -- report it
  verbatim rather than retrying blindly.
