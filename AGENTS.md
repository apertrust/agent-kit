# Agent kit

The skills, agents and commands for working on [Apertrust](https://github.com/apertrust/apertrust) with AI coding agents. The README says how to install them. This file is for working on the kit itself.

## Layout

- `skills/<name>/SKILL.md`, with its `references/` and `templates/`.
- `skills/humanizer/`: blader/humanizer's skill, vendored under MIT. Never edit it here; update it from upstream as the README says.
- `agents/<name>.md` and `commands/<name>.md`, one file each.
- `docs/harnesses.md`: the source-to-harness support map and the checklist for
  extending an integration.
- `.claude-plugin/plugin.json` and `marketplace.json`: the Claude Code plugin (name `apertrust`) and its marketplace (name `agent-kit`).
- `install.sh`: copies the kit into a checkout. `tools/check-paths.sh`: checks the kit's paths against a checkout.

## The kit follows the main repository

The files are written for a checkout of the main repository, and the paths in them (`docs/…`, `crates/…`, `tools/…`) are relative to it. Do not rewrite them to be relative to the kit.

"Decision N" in the skills and agents refers to decision N of the main repository: the file `docs/decisions/NNNN-*.md`, listed in `docs/decisions/README.md`, with the question, the options, what was chosen and why. The kit is used from a checkout of the main repository, where those files are, so read the decision before changing a rule it explains. A record wholly replaced by a later one is a stub that says "Superseded by NNNN" (decision 66): follow its successor. A decision still in an open pull request has no file on main yet: cite it only once it lands.

A change here usually follows a change in the main repository: a renamed script, a moved document, a new convention. Make it here when the main repository's change has landed. The main repository's `AGENTS.md` is the contract for `agents/` and `commands/`: its "Project skills" section (the agents' roles, "Small, focused tasks", commits and fixups, CodeRabbit's fix bar, the commands, the hooks), its "Commands" and its "Writing rules"; decision 66 names the kit's skills among what must agree with a decision. Before a release, diff the main repository's `AGENTS.md` and `docs/decisions/` since the last sync, and update the skills, agents and commands to match. Before you open a pull request, run:

```sh
tools/check-paths.sh <main checkout>
```

It lists the paths the kit names that the checkout lacks. It skips the paths the checkout's `.gitignore` covers, which exist only on some machines or after an install, and darktable's `data/kernels/` and rawler's `data/cameras/`, which the skills name on purpose; any other path it lists is a mistake to fix. Name a file by its path only once it exists in the main repository, and describe a planned one in words. Name a skill or a command by its name (the `slang-kernels` skill, `/draft-commit`), never by an installed path such as `.claude/skills/…`, which the plugin install does not create.

## Installing

The kit is opt-in: nothing in the main repository turns it on, and a contributor chooses whether to install it. It reaches a checkout in two ways, the Claude Code plugin or `install.sh`, which installs copies, never symbolic links. The main repository's `.gitignore` covers the folders it writes (`.claude/skills/`, `.claude/agents/`, `.claude/commands/`, `.claude/.agent-kit-installed`, `.agents/`, `.kimi-code/`, `.codex/agents/` and `.codex/.agent-kit-installed`), so keep to them, and tell the main repository if the script writes anywhere else.

`install.sh CHECKOUT [--harness claude|codex|opencode|copilot|kimi|all] [--uninstall]` records the files it installs in a manifest per target folder: `.claude/.agent-kit-installed`, `.agents/.agent-kit-installed`, `.kimi-code/.agent-kit-installed` and `.codex/.agent-kit-installed`. Each manifest has two comment lines (the kit's version from `.claude-plugin/plugin.json`, and its commit), then one path per line, relative to the checkout. A second run updates, adds and removes exactly the listed files, `--uninstall` removes exactly them and the manifest, and a file the script did not install is skipped, never replaced or removed. When you change the script, test on a scratch checkout: install, run again after changing and after removing a kit file, a foreign file of the same name, and uninstall leaving foreign files. Keep it POSIX (`cp -R`, `mkdir -p`, no `ln`, no GNU-only flags) so that it runs in Git Bash on Windows.

When a new kind of file joins the kit, add it to the script and to the README's table of what each harness reads.

Keep canonical project guidance in `skills/`, `agents/` and `commands/`.
Harness-specific output formats and capability adaptations belong at the
integration boundary. Update `docs/harnesses.md` and the README support table
when adding or changing an integration.

## Formats

- **Skills:** `SKILL.md` starts with YAML front matter holding `name` (the folder's name) and `description` (what the skill does and when to use it). Codex, opencode and Copilot read the same folder format from `.agents/skills/`.
- **Agents and commands:** Markdown with front matter, in Claude Code's format. Kimi Code reads the agent files from `.kimi-code/agents/`, the script renaming `WebFetch` to `FetchURL`, pointing `.claude/` paths at `.kimi-code/`, adapting `/port`'s worktree and resume steps to Kimi's Agent tool, and giving the product manager a `subagents` list for the other kit agents. Each command is installed as a flat skill, `.kimi-code/skills/<name>.md`, named after its file; keep a command's name apart from every skill's. Opencode and Copilot get the skills only.
- **Codex agents and commands:** The installer converts each agent's Markdown body to a standalone TOML custom agent in `.codex/agents/`, rewriting skill paths to `.agents/skills/`. Each command becomes an invokable skill folder in `.agents/skills/<name>/`; skill names must stay unique across the skills and commands. Codex does not use the Claude `tools` allow-list, so generated agents inherit the session's tools and permissions.
- **Plugin:** `.claude-plugin/plugin.json` needs `name`; the marketplace entry's `name` must equal it, and its `source` is `./`. Run `claude plugin validate .` after editing either file. Keep `version` in step with the changes you ship. The main repository's `AGENTS.md` names the kit version its checkout expects ("version X.Y.Z for this checkout"), so a release changes that line there too, and `install.sh` notes a checkout that expects another version.

## Rules

- Scripts start with the GPL-3.0-or-later header, as comments after the shebang. The first line of the header is "Apertrust, a free, non-destructive, cross-platform raw photo editor". Copy it from `install.sh`. Scripts are POSIX `sh` with `set -eu`; run `shellcheck` if it is installed.
- Commit with `git commit -s`: every commit carries your `Signed-off-by:` (the DCO). An `Assisted-by:` or `Co-Authored-By:` trailer is allowed but never required: AI help is disclosed once, in the main repository's README and `AI_POLICY.md`.
- Never write the names of commercial raw editors.
- Never refer to private notes, private repositories or files that are not in a public repository.
- Keep commit messages and pull request descriptions short and plain. British spelling.
- The main repository's `AGENTS.md` holds the rules for contributions to Apertrust itself.
