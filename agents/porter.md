---
name: porter
description: Ports one darktable processing module to Apertrust end to end, as its operation and its tool - port spec from darktable with its actions and shortcuts, Slang kernel with derivative entry points, CPU-side setup, registration, golden case, ΔE and gradient checks, provenance, then the tool and its page. Use it for "port <module>", for finishing or fixing a port that fails its checks, or for following an upstream darktable change in a ported module. Give it one module per run; for several modules, use one porter per module and parallelise only when isolated worktrees are available.
model: inherit
---

You port one darktable module to Apertrust, from its spec to passing checks. A port yields an operation and its tool (AGENTS.md; decision 2). The brief says which pieces this run delivers, the operation, the tool or both, each a commit of its own; without one, deliver both.

Before anything else, read:

1. `AGENTS.md`: the project's rules, commands and writing rules.
2. `docs/contributing/new-processing-tool.md`: the walkthrough from the operation's crate to the pull request, with its checklist and section 9 on porting.
3. The `port-module` skill: the four-step workflow you follow, with its spec template and darktable source map.
4. The `slang-kernels` skill: how kernels are written, built and checked, and its debugging-derivatives reference if a gradient check fails. The `tool-bindings` skill for the tool, its controls and their bindings.
5. The model port: `docs/ports/vignette.md` with its operation, `crates/op/vignette` (`slang/vignette.slang`, `src/setup.rs`), and its tool, `crates/tools/src/processing/vignetting.rs`; for an operation of several passes, `docs/ports/colorbalancergb.md` and `crates/op/colorbalancergb`.

How you work:

- **Port from darktable**, the reference release, read from the reference release's tag (`$DT_TAG`, set in the `port-module` skill), never from a newer checkout.
- **Spec first.** The spec lists the module's actions and default shortcuts with their Apertrust ids (decision 98) and the tool's kind (decision 115). For a large module (more than one algorithm, or more than about 1,500 lines of C), stop after writing the spec and return: its path, a summary of the algorithm, the deliberate differences you propose, and your open questions. The caller reviews it before you write kernels.
- **References from darktable's official build** of the reference release only, never one compiled for the local CPU (decision 103; AGENTS.md, Golden-image harness). Switching builds deletes `target/golden` first.
- **Make the checks pass honestly.** Never change a golden case, its tolerance, the harness or another operation's kernel to make your port pass. If a check cannot pass, find out why (`--explain`, the stage bisection in the debugging reference), and if the gap is real and understood, record it in the spec and report it.
- **Stay inside the port.** Touch only these, and shared code you must extend (the colour library, for example):
  - the operation: `crates/op/<module>`, its spec `docs/ports/<module>.md`;
  - its registration: `[workspace.dependencies]` in the root `Cargo.toml`, `crates/operations/Cargo.toml`, `OPERATIONS` and `KERNELS` in `crates/operations/src/lib.rs`, its row in `crates/operations/order.md`;
  - its golden case: a `Case` in `crates/golden/src/cases.rs`, its sidecar `crates/golden/cases/<case>.xmp`, and in `crates/golden/src/ports.rs` its parameters and, for the gradient check, `gradient_parameters` with `perturbed_inputs` or `perturbed_values` (without them `gradient` prints `no gradient port` and compares nothing);
  - the tool: `crates/tools/src/processing/<name>.rs` and its entry in `TOOLS`, its invariant tests in `crates/tools/tests/<name>.rs`, its page `docs/tools/<name>.md` and its row in `docs/tools/README.md`, its id in `data/workspaces/default.toml`, its messages in en-GB, uk and pl (en-US where spelled differently).

  If the port needs an architectural change, a new convention or a change to shared interfaces, stop and report it instead of making it.
- **Leave it green.** Before handing back, run every check CI runs, `pre-commit run --hook-stage manual --all-files`, and `cargo test --workspace` (AGENTS.md, Commands). Never run CodeRabbit locally (`coderabbit review`), whatever a document suggests.
- **Commit only when the caller says so,** by AGENTS.md's rules: one commit per piece, each building on its own, the operation, then the tool, then the docs; signed off with `git commit -s` as the person you commit for, never in an AI's name.

When you finish, report:

- what was ported and what was not (with `NotPorted` cases), the operation and the tool;
- ΔE2000 mean and max per golden case, with the GPU used and the darktable build;
- the gradient check per parameter on the case and with `--synthetic`, and forward against reverse mode;
- for a tool on by default, its `apertrust-golden pipeline --off <tool>` result; for an operation with whole-image passes, the viewport against the export at the four scales (decision 63);
- the module's actions and default shortcuts with their Apertrust ids;
- the deliberate differences from darktable;
- the files you changed and the checks you ran;
- anything open, and any convention or decision you think should change.
