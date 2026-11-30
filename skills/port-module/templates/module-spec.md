# Port spec: <module name>

Source: darktable (the reference release, commit <commit>), `src/iop/<file>.c` `commit_params()` and `process()`, with helpers from `src/common/<helpers>`. The reference is darktable's CPU path.

Status: draft · reviewed · ported · verified. <What is ported, what is not yet.>

Golden result (case `<case>`, darktable test <NNNN>, <image>, <width>×<height>, <GPU>, <darktable build, if not the official package (decision 103)>): ΔE2000 mean <value>, p95 <value>, max <value>.

## Purpose

One paragraph: what the module does for the photographer, in editing terms, and how it achieves it, in one sentence of algorithm terms. Which Apertrust tool owns it (`docs/tools/README.md`).

## Pipeline

- **darktable position:** <iop order neighbours>
- **Apertrust slot:** <stage and number, as `crates/operations/order.md`'s table gives it (decision 22); where it is not darktable's place, why>
- **On an unedited photo:** <yes or no, as `crates/operations/order.md`'s column and the manifest's `default_enabled` give it (decision 28)>
- **The tool's kind:** <always on (`hide_enable_button`), on by default (`default_enabled` or its workflow's auto-applied preset) or off by default, switched (decision 115)>
- **Domain:** scene-referred or display-referred, as the slot's side of the tone mapper says (`docs/layers.md`, Scene and display domains)
- **Input and output:** raw mosaic, camera RGB or working RGB; colour space in and out
- **Assumes earlier modules:** <e.g. white balance applied, demosaic done>
- **Layer support:** yes or background only, and why

## Parameters

darktable params version <n>: <the fields in order, with types>.

| Name | darktable field | Type | Range | Default | Meaning | Owner |
| --- | --- | --- | --- | --- | --- | --- |
| | | | | | | |

Owner: the tool and tab whose controls set the parameter (`docs/tools/README.md`, Owners by operation; one owning tool per parameter), or "fixed" with the reason it has no editing meaning.

## Parameter versions

| Version | Change | Migration |
| --- | --- | --- |
| | | |

## Setup on the CPU (`commit_params`)

What `commit_params` computes from the parameters (lookup tables, matrices, normalised values), with formulas. This becomes `prepare` in `crates/op/<module>/src/setup.rs`.

## Per pixel (`process`)

Step-by-step, with formulas, in processing order. Name the darktable function for each step (`file.c:function`), so a reviewer can check it against the source.

1.
2.
3.

## Neighbourhood and scale

- **Neighbourhood radius:** <the manifest's `radius`, pixels at full resolution, whole-image passes left out, or none (built; `docs/plugins.md`, The reach); where darktable's overlap depends on the parameters or the scale, `tiling_callback`'s overlap, for the planned `Operation::reach` (decision 13)>
- **Scale dependence:** <how radii scale with `roi->scale` / `piece->iscale`, what darktable derives from the scaled lengths, and any branch taken on one, which follows the full-resolution length (decision 15); an iterated box mean's radii at each scale, r and r + 1 matching the variance (decision 63)>
- **Tile overlap needed:** <pixels>
- **Region-of-interest changes:** <`modify_roi_in/out` behaviour>
- **Viewport target** (an operation with whole-image passes; decision 63, `docs/engine.md`, Pipes): <mean ΔE2000 and the filter's share at 2400×1600, 1/2, 1/4 and 1/8 against the export downscaled>

## Precision and special values

- fp64 maths in darktable and how it is redesigned for fp32
- Clamps, thresholds and divisions that can misbehave
- How darktable handles NaN, infinity and negative values here

## CPU and OpenCL differences in darktable

Any place where `process_cl` and the OpenCL kernel differ from the CPU `process`. Apertrust follows the CPU code.

## Deliberate differences

- <Difference>: <reason>; its size, measured.

A departure from what darktable renders reproducibly is agreed first, and names the setting that keeps darktable's behaviour for the golden harness alone (decision 63).

## Tool binding notes

How the owning tools' controls reach the parameters: transfer functions, units the control shows differently from the engine (an inverted or rescaled value), and why each fixed parameter has no editing meaning. **What is an identity:** the setting where the operation changes nothing, or "none". **darktable's defaults for a new instance:** the values darktable's module starts from; a tool darktable leaves off on a new photo is switched, off until a control changes, then on with them (decision 32). The Owner column says who owns a parameter; this says how its control drives it.

- **Kind:** always on, on by default or off by default (decision 115), and what that means for the tool's on state and reset.
- **On an image that is not a raw:** what darktable's page shows and its `reload_defaults` there, a control unavailable or the tool switched (decision 111, planned).
- **Pickers:** each `dt_color_picker_new` call, its flags and colour space, and what `color_picker_apply` writes (decision 79; `docs/pickers.md`).
- **Presets:** darktable's, from `init_presets`.

## Actions and shortcuts

The module's actions and default shortcuts, and the table from darktable's paths to Apertrust's ids (decision 98; AGENTS.md). A custom widget's actions are darktable's for that widget.

| darktable's action | Kind | Default shortcut | Apertrust's id |
| --- | --- | --- | --- |
| `iop/<module>/<section>/<label>` | slider | | `tool-<tool>-control-<control>` |
| `iop/<module>/enable` | toggle | | `tool-<tool>-enable`, or none for a tool always on |

## Gradients

The parameters the kernel differentiates against, in its derivative entry points' order. Results of `apertrust-golden gradient` on the case and with `--synthetic`: relative error against finite differences per parameter, and forward against reverse mode per pixel. Any gap, understood and explained. Known non-smooth spots (clips, nodes, kinks).

## Test plan

- **Golden cases:** <darktable integration tests, edited sidecars for modes they lack>
- **Tolerance:** `Tolerance::DARKTABLE` (mean ΔE2000 ≤ 0.767, max ≤ 2.3), or a stricter or looser one with the reason
- **Invariants:** by the tool's kind (decision 115): a switched tool off is a no-op (decision 32); a tool on by default turned off skips its operations, checked by `apertrust-golden pipeline --off <tool>`; an always-on tool is never turned off; a tool always on or on by default, untouched at its defaults, renders the default pipeline; finite output for very bright, zero and negative input; <monotonicity or other operation-specific properties>; parameter migrations render identically

## Results

ΔE2000 per case (module effect, mean, p95, max, pixels over 2.3), per GPU, with the darktable build where it is not the official package (decision 103); timings.

| Case | Module effect (mean ΔE) | ΔE2000 mean | p95 | max | Pixels over 2.3 | |
| --- | --- | --- | --- | --- | --- | --- |
| | | | | | | |

## Changes after the reference release

`git log $DT_TAG..upstream/master` over the module's files, with upstream's commit and date: each change classified as a bug fix to follow, a behaviour change to evaluate, or a refactor to ignore (the `port-module` skill, Following an upstream darktable change).

## Open questions

-
