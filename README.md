# Horizon VR — Meta Quest 3 Overlay (`AhmadotEng/Horizon-VR-Quest3`)

Private version-controlled overlay, patches, configs, multi-agent commit history, and role playbook for **Minecraft Java Edition 26.3 in Rust** ([Horizon](https://github.com/horizon-rust/horizon)) with [horizon-vivecraft-vr](https://github.com/v1nx0/horizon-vivecraft-vr) **v0.5.1**, **Virtual Desktop OpenXR (`VDXR`, zero SteamVR)**, **Visor Mode**, and **ImmersiveMC**.

> **Where am I?**
> Out of the entire Horizon + Vivecraft VR codebase, **only 13 files** (`+1,332 / -135` lines) are customized on top of stock `v1nx0/horizon-vivecraft-vr` v0.5.1.
> Stages 1–5 are **complete and deployed** (`144.0 FPS` VR menus, `13/13 vr_immersive`, `34/34 vr_visor`).
> **Stage 6 (in progress):** Role 1's first optimization pass (`8170f1bd8d`, root `8282b31`) gives VR eyes the window camera's occlusion reach + per-eye facing-quad culling and stops building unused desktop draw lists in active VR. New binary is built (`target\fast\horizon-client.exe`, `159,197,184` bytes, SHA-256 `B49F2C26…26F585`); deploy once the currently running old build is closed, then capture live `.hzperf` (`HORIZON_SPIKES=12` + `/profiler start gpu` or `horizon-ctl profile start --gpu=detail --timeline`) + `horizon-perf` for the 200 Hz / 5.00 ms budget (reference: `C:\Users\Administrator\Documents\REA ADB\VD-200Hz-Notes.md`).

---

## Documentation

- **[`AGENTS.md`](AGENTS.md)** — Workspace map, strict role file-ownership matrix, and mandatory build/deploy/commit protocol for Antigravity agents.
- **[`docs/PROJECT_STAGE_AND_DIFF_AUDIT.md`](docs/PROJECT_STAGE_AND_DIFF_AUDIT.md)** — Full 13-file diff audit, stage scorecard, Quest 3 button map, and 33-mod / 18-shader inventory.
- **[`docs/AGENT_HISTORY_AND_ROLE_TEMPLATES.md`](docs/AGENT_HISTORY_AND_ROLE_TEMPLATES.md)** — What every past Antigravity agent did + 5 ready-to-paste Role Prompts for new agents.
- **[`IMMERSIVEMC_CHANGES_ARCHIVE.md`](IMMERSIVEMC_CHANGES_ARCHIVE.md)** — Archive of rolled-back experimental 3×3×3 ImmersiveMC passes kept for reference.

---

## Commit Timeline (Every Agent Commitment)

| Root | `horizon-vr-src` | Date (UTC+4) | Agent / Source | Summary |
| :---: | :---: | --- | --- | --- |
| 1 | `c8f9f1fc0a` (`vivecraft-v0.5.1-base`) | 2026-12-25 | PrismA4M (`e3ff8100`) + stock Vivecraft | PrismA4M 26.3 patch + flat launcher + unmodified Vivecraft v0.5.1 (`253 files, +45,194 / -399`) |
| 2 | — | 2026-12-25 | Mods & Shaders (`657ed44e`) | Direct Virtual Desktop OpenXR launcher (`Play-Horizon.cmd`), Visor/ImmersiveMC/Graphics/33-mod config |
| 3 | `192c466034` | 2026-12-25 | Mods & Shaders (`657ed44e`) | Same-frame `xrEndFrame`, skip desktop world pass, inline WGSL `EyeFxaa` 3.11, `<15°` smooth-turn lerp |
| 4 | `1528cefe2f` | 2026-12-25 | Keybinds & Controls (`0aeb2013`) | Immediate `Y` inventory close (`pad_back`), Game↔Menu button guard, Quest 3 `visor/controls/*.json` |
| 5 | — | 2026-12-26 | Optimization (`ac400fb1`) | Archived rolled-back experimental 3×3×3 ImmersiveMC passes (`IMMERSIVEMC_CHANGES_ARCHIVE.md`) |
| 6 | `e884184291` | 2026-12-26 | Optimization (`ac400fb1`) | Orient 3D backpack slots, hitboxes, laser raycasts & F3+B OBBs to `BagFrame` |
| 7 | `0b89bc612f` | 2026-12-26 | Keybinds & Controls (`0aeb2013`) | Chest `0→1→2→0` wrap cycling, bag `>` clearance, crafting hold-to-drag |
| 8 | `82e3ccd940` | 2026-12-26 | Optimization (`ac400fb1`) + Stutter diag (`b75f95d6`) | **144 Hz VR menus** (`60 → 144 FPS`, GPU `0.740 → 0.090 ms`), 3D wall & laser rays, fixed panorama roll, reticle |
| 9 | `dae0fab62f` (`quest3-vr-current`) | 2026-12-26 | Keybinds & Controls (`0aeb2013`) | Two-handed left-hand trigger/laser ImmersiveMC + left-`X` close / anti-double-window hook |
| 10 | — | 2026-12-27 | Repo Setup (`fca8f557`) | `README.md`, `AGENTS.md`, stage audit, agent role templates & `scripts/sync-overlay.ps1` |
| 11 | `8170f1bd8d` (`quest3-vr-current`) | 2026-12-27 | Role 1 — VR Engine/Rendering (root `8282b31`) | VR eyes: window camera's occlusion reach + per-eye facing-quad culling (`view_sections`); skip unused desktop draw-list build & translucent sorting in active VR (`skip_desktop_world`) |

---

## Quick Commands

```powershell
# Launch VR (Quest 3 + Virtual Desktop OpenXR, zero SteamVR)
.\Play-Horizon.cmd

# Launch flat desktop Horizon 26.3
.\Play-Horizon-Flat.cmd

# See exact delta vs stock v1nx0/horizon-vivecraft-vr v0.5.1
git -C .\horizon-vr-src diff --stat vivecraft-v0.5.1-base..quest3-vr-current

# Sync horizon-vr-src into overlay/ and patches/ after committing on quest3-vr
powershell -ExecutionPolicy Bypass -File .\scripts\sync-overlay.ps1
```

---

## Repository Layout

- `overlay/crates/horizon-vr/` — OpenXR runtime + inline `EyeFxaa` + 3D menu room.
- `overlay/horizon-client-vr/vr/` — Game VR modules (Vivecraft, Visor, ImmersiveMC).
- `patches/horizon-hooks.patch` — Complete diff against upstream Horizon `6d765e0ea3`.
- `patches/custom-over-vivecraft-v0.5.1.patch` — Exact 13-file delta over stock `v1nx0/horizon-vivecraft-vr` v0.5.1.
- `patches/prism-a4m-prepare.patch` — 20-line PrismA4M 26.3 launcher/prepare lookup patch in `horizon/`.
- `config/visor/` & `game/` — Tracked VR, Visor, ImmersiveMC, graphics, and mod-enable config files (binaries, caches, `.hmod`s, shaders, and saves are `.gitignore`d).
- `scripts/sync-overlay.ps1` — Mirrors `horizon-vr-src` → `overlay/` + `patches/`.

---

## Licenses

Follows upstream licenses: Horizon & Vivecraft & ImmersiveMC (**LGPL-3.0**) and Visor (**MPL-2.0**; see `overlay/` / `patches/` license notices).
