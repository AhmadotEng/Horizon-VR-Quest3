# Horizon VR — Meta Quest 3 Overlay (`AhmadotEng/Horizon-VR-Quest3`)

Private version-controlled overlay, patches, configs, multi-agent commit history, and role playbook for **Minecraft Java Edition 26.3 in Rust** ([Horizon](https://github.com/horizon-rust/horizon)) with [horizon-vivecraft-vr](https://github.com/v1nx0/horizon-vivecraft-vr) **v0.5.1**, **Virtual Desktop OpenXR (`VDXR`, zero SteamVR)**, **Visor Mode**, and **ImmersiveMC**.

> **Where am I?**
> Out of the entire Horizon + Vivecraft VR codebase, **only 16 files** (`+1,844 / -204` lines) are customized on top of stock `v1nx0/horizon-vivecraft-vr` v0.5.1.
> Stages 1–5 are **complete and deployed** (`144.0 FPS` VR menus, `13/13 vr_immersive`, `34/34 vr_visor`).
> **Stage 6 — 200 Hz High-Quality VR: DONE in live `.hzperf` (moving + standing).** On Quest 3 + VirtualDesktopXR (200 Hz, RTX 3080, `2220×2304`/eye, RD 32):
> **standing 199.6 FPS / p50 5.0 ms** (`profile-20261227-001644Z`) and **moving 196.2 FPS / p50 4.91–5.08 ms every second** (`profile-20261227-003419Z`, was 142.3 FPS / 6.9 ms), with 2.5 CPU cores and 1.56 ms/frame idle wait in `xrWaitFrame`. Full log: **[`docs/200HZ_PERF_LOG.md`](docs/200HZ_PERF_LOG.md)**.
> Deployed binary: `horizon-vr\horizon-client.exe` `159,277,568` bytes, SHA-256 `2DA01C3A05EA622C0107594FD8D1DC118DE1A30B207015A6AFD0542292335B96` (built 04:33:46, includes all commits through `1a54d135c9`).

---

## Documentation

- **[`docs/200HZ_PERF_LOG.md`](docs/200HZ_PERF_LOG.md)** — Stage 6 performance log: every `.hzperf` capture, the moving test script, root causes, per-commit fixes, remaining bottlenecks & next targets.
- **[`AGENTS.md`](AGENTS.md)** — Workspace map, strict role file-ownership matrix, and mandatory build/deploy/commit protocol for Antigravity agents.
- **[`docs/PROJECT_STAGE_AND_DIFF_AUDIT.md`](docs/PROJECT_STAGE_AND_DIFF_AUDIT.md)** — Full 16-file diff audit, stage scorecard, Quest 3 button map, and 33-mod / 18-shader inventory.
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
| 9 | `dae0fab62f` | 2026-12-26 | Keybinds & Controls (`0aeb2013`) | Two-handed left-hand trigger/laser ImmersiveMC + left-`X` close / anti-double-window hook |
| 10 | — | 2026-12-27 | Repo Setup (`fca8f557`) | `README.md`, `AGENTS.md`, stage audit, agent role templates & `scripts/sync-overlay.ps1` |
| 11 | `8170f1bd8d` | 2026-12-27 | Role 1 — VR Engine/Rendering (root `8282b31`) | VR eyes: window camera's occlusion reach + per-eye facing-quad culling (`view_sections`); skip unused desktop draw-list build & translucent sorting in active VR (`skip_desktop_world`) |
| 12 | `459fe18110` | 2026-12-27 | Role 1 (root `e74799d`) | Stop sharing the window camera's occlusion reach with VR eyes (quality revert); per-eye facing culling kept |
| 13 | `e03d94379a` | 2026-12-27 | Role 1 (root `163fda1`) | Group eye solid draws by arena page (thousands of draws → dozens); skip main-camera + far-LOD walks in active VR; eye view walk unsorted, translucent-only sort; same-16³-section guarded eye occlusion |
| 14 | `0e5076cb9b` | 2026-12-27 | Role 1 (root `a55ac6b`) | Skip far-terrain LOD prepare/update/upload while VR eyes own the world (1.1 ms + ~10 worker cores); cache depth-overlay `PanelBlit` GPU resources; `HORIZON_VR_EYE_SIDES=0` A/B switch |
| 15 | `9e36c81a21` | 2026-12-27 | Keybinds / ImmersiveMC follow-up (root `aa57cf0`) | Grip-toggle bag with behind-back/over-shoulder reach zone, haptics, hotbar-wheel suppression, lid-aware containers, backpack tracker skip; tests |
| 16 | `1a54d135c9` (`quest3-vr-current`) | 2026-12-27 | Keybinds / ImmersiveMC follow-up (root `aa57cf0`) | Visor keyboard right-stick Shift+click modifier; OCULUS_TOUCH menu `shift` moved to left grip |
| 17 | — | 2026-12-27 | Role 1 docs (this commit) | `docs/200HZ_PERF_LOG.md` + README/audit/history refresh for the 200 Hz moving/standing results |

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
- `patches/custom-over-vivecraft-v0.5.1.patch` — Exact 16-file delta over stock `v1nx0/horizon-vivecraft-vr` v0.5.1.
- `patches/prism-a4m-prepare.patch` — 20-line PrismA4M 26.3 launcher/prepare lookup patch in `horizon/`.
- `config/visor/` & `game/` — Tracked VR, Visor, ImmersiveMC, graphics, and mod-enable config files (binaries, caches, `.hmod`s, shaders, and saves are `.gitignore`d).
- `scripts/sync-overlay.ps1` — Mirrors `horizon-vr-src` → `overlay/` + `patches/`.

---

## Licenses

Follows upstream licenses: Horizon & Vivecraft & ImmersiveMC (**LGPL-3.0**) and Visor (**MPL-2.0**; see `overlay/` / `patches/` license notices).
