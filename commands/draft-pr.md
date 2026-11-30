---
description: Draft a pull request's title and description for the current branch against main, in the sections of the pull request template, with the results and checks a reviewer needs. Drafts only; opens the PR only when the user asks
argument-hint: [base branch, or a hint about the change]
allowed-tools: Bash(git status *), Bash(git diff *), Bash(git log *), Bash(git show *), Bash(git branch *), Bash(git rev-parse *), Bash(git fetch *), Bash(git push *), Bash(gh pr create *), Bash(pre-commit run *), Bash(cargo run --release -p apertrust-golden *), Bash(cargo test --release -p apertrust-raw *)
---

Draft a pull request for the current branch. $ARGUMENTS

1. **Scope.** Run `git fetch origin`, then take the commits on this branch that its base lacks: `git log --format=%B origin/main..HEAD` and `git diff origin/main...HEAD`. The base is `origin/main` unless the arguments name another, as a stacked pull request names the branch it builds on. On `main`, or with no commits ahead, say so: a pull request needs a branch, so suggest a name and stop. Uncommitted changes are not part of it; list them as such.
2. **Flag above the draft**, without fixing, anything a reviewer would send back (AGENTS.md, "Small, focused tasks"):
   - more than one control, one command or one feature in the pull request: propose the split;
   - a commit that may not build on its own: suggest checking each with `git rebase --exec 'cargo check --workspace --all-targets' origin/main`;
   - a commit that only fixes review, or only fixes another commit on the branch: it should be a fixup folded into the commit it fixes;
   - a commit without its `Signed-off-by:`, since the DCO asks one on every commit;
   - a pull request that changes only documentation (every file matched by `.github/docs-only-paths.txt`) but should run every check: suggest the `full-ci` label, and re-running the jobs after adding it, since a label starts no run.
3. **Title**: like a commit subject (`/draft-commit`'s style): sentence case, no prefix, no full stop, at most 72 characters. For a single-commit branch, that commit's subject.
4. **Description**: short and plain, the way a person writes one for a reviewer; it should fit on one screen. GitHub markdown, in the four sections of `.github/pull_request_template.md`, its comments replaced:
   - **What this changes and why**: what the branch does and why, in a few sentences, with a handful of bullets only when it touches several areas, each saying what changed, not which files. Name any architecture decision it records or changes by number here, and say what is left for later.
   - **Issue**: from the commits' trailers, `Closes #N` when the pull request finishes the issue, `Refs #N` when it is one step of it. When no commit names one, ask; a small fix may have none.
   - **Checks**: the template's boxes, each ticked only when it ran on this branch's code and passed, in this session or as the user reports it; one that did not run stays unticked, said so above the draft. Run `pre-commit run --hook-stage manual --all-files` unless this session already ran it on this code. When the branch changes the kernels, the engine or the golden harness, run `apertrust-golden run` and `gradient` for the cases it touches, unless this session already ran them on this code, and paste their results in the template's `text` block, each number with the GPU or machine that produced it; drop the block when there is nothing for it. When the branch changes the decoder, run the corpus test, or say plainly that it was not run. Never report a check that did not run.
   - **Sign-off**: the template's box, ticked when every commit carries its `Signed-off-by:`.

   CI does not need restating, but know what it runs (AGENTS.md, "CI"): every pre-commit check on one Linux runner, clippy for Linux, Windows and macOS among them, then the tests on Linux (lavapipe) and macOS (Metal); Windows' tests are off. A pull request that changes only documentation skips clippy, the API docs and the tests unless it is labelled `full-ci`. CI never runs the golden harness or the raw corpus, which need local data.

   No restating the title, no list of the docs updated, no closing summary. British spelling, as in the docs; never the names of commercial raw editors. No AI attribution line: AI help is disclosed once, in the README and the AI policy. Never mention working material or any file outside this repository.
5. **Write `PR.md`** at the project root, which git ignores: the title as its first line (`# <title>`), a blank line, then the description. If the file exists, read it first: when it drafts this branch, keep the user's edits and change only what the branch's new changes require; otherwise replace it. Reply with the file's path and the title, not its contents.
6. **Don't push or open the PR.** When the user asks you to open it, push the branch and run `gh pr create --draft`, with the title from `PR.md`'s first line and the rest of the file as the description (`--body-file`, through a temporary file), unless they ask for a ready PR. After that, CodeRabbit reviews it, and its approval, with the `ci-passed` and `signoff` checks, lets it merge. Its comments are answered under the fix bar in AGENTS.md's "Small, focused tasks". Never run `coderabbit review` locally, and never merge.
