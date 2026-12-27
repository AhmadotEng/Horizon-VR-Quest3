# Horizon VR — Stage 6: 200 Hz High-Quality Performance Log

Last updated: **2026-12-27** · `horizon-vr-src` `quest3-vr` @ `1a54d135c9` (tag `quest3-vr-current`) · root repo @ `aa57cf0`

Target: **200.00 Hz (≤ 5.00 ms/frame)** at high visual quality on **RTX 3080 + Quest 3 + Virtual Desktop 200 Hz (VDXR)**, at 2220×2304 per eye, render distance 32, no shader pack (`pickedShaderPack:`), 33 `.hmod` mods enabled.
Reference hardware/runtime notes: `C:\Users\Administrator\Documents\REA ADB\VD-200Hz-Notes.md`.

---

## 1. Result (in-world, same save "New World (1)")

| Test | Before | After |
| --- | --- | --- |
| Standing still, in-world (`234546Z` → `001644Z`) | **104.4 FPS**, p50 9.57 ms, CPU-bound | **199.6 FPS**, **p50 5.0 ms**, runtime-paced (waits 1.98 ms/frame in `xrWaitFrame`) |
| Moving: 39 s continuous motion within a 45 s capture (`002042Z` → `003419Z`) | **142.3 FPS**, p50 6.9 ms, p95 9.6–11.2 ms, 12.3 CPU cores | **196.2 FPS**, **p50 4.91–5.08 ms every second**, 2.5 CPU cores, 1.56 ms/frame pacing wait |

Moving test script (`horizon-ctl` over the control socket, used for both captures, flying/walking in creative):
held `w` 39 s; `turn ±18 0 --over 0.85` alternating every 4 turns (continuous full-circle sweeps); `key d down/up` strafes; `key space tap` jumps; `open-inventory` + `close` twice. The same script was replayed after each build; the player flies hundreds of blocks and streams chunks the whole time.

Residual after the fix: per-second FPS 186–200; the dips to ~186–192 line up with the **capture-only** 10 s memory snapshots (45–69 ms spikes in `control` at 0/10/20/30/40 s, from `poll_memory_snapshot`). Non-profiler slow frames are chunk-mesh upload frames while streaming (`upload_queue` ~1.0 ms on slow frames; rare frame max 13–17 ms/s).

---

## 2. How to capture (reproducible)

The launcher `Play-Horizon.cmd` does not pass `--control`; for measurements launch with the control socket (keep everything else identical to the launcher):

```powershell
$env:XR_RUNTIME_JSON = 'C:\Program Files\Virtual Desktop Streamer\OpenXR\virtualdesktop-openxr.json'
$env:HORIZON_VR = '1'
$env:HORIZON_SPIKES = '12'
cmd /c 'start "" /D "C:\Users\Administrator\Documents\Horizon-Mincraft\game" "C:\Users\Administrator\Documents\Horizon-Mincraft\horizon-vr\horizon-client.exe" --resources "C:\Users\Administrator\Documents\Horizon-Mincraft\horizon\.local\horizon-client\26.3" --game-dir "C:\Users\Administrator\Documents\Horizon-Mincraft\game" --home "C:\Users\Administrator\Documents\Horizon-Mincraft\home" --name AhmadID --control --quickPlaySingleplayer "New World (1)"'
```

`horizon-ctl` used: `C:\Users\Administrator\Documents\Horizon-Mincraft\horizon\target\fast\horizon-ctl.exe` (default socket `%TEMP%\horizon-control.json`).

```powershell
$ctl = '...\horizon-ctl.exe'
& $ctl profile start --seconds 45 --gpu=detail --timeline --wall   # writes home\reports\profile-*.hzperf
& $ctl release; & $ctl key w down
# ... scripted movement (see §1): turn --over 0.85, key d, key space tap, open-inventory/close
& $ctl release
```

Inspect with `horizon-vr-src\target\fast\horizon-perf.exe`:

```powershell
horizon-perf summary <file> --dir home\reports
horizon-perf query spans --side client --dir home\reports
horizon-perf query spans --slow --side client --dir home\reports
horizon-perf query series h:frame_ms_p50 h:frame_ms_p95 h:frame_ms_p99 h:fps s:renderer s:prepare s:update_world --side client --every 1 --dir home\reports
```

Note: any active capture takes a memory snapshot every 10 s on the render thread (`control` span, 40–70 ms) and samples on the wall clock with `--wall`; those spikes are profiler overhead, not gameplay.

---

## 3. Captures (all under `home\reports\`, `.hzperf` git-ignored)

| File | When | Scene / build | FPS avg | p50 | p95 (worst-sec) | Notes |
| --- | --- | --- | ---: | ---: | ---: | --- |
| `profile-20261226-150425Z` | Dec 26 19:04 | VR menu, first 144 Hz pass | 60 | 16.7 ms | — | baseline before Stage 4 |
| `profile-20261226-151330Z` | Dec 26 19:13 | VR menu | — | — | — | intermediate |
| `profile-20261226-152820Z` | Dec 26 19:28 | VR menu, Stage 4 final | 144.0 | 6.9 ms | 7.3 ms | GPU frame 0.09 ms, menu blur 0.000 ms |
| `profile-20261226-234546Z` | Dec 27 03:46 | in-world still, `459fe18110` (eye occlusion removed) | **104.4** | **9.57 ms** | 15.0 ms | renderer 7.15 ms (walk 1.06, draws 1.35, encode 1.63), 5.0 cores |
| `profile-20261227-000306Z` | Dec 27 04:03 | in-world still, `FF26` (page-grouped draws, same-section eye occlusion, main-walk skip) | **185.1** | **5.4 ms** | 9.8 ms | renderer 2.79 ms, `update_world` (far LOD) 0.40 ms, 8.4 cores |
| `profile-20261227-001644Z` | Dec 27 04:17 | in-world still, `2BC7` (unsorted eye-view walk, translucent-only sort) | **199.6** | **5.0 ms** | 6.5 ms | renderer 1.85 ms, waits 1.98 ms/frame in `xrWaitFrame`, 1.7 cores |
| `profile-20261227-002042Z` | Dec 27 04:21 | **moving script**, `2BC7` | **142.3** | **6.9 ms** | 11.7 ms | `update_world` 1.12 ms (`lod_upload` 0.55, `lod_update` 0.33), 12.3 cores |
| `profile-20261227-003419Z` | Dec 27 04:35 | **moving script**, `2DA0` (LOD skip for VR + cached PanelBlit) | **196.2** | **4.91–5.08 ms** | 8.5 ms | `update_world` 0.08 ms, renderer 2.31 ms, 2.5 cores, waits 1.56 ms/frame |

---

## 4. Root causes & fixes (commit by commit)

1. **`8170f1bd8d` — occlusion reach + per-eye facing culling for VR eyes; skip desktop draw lists** (root `8282b31`)
   - VR eyes reused the window camera's occlusion graph (`Occlusion::contains`) and `Sections::push_draws` culled solid-quad buckets facing away from each eye (`facing_runs_from`, was `every(Quads::All)`).
   - Active VR (`skip_desktop_world`) stopped building the unused main-camera solid/LOD/translucent draw lists and their translucent sort loop.
2. **`459fe18110` — quality revert of shared occlusion for eyes** (root `e74799d`)
   - Sharing the camera-section occlusion graph caused visible pop-in when the eye left the camera's 16³ section (crouch / room-scale / flight). Removed for evaluation → this is what dropped the game to **104 FPS**: with no occlusion culling both eyes listed and drew every section in their frustum.
3. **`e03d94379a` — page-grouped eye draws, skip main walk, unsorted eye walk** (root `163fda1`)
   - `Sections::push_draws` now stable-sorts each eye's solid draws **by arena page** (opaque draws need no view order): `SectionLists`/`Flat::draw` merge thousands of per-section draws into a few dozen calls → `encode` 1.63 → 0.23 ms, `r_nearby` 1.35 → 0.34 ms, `r_passes` 0.60 → 0.10 ms.
   - In active VR the window camera's visibility walk and far-LOD tile walk are skipped entirely (`gfx.rs`); flat-draw gate counts the views' sections.
   - Eye sections are walked **unsorted** (`Resident::visible_unsorted`); `push_draws` sorts only the few translucent sections farthest-first. `world view visibility` 1.06 → 0.29 ms.
   - Eye occlusion reach restored with a **same-section guard**: the graph reach is used only while the eye and the window camera are in the same 16³ section (`same_section`), otherwise every section in the frustum is listed (no viewpoint mismatch → no holes).
4. **`0e5076cb9b` — skip far-terrain LOD work for VR eyes; cache depth-overlay resources** (root `a55ac6b`)
   - Far-terrain LOD tiles are drawn only by the desktop world pass, which VR skips (`panel_clear_wanted()`); `world_update.rs` now skips `prepare_lod`, LOD `observe`, `lod.update`, `queue_lods` and `upload_lods` while VR owns the world. Moving capture: `update_world` 1.12 → 0.08 ms and process CPU 12.3 → 2.5 cores (LOD workers were the hidden contention).
   - `horizon-vr`: `PanelBlit::draw_cached` reuses per-slot uniform buffers, bind groups and texture views for depth overlays (was creating ~8 buffers/bind groups/views every frame); invalidated when the window/eye textures are replaced.
   - A/B switch for eye facing culling: `HORIZON_VR_EYE_SIDES=0` draws every face per section (default on).
5. **`9e36c81a21` — ImmersiveMC bag grip toggle** (other agent, committed)
   - `vr_immersive.rs` / `vr_hotbar.rs` / `vr_trackers.rs`: `bag_reach_zone` behind-back/over-shoulder reach, rising-edge **grip** toggle (`requireTriggerForBagOpen`), entry haptics, `bag_grip_held` suppressing the hotbar wheel, lid-aware containers (chests/barrels open by lid, not trigger-in-block), backpack tracker skip while ImmersiveMC owns the bag hand, tests.
6. **`1a54d135c9` — Visor keyboard Shift+click** (other agent, committed; root config in `aa57cf0`)
   - `pad_menu.rs`: holding right-stick click while clicking on the Visor keyboard applies `ShiftLeft` to the pointer click.
   - `game/config/visor/controls/menu.json`: OCULUS_TOUCH `shift` action moved from `button.thumbstick.right` to `button.grip.left`.

---

## 5. Remaining bottlenecks / next targets (from the last moving capture)

| Span (render thread) | ms/frame moving | ms/frame still | Notes |
| --- | ---: | ---: | --- |
| `r_cameras` (walk 0.35–0.40 + origins) | 0.49 | 0.41 | walking both eyes separately each frame, fade-in hash lookups in origins |
| `r_nearby` (`push_draws`) | 0.46 | 0.34 | facing runs per section; page sort |
| `renderer` self (`end_frame`, mirror, present) | ~0.45 | ~0.45 | `vr_end_frame` 0.22; `vr_mirror` 0.04 |
| `encode` (`encoder.finish`) | 0.30 | 0.23 | |
| `prepare` (gameplay: entities 0.39, HUD 0.09, setup 0.11) | 0.86 CPU + 1.56 wait | 0.86 + 1.98 | HUD throttle upstream commits `d6314a6401`/`1f9fa69efe` apply to `game.rs` |
| `update_world` uploads (`upload_queue` spikes ~1 ms on slow frames) | 0.08 avg | 0.06 | chunk mesh upload bursts while streaming |
| gameplay `entity_geometry` (mobs 0.21, objects 0.05) | 0.39 | 0.41 | upstream mob/entity GPU instancing commits exist |

Candidate next steps (in rough value order):
- Shared single column walk for both eyes' view lists (`Resident::visible_two_unsorted`) — both frusta differ only by ~6 cm; saves part of the 0.35–0.40 ms walk.
- Avoid per-section `section_uploaded` hash lookups in `origins` during fade-ins (store upload time on `SectionGpu`).
- Port upstream Horizon CPU commits (all exist in the local git object store since the base is upstream `6d765e0ea3`): `0c2cff4f46` SoA Resident walk + O(N) PageRuns, `cb2132352e` ColumnSlab/zero-alloc occlusion graph, `de36497ef8` per-frame allocation removal, `d6314a6401`+`1f9fa69efe` HUD rebuild throttle (120 Hz cap), `161576646b` skip mobs/block entities in cave-unreachable sections, `8ffaabcfb3` falling blocks as GPU instances, `784b2fc12c` skulls/heads on GPU, `5668c3792e` grazing terrain texture sharpness.
- Goal-4: far terrain (LOD) is not drawn by the VR eyes at all (desktop-pass only); if wanted in VR later, the eye views would need to draw LOD tiles (quality gap at RD 32 / LOD 128).
- MjKey fork's asymmetric stereo FOV (`fov_tangents`) and eye corner depth mask are ported-ready ideas in `MjKey/horizon-vivecraft-vr` (`crates/horizon-vr/src/lib.rs`, `gfx/world_views.rs`, `gfx/world_projection_asymmetric`, `render_views.rs`).
