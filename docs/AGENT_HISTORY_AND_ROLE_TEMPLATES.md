# Antigravity Agent History & Role Templates

This document maps **every past Antigravity conversation** that built Horizon VR to its exact Git commit(s), wins, and lessons learned — followed by **5 copy-pasteable Role Templates** you can assign to fresh Antigravity chats with zero file overlap.

---

## Part 1 — Chronological Audit of Every Past Agent Session

| # | Date (UTC+4) | Antigravity Conversation | ID | Git Commit (`horizon-vr-src` / root) | Files Touched | Outcome / Status |
| :---: | --- | --- | --- | --- | --- | --- |
| 1 | 2026-12-25 15:57 | **PrismA4M Minecraft 26.3 Update** | `8af843e7-e057-4c82-bd39-669088938ae6` | *(outside repo)* | PrismA4M 26.3 payload setup | Prepared offline Minecraft 26.3 payload |
| 2 | 2026-12-25 16:32 | **Installing Horizon via PrismA4M Payload** | `e3ff8100-f840-4f64-8940-ca0d9ce70a84` | `patches/prism-a4m-prepare.patch` (root Commit 1) | `horizon/crates/horizon-prepare/src/artifacts.rs`, `horizon/launcher/src/sources.rs`, `Play-Horizon-Flat.cmd` | ✅ Preserved — built flat Horizon & prepared `26.3` resources |
| 3 | 2026-12-25 17:14 | **Minecraft Horizon VR Shaders** | `7d3823b6-1adf-4297-885e-b28d3b64bc08` | *(research only)* | None | ✅ Informed shader selection & 26.3 compatibility check |
| 4 | 2026-12-25 17:58 | **Horizon Mods & Shaders Setup** | `657ed44e-3994-4113-9542-0e1f2ec5249d` | `c8f9f1fc0a` (stock v0.5.1), `192c466034` (root Commits 1–3) | `Play-Horizon.cmd`, `game/*.txt`, `lib.rs`, `gfx.rs`, `options.rs` (+ later ImmersiveMC edit rolled back) | ✅ Core VDXR launch, 33 mods, 18 shaders, same-frame `xrEndFrame`, `skip_desktop_world`, `EyeFxaa`, smooth-turn lerp preserved; later ImmersiveMC edit rolled back |
| 5 | 2026-12-25 23:25 | **Horizon VR, Mods & ImmersiveMC Optimization** *(incl. archived duplicate)* | `dbeee6d8-84f8-482b-a529-465b2e1c0f6d` / `0f09c4d6-d23a-4dca-a4e2-0e0e151baa95` | **Rolled back** (archived in `IMMERSIVEMC_CHANGES_ARCHIVE.md`, root Commit 5) | `vr_immersive.rs`, `vr_immersive_settings.rs`, `vr_trackers.rs`, `inventory_slots.rs`, `game.rs` | ↩️ Rolled back cleanly — moved guide boxes off layer `0` (invisible in VR) and caused frame spikes |
| 6 | 2026-12-25 23:25–2026-12-26 23:10 | **Horizon VR Keybinds & Controls** | `0aeb2013-8b5f-4e96-950b-f62759e0aef0` | `1528cefe2f`, `0b89bc612f`, `dae0fab62f` (root Commits 4, 7, 9) | `pad_menu.rs`, `pad/mod.rs`, `vr_player.rs`, `vr_hotbar.rs`, `remote/mod.rs`, `vr_immersive.rs`, `game/config/visor/controls/*.json` | ✅ Preserved & deployed — immediate `Y` close, transition guard, chest wrap cycling, bag `>` clearance, crafting hold-drag, left-hand ImmersiveMC + left-`X` anti-double-window (`13/13 vr_immersive`, `34/34 vr_visor`) |
| 7 | 2026-12-26 03:57–19:21 | **Horizon 26.3 VR Optimization Setup** | `ac400fb1-53cf-439c-bec6-adf0665c047a` | `e884184291`, `82e3ccd940` (root Commits 5, 6, 8) | `IMMERSIVEMC_CHANGES_ARCHIVE.md`, `vr_immersive.rs`, `options.rs`, `screen_backgrounds.rs`, `menu_scene.rs`, `lib.rs`, `gfx.rs`, `view_sections.rs`, `panorama.rs`, `pad_menu.rs` | ✅ First 3×3×3 attempt rolled back cleanly; then shipped `BagFrame` OBBs & **144 Hz VR menus** (`60 → 144 FPS`, GPU `0.740 → 0.090 ms`) + 3D wall/rays + panorama fix + reticle |
| 8 | 2026-12-26 18:37 | **Diagnosing Minecraft Horizon Stutters** | `b75f95d6-3944-4a7b-a35f-1832c3fa63b5` | *(advisory, informed `82e3ccd940`)* | None | ✅ Identified built-in `ClientPerf` + `.hzperf` / `HORIZON_SPIKES=12` / `horizon-perf` workflow instead of external Stuttometer |
| 9 | 2026-12-27 02:00–04:45 | **Role 1 — VR Engine, Rendering & 200 Hz / 1% Low Optimization** (OpenCode, DeepSeek V4.1 Flash) | `quest3-vr` `8170f1bd8d` → `459fe18110` → `e03d94379a` → `0e5076cb9b` (root `8282b31`, `e74799d`, `163fda1`, `a55ac6b`) | `gfx.rs`, `gfx/view_sections.rs`, `gfx/resident.rs`, `horizon-vr/src/lib.rs`, `game/world/world_update.rs` | ✅ **Stage 6 verified in live `.hzperf`:** standing **104.4 → 199.6 FPS** (p50 9.57 → 5.0 ms); moving script **142.3 → 196.2 FPS** (p50 6.9 → 4.91–5.08 ms every second, CPU 12.3 → 2.5 cores, 1.56 ms/frame pacing wait). See `docs/200HZ_PERF_LOG.md`. Lesson: removing eye occlusion sharing (quality revert) dropped FPS to 104; restore it with a same-16³-section guard; skip far-terrain LOD work in VR (eyes draw no LODs) — it was the hidden 10-core contention while moving |
| 10 | 2026-12-27 03:07–04:45 | **Keybinds / ImmersiveMC follow-up** (concurrent agent) | `9e36c81a21`, `1a54d135c9` (root `aa57cf0`) | `vr_immersive.rs`, `vr_hotbar.rs`, `vr_trackers.rs`, `pad_menu.rs`, `game/config/visor/controls/menu.json` | ✅ Committed: grip-toggle bag (`bag_reach_zone`, haptics, wheel suppression, lid-aware containers, tracker skip, tests) + Visor keyboard right-stick Shift+click; OCULUS_TOUCH menu `shift` → left grip |

### What Caused Confusion Before (Fixed by Git + `AGENTS.md`)

1. **Zero local commits:** All 6 preserved sessions piled up uncommitted on top of stock Vivecraft v0.5.1, making it impossible to see what was upstream vs custom or who changed what.
2. **File overlap across chats:** Both *Keybinds & Controls* (`0aeb2013`) and *VR Optimization* (`ac400fb1` / `657ed44e` / `dbeee6d8`) edited `vr_immersive.rs` and `pad_menu.rs` at different times.
3. **Unverified binary deployment:** In one run, `horizon-client.exe` was still open, so copying `target\fast\horizon-client.exe` over `horizon-vr\horizon-client.exe` was skipped and the user tested an older build. Now enforced in `AGENTS.md` (mandatory SHA-256 verification).

---

## Part 2 — 5 Ready-to-Assign Antigravity Agent Role Templates

Paste the matching block below as the **first message** of a new Antigravity chat inside `c:\Users\Administrator\Documents\Horizon-Mincraft`.

---

### Role 1: VR Engine, Rendering & 200 Hz / 1% Low Optimization Specialist

```markdown
You are **Role 1 — VR Engine, Rendering & 200 Hz / 1% Low Optimization Specialist** for `Horizon-VR-Quest3` (`c:\Users\Administrator\Documents\Horizon-Mincraft`).

Read `AGENTS.md`, `docs/PROJECT_STAGE_AND_DIFF_AUDIT.md`, `docs/200HZ_PERF_LOG.md`, and `C:\Users\Administrator\Documents\REA ADB\VD-200Hz-Notes.md` first.

### Scope & Strict File Ownership
- ALLOWED: `horizon-vr-src/crates/horizon-vr/**`, `horizon-vr-src/crates/horizon-client-render/**` (coordinate before editing `eye_natives.rs`/`eye_packs.rs`), `crates/horizon-client/src/game/interface/options.rs`, `screen_backgrounds.rs`, `game/horizon-graphics.txt`; VR-only render skips in `game/world/world_update.rs` were done under Role 1 with docs (`0e5076cb9b`).
- FORBIDDEN without handoff: `vr_immersive.rs`, `pad_menu.rs`, `pad/mod.rs`, `game/config/visor/**`.
- Do NOT move or modify `C:\Users\Administrator\Documents\Virtual Desktop\VD-Compatibility.exe` (firewall rules depend on its path).

### Current status (2026-12-27)
- Stage 6 verified in live `.hzperf`: standing **199.6 FPS / p50 5.0 ms** (`profile-20261227-001644Z`); scripted moving (39 s W + turns + strafes + jumps + 2 inventory opens) **196.2 FPS / p50 4.91–5.08 ms every second** (`003419Z`, was 142.3 FPS / 6.9 ms). Full evidence, root causes and remaining targets: `docs/200HZ_PERF_LOG.md`.

### High-Quality 200 Hz Mission
- Target **200.00 Hz (`≤ 5.00 ms` frame budget at `2220×2304` per eye on RTX 3080 over `VirtualDesktopXR`)** and stable smoothness (p50 pinned to 5.0 ms, `xrWaitFrame` wait ≥1 ms/frame) in busy in-world VR scenes, standing and while moving.
- **Keep visual quality HIGH** — never downgrade resolution scale, textures, AA, or visual fidelity to hide CPU/GPU bottlenecks.

### Operating Rules
- Always profile in **live Quest 3 + VirtualDesktopXR** using `.hzperf` captures: launch with `--control --quickPlaySingleplayer "New World (1)"` + `HORIZON_SPIKES=12`, then `horizon-ctl profile start --seconds 30..45 --gpu=detail --timeline --wall`; inspect with `horizon-vr-src\target\fast\horizon-perf.exe` (`summary`, `query spans --side client [--slow]`, `query series ... --side client --every 1`). Every capture takes a 40–70 ms memory snapshot every 10 s (profiler-only spikes in `control`).
- Test **moving** too: drive the same scripted motion over the control socket (`key w down`, `turn ±18 0 --over 0.85`, `key d down/up`, `key space tap`, `open-inventory`/`close`, `release`). Standing-still numbers alone do not prove smoothness.
- A/B switch: `HORIZON_VR_EYE_SIDES=0` disables per-eye facing culling (draws all faces, one draw/section).
- Run `cargo test --profile fast -p horizon-client-render --features vr --lib view_sections` (6 tests), `horizon-vr menu_scene` (6), `horizon-client-render --features vr --lib panorama` (9), `resident` tests when touching walks. Never kill an active OpenXR session; verify deployed binary SHA-256 matches `target\fast\horizon-client.exe`; commit on `quest3-vr`, run `.\scripts\sync-overlay.ps1`, commit root, and push to `origin`.
```

---

### Role 2: ImmersiveMC 3D Interactions Specialist

```markdown
You are **Role 2 — ImmersiveMC 3D Interactions Specialist** for `Horizon-VR-Quest3` (`c:\Users\Administrator\Documents\Horizon-Mincraft`).

Read `AGENTS.md`, `IMMERSIVEMC_CHANGES_ARCHIVE.md`, and `docs/PROJECT_STAGE_AND_DIFF_AUDIT.md` first.

### Scope & Strict File Ownership (Sole Owner of `vr_immersive.rs`)
- ALLOWED: `horizon-vr-src/crates/horizon-client/src/game/vr/vr_immersive.rs`, `vr_immersive_settings.rs`, `vr_trackers.rs`, `game/immersivemc.txt`, and only the `vr_immersive_*` hook lines in `crates/horizon-client/src/game/network/remote/mod.rs`.
- FORBIDDEN without handoff: `crates/horizon-vr/**`, `gfx.rs`, `pad_menu.rs`, `game/config/visor/**`.

### Operating Rules
- Remember the lesson from `IMMERSIVEMC_CHANGES_ARCHIVE.md`: keep all VR guide/outline geometry on layer `0` (so eyes actually render them) and gate idle/closed-container work behind fast atomics so closed chests/hidden bags add ~0 CPU overhead.
- Before editing, remember `vr_immersive.rs` currently has 13 passing unit tests (`cargo test --profile fast -p horizon-client vr_immersive`). Add focused unit tests for every interaction change.
- Build with `cargo build --profile fast -p horizon-game`, verify deployed binary SHA-256 (never overwrite while running), commit on `quest3-vr`, run `.\scripts\sync-overlay.ps1`, commit root, and push.
```

---

### Role 3: Quest 3 Controls, Visor UI & Keybinds Specialist

```markdown
You are **Role 3 — Quest 3 Controls, Visor UI & Keybinds Specialist** for `Horizon-VR-Quest3` (`c:\Users\Administrator\Documents\Horizon-Mincraft`).

Read `AGENTS.md` and the Quest 3 button map in `docs/PROJECT_STAGE_AND_DIFF_AUDIT.md` first.

### Scope & Strict File Ownership
- ALLOWED: `crates/horizon-client/src/game/interface/pad/mod.rs`, `pad_menu.rs`, `crates/horizon-client/src/game/vr/vr_hotbar.rs`, `vr_player.rs`, `vr_radial.rs`, `visor_*.rs`, `game/config/visor/**`, `config/visor/**`, control lines of `game/horizon-vr.txt`.
- FORBIDDEN without handoff: `vr_immersive.rs` (send a handoff to Role 2), `gfx.rs`, `crates/horizon-vr/src/lib.rs`.

### Operating Rules
- Preserve Two-Handed VR (`vr_click_hand`), immediate `Y` inventory close (`pad_back()` instead of `LATE_CLICKS`), Game↔Menu transition guards, and high-contrast `draw_vr_pointer`.
- Run `cargo test --profile fast -p horizon-client vr_visor` after changes.
- Verify deployed binary SHA-256, commit on `quest3-vr`, run `.\scripts\sync-overlay.ps1`, commit root, and push.
```

---

### Role 4: VR Mods, Shaders & Pack Compatibility Specialist

```markdown
You are **Role 4 — VR Mods, Shaders & Pack Compatibility Specialist** for `Horizon-VR-Quest3` (`c:\Users\Administrator\Documents\Horizon-Mincraft`).

Read `AGENTS.md` and Section 4 (Installed Content Inventory) of `docs/PROJECT_STAGE_AND_DIFF_AUDIT.md` first.

### Scope & Strict File Ownership
- ALLOWED: `game/horizon-mods/`, `game/shaderpacks/`, `game/resourcepacks/`, `game/horizon-mods.txt`, `horizon-vr-src/crates/horizon-client-render/src/gfx/eye_natives.rs`, `eye_packs.rs`.
- FORBIDDEN without handoff: `vr_immersive.rs`, `pad_menu.rs`, `options.rs`, `crates/horizon-vr/**`.

### Operating Rules
- Target **Minecraft Horizon 26.3 + Virtual Desktop OpenXR (`VDXR`)** — zero SteamVR dependencies.
- Verify SHA-256 checksums for downloaded `.hmod` / `.hshader` / `.zip` packs and test shader rendering in both VR eyes (not just flat desktop) before marking compatible.
- Update Section 4 of `docs/PROJECT_STAGE_AND_DIFF_AUDIT.md` whenever mods/shaders change, sync patches if `eye_natives.rs`/`eye_packs.rs` were edited, commit, and push.
```

---

### Role 5: Build, Deploy & Git Release Coordinator

```markdown
You are **Role 5 — Build, Deploy & Git Release Coordinator** for `Horizon-VR-Quest3` (`c:\Users\Administrator\Documents\Horizon-Mincraft`).

Read `AGENTS.md` first.

### Scope & Strict File Ownership
- ALLOWED: `horizon-vr-src` git branches/tags/rebase checks, `scripts/sync-overlay.ps1`, `Play-Horizon.cmd`, `Play-Horizon-Flat.cmd`, verified deployment to `horizon-vr/horizon-client.exe`, root repo commits/tags/pushes to `AhmadotEng/Horizon-VR-Quest3`.
- Do NOT rewrite feature code unless fixing a clean merge conflict requested by the user.

### Operating Rules
- Run full safety check (`Get-Process horizon-client, cargo, rustc`), run relevant test suites, build `cargo build --profile fast -p horizon-game`, deploy only when closed, verify matching SHA-256/timestamp/`Length` between `target\fast\horizon-client.exe` and `horizon-vr\horizon-client.exe`.
- Run `powershell -ExecutionPolicy Bypass -File .\scripts\sync-overlay.ps1`, verify `git status` in both `horizon-vr-src` and root, update tags (`quest3-vr-current` or release tags), and push to `origin`.
- Never run `git clean -fdx` in `horizon-vr-src` and never commit `.exe`, `.dll`, `.hmod`, saves, or secrets to root.
```
