---
description: Draft a commit message for the staged changes, or for every uncommitted change when nothing is staged, in the style of the project's history. Drafts only; the user commits
argument-hint: [what to include, or a hint about the change]
allowed-tools: Bash(git status *), Bash(git diff *), Bash(git log *), Bash(git show *), Bash(pre-commit run *)
---

Draft a commit message for this change. $ARGUMENTS

1. **Scope.** The staged changes (`git diff --cached`) if anything is staged; otherwise every uncommitted change: `git status --short`, `git diff HEAD`, and the untracked files themselves. The arguments can narrow it ("only the hooks"). Read the diff itself, not only its stat.
2. **A fix to a commit on this branch is a fixup, not a new commit.** When the change fixes one of the branch's own commits (`git log origin/main..HEAD`), after review or otherwise, propose `git commit --fixup=<sha>` naming that commit instead of drafting a message, and point to AGENTS.md's "One commit per piece of work" for folding it in. Never draft a commit that only fixes review.
3. **Style.** Short and plain, the way a person writes a commit message. Earlier messages in `git log` run long: don't copy their length.
   - **Subject**: what the change does, in sentence case: imperative ("Port AgX from darktable") or, for an architecture decision, "Record decision N: …" for a new one and "Change decision N: …" for a change to one. No type prefix, no full stop, ideally under 60 characters, never over 72.
   - **Body**: why the change was made, and what the diff doesn't show. Usually two to five sentences; a small fix may need none. Wrap at 72 columns. No list of the files or docs touched, no restating the subject, no closing summary; bullets only for a real list.
   - **Numbers**: only the one that matters (a ΔE, a timing), with its hardware. Point to the doc in this repository that has the details (`docs/ports/…`, `docs/engine.md`) instead of repeating them.
   - **Nothing private**: never mention working material or any file outside this repository; the message stands on what the repository holds.
   - **Voice**: plain words and short sentences, as you would explain the change to a colleague. No chains of semicolons, no hedging, no "This commit…".
   - British spelling, as in the docs; never the names of commercial raw editors.
   - **Trailers**: `Refs #N` when the work has an issue (`Closes #N` when this commit finishes it); ask for the number if the branch's other commits don't give it. Then the sign-off, `Signed-off-by:` with the committer's name and address from git's identity (the DCO, the Developer Certificate of Origin), which `git commit -s` adds. AGENTS.md allows an `Assisted-by:` or `Co-Authored-By:` trailer but never requires one: the draft adds none.

   For example:

   ```text
   Port grain from darktable

   The kernel follows darktable's noise and its mid-tones bias, and the
   tool plans the operation only while Strength is off zero, so an
   untouched photo renders as before.

   The five golden cases match within a mean ΔE2000 of 0.0008 on the
   M4 (docs/ports/grain.md).

   Refs #123

   Signed-off-by: Your Name <your email address>
   ```

4. **Flag, don't fix**, above the message, anything that should not go into this commit:
   - unrelated changes mixed in: propose a split, with the files for each commit, each commit building on its own;
   - code moved or renamed together with other changes: a move is a commit of its own that changes nothing else, so `git diff --color-moved` shows it whole (decision 119; AGENTS.md, "Code a person can read"); propose the split;
   - a `.slang` change without the matching change in `generated/`, files git should ignore (raws, models, `test-images/`), secrets, debugging leftovers;
   - whatever pre-commit's quick checks find on the changed files (`pre-commit run --files <changed files>`): licence headers, English literals in interface code, stale WGSL, formatting and the rest.
5. **Humanize.** Run the drafted message through the `humanizer` skill in its embedded mode. Where the two differ, the rules above win: British spelling, never the names of commercial raw editors, and the commit style of step 3, its subject and trailers included.
6. **Output** the message in one fenced `markdown` block, ready to copy, and nothing more than a line about any flag. Never stage, commit or amend: the user commits.
