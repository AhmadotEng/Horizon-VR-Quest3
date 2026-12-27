# Project Stage & Code-Distance Audit

Snapshot date: **2026-12-27** | Active branch: `quest3-vr` (`1a54d135c9`, tag `quest3-vr-current`) | Root sync `aa57cf0` (+ docs commit)

---

## 1. How Far You Changed From Original Code

Your project sits in **three clean layers**:

| Layer | Base / Tag | Scope | Summary |
| --- | --- | --- | --- |
| **Layer 0 — Upstream Horizon** | `horizon-rust/horizon` `6d765e0ea3` (`upstream-horizon-base`) | Full Rust Minecraft 26.3 engine (49,714 commits) | `bug(singleplayer): a saved world reopens at any render distance (#18334)` |
| **Layer 1 — Stock Vivecraft VR v0.5.1** | `v1nx0/horizon-vivecraft-vr` `25458e3` (`vivecraft-v0.5.1-base`, commit `c8f9f1fc0a`) | **253 files**, `+45,194 / -399` | Unmodified OpenXR runtime (`crates/horizon-vr/`), VR game modules (`game/vr/`), Visor assets, and `horizon-hooks.patch` |
| **Layer 2 — Your Custom Quest 3 Fork** | `vivecraft-v0.5.1-base..quest3-vr-current` (11 commits: `192c466034..1a54d135c9`) | **Only 16 files**, **`+1,844 / -204`** | VDXR frame pacing, inline WGSL FXAA, 144 Hz menu room + cursor reticle, Quest 3 Visor controls, BagFrame OBBs, wrap cycling, hold-to-drag crafting, two-handed ImmersiveMC, bag grip toggle + reach zone + wheel suppression + lid-aware containers, Visor keyboard Shift+click, left-`X` anti-double-window close, and the 200 Hz VR-eye rendering pass (page-grouped draws, same-section occlusion reach, facing-quad culling, unsorted eye walk, skipped desktop walk/lists, skipped far-terrain LOD work in VR, cached depth-overlay GPU resources) |

> **Key takeaway:** Out of the entire Horizon + Vivecraft VR codebase (~250+ VR files and thousands of engine files), **only 16 files** differ from stock `v1nx0/horizon-vivecraft-vr` v0.5.1 (`+1,844 / -204` lines total). Over half of the custom delta (`+758 / -101`) lives in a single file: `vr_immersive.rs`.

### Exact 16-File Diff Table (`vivecraft-v0.5.1-base..quest3-vr-current`)

| File | `+ / -` | Commit(s) | Owning Agent | What Changed |
| --- | :---: | --- | --- | --- |
| `crates/horizon-client/src/game/vr/vr_immersive.rs` | `+758 / -101` | `e884184291`, `0b89bc612f`, `dae0fab62f`, `9e36c81a21` | Optimization (`ac400fb1`), Keybinds (`0aeb2013`), Keybinds/ImmersiveMC follow-up | `BagFrame::basis()` / `Look::BagFlat` / `Slot.axes` OBBs; `next_chest_page` wrap `0→1→2→0`; bag `>` slot `730` offset; hold-to-drag crafting (`crafting_drag_bit` + `A` laser drag); `resolve_hand_slot`, auto-assign empty offhand hotbar slot, `can_pickup_hand_slot` button-40 `Input::Swap`, left-hand physical + laser hover & interaction, `double_chest_peer_pos`, `vr_close_open_immersive`, `is_vanilla_menu_block`; **bag reach zone (`bag_reach_zone`) behind-back/over-shoulder, grip rising-edge toggle (`bag_grip_held`), trigger gating (`requireTriggerForBagOpen`), entry haptics, lid-aware container open (chests/barrels by lid, not trigger-in-block), tests** |
| `crates/horizon-vr/src/lib.rs` | `+426 / -21` | `192c466034`, `82e3ccd940`, `0e5076cb9b` | Mods/Shaders (`657ed44e`), Optimization (`ac400fb1`), Role 1 | Same-frame `end_frame` (`xrEndFrame` right after `queue.submit`), `vr_active()`, `has_open_frame()`, `set_fxaa()`, WGSL `EyeFxaa` 3.11 pass on swapchain blit, `<15°` smooth-turn lerp, `menu_scene_active()`, 3D wall & laser ray dispatch in menu room; **`PanelBlit::draw_cached` per-slot uniform/bind-group/view cache for depth overlays (`invalidate()` when window/eye textures change)** |
| `crates/horizon-client-render/src/gfx.rs` | `+111 / -27` | `192c466034`, `82e3ccd940`, `8170f1bd8d`, `e03d94379a` | Mods/Shaders (`657ed44e`), Optimization (`ac400fb1`), Role 1 | `skip_desktop_world` when VR owns the headset (keeps classic `shaders/` `eye_packs` working), calls `horizon_vr::end_frame`, skips `draw_title_views` when `menu_scene_active()`, skips building the window camera's solid/LOD/translucent draw lists and translucent sort in `skip_desktop_world`, **skips the main-camera visibility walk and far-LOD tile walk in active VR, counts view sections for the flat-draw gate, `vr_end_frame`/`vr_mirror` spans** |
| `crates/horizon-client-render/src/gfx/view_sections.rs` | `+286 / -31` | `82e3ccd940`, `8170f1bd8d`, `e03d94379a`, `0e5076cb9b` | Optimization (`ac400fb1`), Role 1 | Skip pushing eye world views on title screen when Visor 3D menu room owns the eyes (`!horizon_vr::menu_scene_active()`); VR eyes list sections with the window camera's occlusion reach **only while in the same 16³ section (`same_section`)**, walked unsorted (`Resident::visible_unsorted`); per-eye facing-quad culling (`facing_runs_from`, `HORIZON_VR_EYE_SIDES=0` A/B switch); `Sections::push_draws` groups solid draws by arena page and orders only the translucent ones farthest-first (reused scratch); unit tests (6) |
| `crates/horizon-client-render/src/gfx/resident.rs` | `+31 / -2` | `e03d94379a` | Role 1 | `Resident::visible_unsorted` + `walk_inner(sort: bool)` so callers that order their own draws skip sorting every listed section |
| `crates/horizon-client-render/src/gfx/panorama.rs` | `+11 / -2` | `82e3ccd940` | Optimization (`ac400fb1`) | Fixed `eye_projection` rotation order (eliminated backwards head rotation) + unit test |
| `crates/horizon-vr/src/menu_scene.rs` | `+86 / -0` | `82e3ccd940` | Optimization (`ac400fb1`) | Grounded `menu_wall` backing slab/trim reaching floor (`y = 0`), `cursor_rays` 3D laser beams + grip handles, unit test `vr_menu_wall_and_cursor_rays` |
| `crates/horizon-client/src/game/world/world_update.rs` | `+14 / -4` | `0e5076cb9b` | Role 1 | Skip far-terrain LOD `prepare_lod`, remote `lod.observe`, `lod_update`, `queue_lods` and `lod_upload` while active VR owns the world (`panel_clear_wanted()`) — VR eyes draw no LOD tiles, and the LOD workers were consuming ~10 cores while moving |
| `crates/horizon-client/src/game/interface/pad_menu.rs` | `+55 / -4` | `1528cefe2f`, `82e3ccd940`, `1a54d135c9` | Keybinds (`0aeb2013`), Optimization (`ac400fb1`), Keybinds follow-up | Immediate `key.inventory` close (`pad_back()`) instead of queueing `LATE_CLICKS`; `draw_vr_pointer` high-contrast reticle drawn across all menus; **Visor keyboard: holding right-stick while clicking wraps the pointer click in `ShiftLeft` (`pad_with_modifier`)** |
| `crates/horizon-client/src/game/interface/pad/mod.rs` | `+23 / -7` | `1528cefe2f` | Keybinds (`0aeb2013`) | Game↔Menu transition button guard (`Start`/`South`/`East` bleed suppression) and raw per-hand `[offhand, main]` `visor_clicks` return from `vr_pad` |
| `crates/horizon-client/src/game/vr/vr_hotbar.rs` | `+23 / -2` | `dae0fab62f`, `9e36c81a21` | Keybinds (`0aeb2013`), follow-up | `vr_set_offhand_slot` helper for Two-Handed left-hand slot auto-assignment; **`vr_bag_takes_grip` suppresses the hotbar wheel while a hand toggles/opens the ImmersiveMC bag** |
| `crates/horizon-client/src/game/interface/options.rs` | `+4 / -3` | `192c466034`, `82e3ccd940` | Mods/Shaders (`657ed44e`), Optimization (`ac400fb1`) | Disable desktop VSync in active VR (`!vr_active()`), sync `horizon_vr::set_fxaa`, bypass desktop `limit_frame()` cap in active VR |
| `crates/horizon-client/src/game/interface/screen_backgrounds.rs` | `+4 / -0` | `82e3ccd940` | Optimization (`ac400fb1`) | Skip expensive full-screen `menu_blur` pass during active VR |
| `crates/horizon-client/src/game/network/remote/mod.rs` | `+3 / -0` | `dae0fab62f` | Keybinds (`0aeb2013`) | Offhand use hook calling `self.vr_immersive_offhand_use_hook()` for left-`X` close / anti-double-window |
| `crates/horizon-client/src/game/vr/vr_player.rs` | `+2 / -0` | `1528cefe2f` | Keybinds (`0aeb2013`) | 2 extra assertions in `vr_visor_two_handed_click_keeps_active_hand_until_new_press` |
| `crates/horizon-client/src/game/vr/vr_trackers.rs` | `+7 / -0` | `9e36c81a21` | Keybinds/ImmersiveMC follow-up | Backpack tracker skips the hand ImmersiveMC uses for the bag (`im_bag_hand`) |

*(Plus outside `horizon-vr-src`: a 20-line PrismA4M 26.3 lookup patch in `horizon/`, saved at `patches/prism-a4m-prepare.patch`; and `game/config/visor/controls/menu.json` OCULUS_TOUCH `shift` moved from `button.thumbstick.right` to `button.grip.left`.)*

---

## 2. Current Project Stage Scorecard

| Stage | Status | Details / Evidence |
| --- | :---: | --- |
| **Stage 1 — Horizon 26.3 Offline Payload & Resource Prep** | ✅ Complete | `horizon/.local/horizon-client/26.3` built via PrismA4M 26.3 patch (`patches/prism-a4m-prepare.patch`) |
| **Stage 2 — Direct Virtual Desktop OpenXR (`VDXR`) & Modpack** | ✅ Complete | `Play-Horizon.cmd` pins `virtualdesktop-openxr.json` (zero SteamVR); 33 `.hmod` mods, 18 shaderpacks, 2 resourcepacks installed |
| **Stage 3 — Core 144 Hz VR Frame Pacing & Anti-Aliasing** | ✅ Complete | Same-frame `xrEndFrame`, `skip_desktop_world`, inline WGSL `EyeFxaa` 3.11, `<15°` smooth-turn lerp, VSync decoupled |
| **Stage 4 — VR Main Menu Room 144 Hz & Cursor Visibility** | ✅ Complete & Verified | Live Quest 3 `.hzperf` (`profile-20261226-151330Z` → `profile-20261226-152820Z`): **60.0 → 144.0 FPS**, frame p50 **16.7 → 6.95 ms**, GPU frame **0.740 → 0.090 ms (−87.8%)**, `g:Menu blur` **0.204 → 0.000 ms**, 3D wall/rays & reticle visible |
| **Stage 5 — Quest 3 Visor Controls & Two-Handed ImmersiveMC** | ✅ Complete (Tests Pass, Deployed) | `13/13 vr_immersive` and `34/34 vr_visor` passing; plus follow-up `9e36c81a21` bag grip toggle/reach-zone/lid-aware containers and `1a54d135c9` Visor keyboard Shift+click (`menu.json` Shift → left grip) |
| **Optional/Deferred — 3×3×3 All-Layers-At-Once Chest & Bag** | ⏸️ Rolled Back | Archived cleanly in `IMMERSIVEMC_CHANGES_ARCHIVE.md`; current code uses low-overhead paged 9-slot view with wrap cycling |
| **Stage 6 — 200 Hz High-Quality VR Optimization (1% Low & Latency)** | ✅ Complete & Verified in live `.hzperf` | **Standing** (`profile-20261227-001644Z`): **199.6 FPS avg, p50 5.0 ms**, p95 6.5 ms, runtime-paced (waits 1.98 ms/frame in `xrWaitFrame`), 1.7 CPU cores. **Moving** (39 s of continuous W + turns + strafes + jumps + 2 inventory opens; `003419Z`): **196.2 FPS avg, p50 4.91–5.08 ms every second** (was 142.3 FPS / 6.9 ms at `002042Z`), 2.5 cores (was 12.3), 1.56 ms/frame pacing wait. Baseline before fixes (`234546Z`): 104.4 FPS / 9.57 ms. Commits: `8170f1bd8d`, `459fe18110`, `e03d94379a`, `0e5076cb9b`. Full evidence: [`200HZ_PERF_LOG.md`](200HZ_PERF_LOG.md). |

### 2.1 200 Hz High-Quality VR: Verified Baseline & Results

Verified hardware & runtime baseline from `C:\Users\Administrator\Documents\REA ADB\VD-200Hz-Notes.md` (captured 2026-12-26 23:15–23:16 while running Beat Saber over Virtual Desktop on this PC):

| Layer | Verified 200 Hz Snapshot / Setting |
| --- | --- |
| **Quest 3 Panel (`SurfaceFlinger`)** | `activeMode=200.00 Hz` (`debug.oculus.refreshRate=200`) |
| **Quest VD Renderer (`VrApi`)** | `FPS=200/200`, `Stale=0`, GPU `~0.4 ms`, `46 °C` |
| **Virtual Desktop Config** | `VirtualDesktop.Quest` 1.34.22.0 (`DesktopFramerate: 200`, `VRFramerate: 200`), QGO `refreshRate=200`, `texture 1680x1760`, `cpuLevel 7`, `gpuLevel 6`, `frLevel 0` |
| **PC Runtime & Launcher** | `VirtualDesktopXR (Bundled)` (`virtualdesktop-openxr.json`), RTX 3080, `2112×2304` recommended per-eye, H.264+ (`BoostGamePriority` on). **Do not move `C:\Users\Administrator\Documents\Virtual Desktop\VD-Compatibility.exe`** without updating firewall rules. |
| **PC Reference (Beat Saber, PresentMon 8 s)** | **198.8 fps avg**, median `5.0 ms`, p95 `5.7 ms`, p99 `6.2 ms`, max `10.3 ms` |

**Role 1 (Optimization Agent) Mission for Horizon VR:**
- **Keep visual quality HIGH:** Do **not** cheat by lowering render scale, muddying textures, disabling AA, or degrading visual fidelity to hit framerate.
- **Target:** **200 Hz (`≤ 5.00 ms` frame time)** and **10× improvement in 1% low FPS & motion-to-photon latency** in busy in-world VR scenes.
- **Mandatory Data-Driven Profiling Loop:**
  1. Capture `.hzperf` in live Quest 3 + `VirtualDesktopXR` with `HORIZON_SPIKES=12` + `/profiler start gpu` (in-game) **or** `horizon-ctl profile start --gpu=detail --timeline`, over ≥10 s in the same scene.
  2. Inspect bottlenecks with `horizon-perf` (`horizon\target\fast\horizon-perf.exe`) before changing code, and diff before/after captures identically.
  3. Cross-check headset & PC pacing when needed via ADB (`dumpsys SurfaceFlinger | grep activeMode=`, `logcat -d | grep VrApi | grep 'FPS=' | tail -5`) and `PresentMon-2.6.1-x64.exe` (revert backup at `C:\Users\Administrator\Documents\VD-Backup-20261226-200hz\`).

**Stage 6 outcome (2026-12-27, live Quest 3 + VirtualDesktopXR 200 Hz, RTX 3080, 2220×2304/eye, RD 32, same save "New World (1)"):**

| Capture (`home\reports\`) | Test | FPS avg | frame p50 | Notes |
| --- | --- | ---: | ---: | --- |
| `profile-20261226-234546Z` | standing, pre-fix (`459fe18110`) | 104.4 | 9.57 ms | CPU-bound render thread (renderer 7.15 ms: walk 1.06, draws 1.35, encode 1.63) |
| `profile-20261227-000306Z` | standing, page-grouped draws + guarded eye occlusion | 185.1 | 5.4 ms | renderer 2.79 ms, far-LOD `update_world` 0.40 ms, 8.4 cores |
| `profile-20261227-001644Z` | standing, unsorted eye walk | **199.6** | **5.0 ms** | runtime-paced, waits 1.98 ms/frame in `xrWaitFrame` |
| `profile-20261227-002042Z` | **moving script** (39 s W + turns + strafes + jumps + 2 inventory opens) | 142.3 | 6.9 ms | far-LOD pipeline 1.12 ms/frame + 12.3 cores contention |
| `profile-20261227-003419Z` | **moving script**, far-LOD skipped in VR + cached PanelBlit | **196.2** | **4.91–5.08 ms every second** | 2.5 cores, waits 1.56 ms/frame; per-second FPS 186–200 (dips only at capture memory-snapshot marks) |

Full per-commit breakdown, moving test script and remaining targets: [`200HZ_PERF_LOG.md`](200HZ_PERF_LOG.md).

---

## 3. Complete Quest 3 Button Map (`right_handed.OCULUS_TOUCH`)

Source of truth: `game/config/visor/controls/game.json` and `game/config/visor/controls/menu.json`.

### Gameplay (`game.json`)

| Button | Normal Gameplay | ImmersiveMC Active |
| --- | --- | --- |
| **Right Trigger** | `mouse_left_main` (Attack / Mine, Right hand) | Physical touch takes/places/swaps or opens lid; hold + drag across Crafting 3×3 & Bag 2×2 |
| **Left Trigger** | `mouse_left_offhand` (Attack / Mine, Left hand, Two-Handed) | Physical touch **or left-hand laser** takes/places/swaps using Two-Handed offhand hotbar slot (auto-assigns empty slot; button-40 `Input::Swap` fallback on non-Bag containers) |
| **A** (Right) | `mouse_right_main` (Use / Place / Open ImmersiveMC) | Open/cycle chest (`0→1→2→0`), laser-interact & hold-drag crafting slots |
| **X** (Left) | `mouse_right_offhand` (Use / Vanilla menu) | On **same** active ImmersiveMC station (incl. either double-chest half or floating slots): closes station + lid without opening vanilla menu; on **different** container: closes ImmersiveMC first then opens vanilla menu |
| **B** (Right) | `jump` | Jump |
| **Y** (Left) | `open_inventory` | Open Inventory |
| **Right Grip** | `hotbar_main` | Right (Main) Hotbar Wheel |
| **Left Grip** | `hotbar_offhand` | Left (Offhand) Hotbar Wheel (`0–8`) |
| **Left Stick** | `movement` (auto-sprint past `0.9`) | Move |
| **Left Stick Click** | `menu` (Pause / Visor Settings) | Pause / Visor Settings |
| **Right Stick** | `rotate` (`45°` snap default; `<15°` smooth lerp supported) | Turn |
| **Right Stick Click** | `shift` (Sneak) | Sneak (standing places 1 item; crouch swaps full stack under `SWAP_ALL`) |

### Menus & Inventory (`menu.json`)

Custom action: `close_inventory` → `key.inventory`.

| Button | Action |
| --- | --- |
| **Right Trigger / Left Trigger** | Left-click UI with right / left laser |
| **A / X** | Right-click UI with right / left laser |
| **B** | Close current menu / Back (`menu`) |
| **Y** | `close_inventory` (closes Inventory/Container immediately via `pad_back()`, never queued into `LATE_CLICKS`) |
| **Right Stick Click** | `shift` (Shift-click stack transfer) — Visor keyboard: right-stick held + click = Shift+click |
| **Left Stick / Right Stick** | Scroll UI (`mouse_scroll_offhand` / `mouse_scroll_main`) |
| **Left Grip** | `shift` (OCULUS_TOUCH menu binding moved from right stick click to left grip, `aa57cf0`) |
| **Left Stick Click / Right Grip** | Unbound |

---

## 4. Installed Content Inventory (`game/`)

Binaries are `.gitignore`d; enabled mod state is tracked in `game/horizon-mods.txt` and active resource pack in `game/options.txt`.

### Mods — 33 `.hmod` files (all enabled)

`additional_lights`, `betterdeserttemples`, `betterendisland`, `betterfortresses`, `betterjungletemples`, `betteroceanmonuments`, `betterstrongholds`, `betterwitchhuts`, `compact_blocks-0.1.0`, `cratedelight`, `crystalix`, `day_counter-1.0.0`, `factory_blocks`, `flesh_to_leather-1.0.0`, `mcwdoors-0.1.0`, `mcwfences-1.0.1`, `mcwpaths-0.1.0`, `mcwtrpdoors`, `mostructures`, `mvs-0.1.0`, `netherstarrecipe-1.0.0`, `regions_unexplored`, `repurposed_structures`, `salvage-1.2.0`, `silk_spawners-1.3.0`, `simplylight`, `underground_villages`, `useful_armory-0.1.6`, `vastdepths-0.4.2`, `vastores-0.4.1`, `vastunify-0.1.0`, `villages-1.0.0`, `wildruins-1.0.0`.

### Shaderpacks — 18 files (14 `.hshader` + 4 `.zip`; off by default in `horizon-graphics.txt`)

- Native `.hshader` (14): `alvorada-1.6.3.hshader`, `aurora_bloom-0.1.0.hshader`, `daybreak-0.4.1.hshader`, `galaxy_sky-1.1.0.hshader`, `lumina-1.1.0.hshader`, `montarc-1.7.1.hshader`, `nocturne-1.0.0.hshader`, `petalveil-2.0.0.hshader`, `softlight-2.3.2.hshader`, `solis_pbr-1.1.5.hshader`, `vanilla_horizon-2.11.1.hshader`, `vivid_horizon-1.2.2.hshader`, `vivid_horizon_raytracing-0.9.1.hshader`, `zenith-0.2.4.hshader`.
- Classic `.zip` (4): `choclite-1.0.0.zip`, `fluxxy_shader-1.0.1.zip`, `my_shader-1.0.0.zip`, `solistice_shader_lite-1.0.2.zip`.

### Resource Packs — 2 files

- `gleaming_ores-1.0.0.zip` *(active in `game/options.txt`)*
- `emojiful_twemoji-0.1.1.zip`
