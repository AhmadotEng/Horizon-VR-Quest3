# Project Stage & Code-Distance Audit

Snapshot date: **2026-12-27** | Active branch: `quest3-vr` (`dae0fab62f`, tag `quest3-vr-current`)

---

## 1. How Far You Changed From Original Code

Your project sits in **three clean layers**:

| Layer | Base / Tag | Scope | Summary |
| --- | --- | --- | --- |
| **Layer 0 — Upstream Horizon** | `horizon-rust/horizon` `6d765e0ea3` (`upstream-horizon-base`) | Full Rust Minecraft 26.3 engine (49,714 commits) | `bug(singleplayer): a saved world reopens at any render distance (#18334)` |
| **Layer 1 — Stock Vivecraft VR v0.5.1** | `v1nx0/horizon-vivecraft-vr` `25458e3` (`vivecraft-v0.5.1-base`, commit `c8f9f1fc0a`) | **253 files**, `+45,194 / -399` | Unmodified OpenXR runtime (`crates/horizon-vr/`), VR game modules (`game/vr/`), Visor assets, and `horizon-hooks.patch` |
| **Layer 2 — Your Custom Quest 3 Fork** | `vivecraft-v0.5.1-base..quest3-vr-current` (7 commits: `192c466034..8170f1bd8d`) | **Only 13 files**, **`+1,332 / -135`** | VDXR 144 Hz frame pacing, inline WGSL FXAA, 144 Hz menu room + cursor reticle, Quest 3 Visor controls, BagFrame OBBs, wrap cycling, hold-to-drag crafting, two-handed left-hand ImmersiveMC, left-`X` anti-double-window close, and VR eye occlusion reach + per-eye facing-quad culling / skipped desktop draw lists |

> **Key takeaway:** Out of the entire Horizon + Vivecraft VR codebase (~250+ VR files and thousands of engine files), **only 13 files** differ from stock `v1nx0/horizon-vivecraft-vr` v0.5.1 (`+1,332 / -135` lines total). Over half of the custom delta (`+621 / -64`) lives in a single file: `vr_immersive.rs`.

### Exact 13-File Diff Table (`vivecraft-v0.5.1-base..quest3-vr-current`)

| File | `+ / -` | Commit(s) | Owning Agent | What Changed |
| --- | :---: | --- | --- | --- |
| `crates/horizon-client/src/game/vr/vr_immersive.rs` | `+621 / -64` | `e884184291`, `0b89bc612f`, `dae0fab62f` | Optimization (`ac400fb1`), Keybinds (`0aeb2013`) | `BagFrame::basis()` / `Look::BagFlat` / `Slot.axes` OBBs; `next_chest_page` wrap `0→1→2→0`; bag `>` slot `730` offset; hold-to-drag crafting (`crafting_drag_bit` + `A` laser drag); `resolve_hand_slot`, auto-assign empty offhand hotbar slot, `can_pickup_hand_slot` button-40 `Input::Swap`, left-hand physical + laser hover & interaction, `double_chest_peer_pos`, `vr_close_open_immersive`, `is_vanilla_menu_block`, bool action return for haptics |
| `crates/horizon-vr/src/lib.rs` | `+274 / -7` | `192c466034`, `82e3ccd940` | Mods/Shaders (`657ed44e`), Optimization (`ac400fb1`) | Same-frame `end_frame` (`xrEndFrame` right after `queue.submit`), `vr_active()`, `has_open_frame()`, `set_fxaa()`, WGSL `EyeFxaa` 3.11 pass on swapchain blit, `<15°` smooth-turn lerp, `menu_scene_active()`, 3D wall & laser ray dispatch in menu room |
| `crates/horizon-client-render/src/gfx.rs` | `+97 / -23` | `192c466034`, `82e3ccd940`, `8170f1bd8d` | Mods/Shaders (`657ed44e`), Optimization (`ac400fb1`), Role 1 | `skip_desktop_world` when VR owns the headset (keeps classic `shaders/` `eye_packs` working), calls `horizon_vr::end_frame`, skips `draw_title_views` when `menu_scene_active()`, skips building the window camera's draw lists / translucent sorting when `skip_desktop_world` |
| `crates/horizon-vr/src/menu_scene.rs` | `+86 / -0` | `82e3ccd940` | Optimization (`ac400fb1`) | Grounded `menu_wall` backing slab/trim reaching floor (`y = 0`), `cursor_rays` 3D laser beams + grip handles, unit test `vr_menu_wall_and_cursor_rays` |
| `crates/horizon-client/src/game/interface/pad_menu.rs` | `+43 / -3` | `1528cefe2f`, `82e3ccd940` | Keybinds (`0aeb2013`), Optimization (`ac400fb1`) | Immediate `key.inventory` close (`pad_back()`) instead of queueing `LATE_CLICKS`; `draw_vr_pointer` high-contrast reticle drawn across all menus |
| `crates/horizon-client/src/game/interface/pad/mod.rs` | `+23 / -7` | `1528cefe2f` | Keybinds (`0aeb2013`) | Game↔Menu transition button guard (`Start`/`South`/`East` bleed suppression) and raw per-hand `[offhand, main]` `visor_clicks` return from `vr_pad` |
| `crates/horizon-client-render/src/gfx/view_sections.rs` | `+151 / -26` | `82e3ccd940`, `8170f1bd8d` | Optimization (`ac400fb1`), Role 1 | Skip pushing eye world views on title screen when Visor 3D menu room owns the eyes (`!horizon_vr::menu_scene_active()`); VR eyes now list sections through the window camera's occlusion reach and push only the solid-quad buckets facing each eye (`facing_runs_from`), with unit tests |
| `crates/horizon-client/src/game/vr/vr_hotbar.rs` | `+13 / -0` | `dae0fab62f` | Keybinds (`0aeb2013`) | `vr_set_offhand_slot` helper for Two-Handed left-hand slot auto-assignment |
| `crates/horizon-client-render/src/gfx/panorama.rs` | `+11 / -2` | `82e3ccd940` | Optimization (`ac400fb1`) | Fixed `eye_projection` rotation order (eliminated backwards head rotation) + unit test |
| `crates/horizon-client/src/game/interface/options.rs` | `+4 / -3` | `192c466034`, `82e3ccd940` | Mods/Shaders (`657ed44e`), Optimization (`ac400fb1`) | Disable desktop VSync in active VR (`!vr_active()`), sync `horizon_vr::set_fxaa`, bypass desktop `limit_frame()` cap in active VR |
| `crates/horizon-client/src/game/interface/screen_backgrounds.rs` | `+4 / -0` | `82e3ccd940` | Optimization (`ac400fb1`) | Skip expensive full-screen `menu_blur` pass during active VR |
| `crates/horizon-client/src/game/network/remote/mod.rs` | `+3 / -0` | `dae0fab62f` | Keybinds (`0aeb2013`) | Offhand use hook calling `self.vr_immersive_offhand_use_hook()` for left-`X` close / anti-double-window |
| `crates/horizon-client/src/game/vr/vr_player.rs` | `+2 / -0` | `1528cefe2f` | Keybinds (`0aeb2013`) | 2 extra assertions in `vr_visor_two_handed_click_keeps_active_hand_until_new_press` |

*(Plus outside `horizon-vr-src`: a 20-line PrismA4M 26.3 lookup patch in `horizon/`, saved at `patches/prism-a4m-prepare.patch`.)*

---

## 2. Current Project Stage Scorecard

| Stage | Status | Details / Evidence |
| --- | :---: | --- |
| **Stage 1 — Horizon 26.3 Offline Payload & Resource Prep** | ✅ Complete | `horizon/.local/horizon-client/26.3` built via PrismA4M 26.3 patch (`patches/prism-a4m-prepare.patch`) |
| **Stage 2 — Direct Virtual Desktop OpenXR (`VDXR`) & Modpack** | ✅ Complete | `Play-Horizon.cmd` pins `virtualdesktop-openxr.json` (zero SteamVR); 33 `.hmod` mods, 18 shaderpacks, 2 resourcepacks installed |
| **Stage 3 — Core 144 Hz VR Frame Pacing & Anti-Aliasing** | ✅ Complete | Same-frame `xrEndFrame`, `skip_desktop_world`, inline WGSL `EyeFxaa` 3.11, `<15°` smooth-turn lerp, VSync decoupled |
| **Stage 4 — VR Main Menu Room 144 Hz & Cursor Visibility** | ✅ Complete & Verified | Live Quest 3 `.hzperf` (`profile-20261226-151330Z` → `profile-20261226-152820Z`): **60.0 → 144.0 FPS**, frame p50 **16.7 → 6.95 ms**, GPU frame **0.740 → 0.090 ms (−87.8%)**, `g:Menu blur` **0.204 → 0.000 ms**, 3D wall/rays & reticle visible |
| **Stage 5 — Quest 3 Visor Controls & Two-Handed ImmersiveMC** | ✅ Complete (Tests Pass, Deployed) | `13/13 vr_immersive` and `34/34 vr_visor` passing; binary deployed `2026-12-26 23:31:53` (`159,180,288` bytes) |
| **Optional/Deferred — 3×3×3 All-Layers-At-Once Chest & Bag** | ⏸️ Rolled Back | Archived cleanly in `IMMERSIVEMC_CHANGES_ARCHIVE.md`; current code uses low-overhead paged 9-slot view with wrap cycling |
| **Stage 6 — 200 Hz High-Quality VR Optimization (10× 1% Low & Latency)** | 🚧 In progress | **Pass 1 (Role 1, `8170f1bd8d` / root `8282b31`):** VR eyes use the window camera's occlusion reach + per-eye facing-quad culling (was: every section in frustum, every face, for both eyes); active VR no longer builds the unused desktop draw lists / translucent sort. `view_sections` 4/4, `menu_scene` 6/6, `panorama` 9/9 pass. New binary built; **pending deploy (old build still running) + live `.hzperf` capture** for the **200.00 Hz (`≤ 5.00 ms` budget)** target with `horizon-perf`. |

### 2.1 Next Stage Roadmap: 200 Hz High-Quality VR (`5.00 ms` Budget, 10× 1% Low & Latency)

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
| **Right Stick Click** | `shift` (Shift-click stack transfer) |
| **Left Stick / Right Stick** | Scroll UI (`mouse_scroll_offhand` / `mouse_scroll_main`) |
| **Left Stick Click / Grips** | Unbound |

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
