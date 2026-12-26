# ImmersiveMC Changes Archive (Rolled Back)

Date: 2026-12-26 (rolled back to pre-ImmersiveMC state, ~5 hours earlier, immediately after the **Horizon VR Keybinds & Controls** agent edits).

## Timeline & Scope

| Timestamp | Author / Agent | Files | Status |
|---|---|---|---|
| 2026-12-25 ~19:56 | Baseline VR optimization pass | `crates/horizon-vr/src/lib.rs`, `crates/horizon-client-render/src/gfx.rs`, `crates/horizon-client/src/game/interface/options.rs`, etc. | **Preserved** |
| 2026-12-25 23:53 | **Horizon VR Keybinds & Controls** agent | `pad_menu.rs`, `pad/mod.rs`, `vr_player.rs` | **Preserved** |
| 2026-12-26 00:53 & 02:26 | Previous ImmersiveMC agent | `vr_immersive_settings.rs`, `vr_trackers.rs`, `inventory_slots.rs`, `game.rs`, `vr_immersive.rs` | **Rolled back** |
| 2026-12-26 04:10 | This session's ImmersiveMC fix/3×3×3 pass | `block_entity_anim.rs`, `block_entity_render.rs`, `vr_trackers.rs`, `vr_immersive.rs` | **Rolled back** |

---

## 1. Previous ImmersiveMC Agent Changes (Rolled Back)

- **`crates/horizon-client/src/game/vr/vr_immersive_settings.rs`**
  - Replaced clone-on-read `ImSettings` with `Arc<ImSettings>` plus relaxed atomics (`FLAGS` with `FLAG_INSTALLED`, `FLAG_ENABLED`, `FLAG_VR_ONLY`, `FLAG_NO_STEP_UP`, `FLAG_RUMBLE`, and `SWITCH_BITS`).
  - Added `sync_atomics(&ImSettings)` and `im_no_step_up()`.
  - Changed defaults: `guide: Guide::Cube` → `Guide::Outline`, `preset: Preset::Classic` → `Preset::Gray`.
  - Added unit test `switches_match_enum_order_and_atomics_sync`.
- **`crates/horizon-client/src/game/vr/vr_trackers.rs`**
  - Added borrowed lookup helpers `vr_block_name_str(&self, pos) -> &str` and `vr_block_prop_str(&self, pos, key) -> Option<&str>`.
- **`crates/horizon-client/src/game/interface/inventory_slots.rs`**
  - Added zero-clone borrow `slot_ref(&self, i) -> Option<&ItemStack>` for non-computed slots.
  - Added empty-grid early return in `craft_recipe`.
- **`crates/horizon-client/src/game.rs`**
  - Added `self.vr_immersive_pre_render();` immediately before `entity_geometry(...)` (~line 8511).
- **`crates/horizon-client/src/game/vr/vr_immersive.rs`**
  - Added `vr_live_data()` reading `horizon_vr::poses()` + `horizon_vr::render_room()` with fallback to `vr.pre`.
  - Added `LidHold` struct with precomputed hinge drag line and monotonic clamped `openness_for()`.
  - Extended `BagFrame` with `right_unit` and orthonormal `basis`, plus `Look::BagFlat([[f64; 3]; 3])`.
  - Cached bag/table `ModelPart`s via `OnceLock`: `bundle_model()`, `bucket_model(low)`, `table_model()`.
  - Added thread-local `ITEM_CACHE` (`ItemStateCache` / `CachedSlotItem`), `clear_item_cache()`, `same_item_visual()`, and `vr_cached_craft_result()`.
  - Replaced thick bar outlines with camera-facing quads (`box_corners`, `push_wire_box`, `push_translucent_box`).
  - Added `vr_immersive_pre_render(&self)` updating `VR_HELD_LID` and `VR_HIDDEN_LECTERN` per render frame.
  - Added oriented `Slot` fields (`guide_size`, `axes`, `show_count`) with `Slot::contains_point` and `Slot::ray_hit`.
  - Enabled `right_click_vr` laser hover and `show_count: true` on chest/bag slots; added `occ` partial hitboxes on buried depth > 0 slots (while keeping depth-layered chest/bag layout).
  - Switched internal lookups to `vr_block_name_str`, `vr_block_prop_str`, `slot_ref`, and `Arc<ImSettings>`.
  - Added 4 unit tests: `oriented_slot_contains_and_ray_hit`, `lid_hold_clamps_monotonically`, `wire_box_emits_48_camera_facing_verts`, `bag_flat_matches_world_flat_north`.

---

## 2. This Session's ImmersiveMC Changes (Rolled Back)

- **`crates/horizon-client-render/src/block_entity_anim.rs`**
  - Added `pub static VR_HELD_LID_ACTIVE: AtomicBool` next to `VR_HELD_LID` and guarded `BlockEntityAnims::lid()` against locking when false.
- **`crates/horizon-client-render/src/block_entity_render.rs`**
  - Added `pub static VR_HIDDEN_LECTERN_ACTIVE: AtomicBool` next to `VR_HIDDEN_LECTERN` and guarded the `Kind::Lectern` render branch against locking when false.
- **`crates/horizon-client/src/game/vr/vr_trackers.rs`**
  - Switched `vr_interact_tracker` from `vr_block_name` to `vr_block_name_str`.
- **`crates/horizon-client/src/game/vr/vr_immersive.rs`**
  - Added `OPEN_ACTIVE`, `LID_HOLD_ACTIVE`, `GRIND_TAKE_ACTIVE`, and `HAND_TURN_ACTIVE` atomics with centralized setters (`set_open`, `take_open`, `open_now`, `set_lid_hold`, `set_vr_held_lid`, `set_vr_hidden_lectern`, `set_grind_take`, `set_hand_turn`).
  - Added strict zero-work early returns when closed/hidden/idle in `vr_immersive_pre_render`, `vr_immersive_geometry` (with zero-clone `vr_book_ref`), `vr_immersive_desktop_tick`, and `vr_gesture_tick` (lectern turn, `GRIND_TAKE`, `LID_HOLD`, trigger-gated `vr_in_lid`, squared-speed-gated barrel check).
  - Eliminated per-tick/per-frame allocations:
    - `Drag.boxes` changed from `Vec<Box3>` to `[Box3; 4]` + `box_count: u8`; `vr_drag_tick` used stack arrays (`near`, `actions`) and exited early when drag switches are off/bypassed.
    - `vr_lid_obbs` returned `([Obb; 2], usize)` instead of `Vec<Obb>`.
    - `vr_container_tick` used stack `[Option<_>; 2]` instead of `Vec` and skipped `vr_live_data()` / `vr_container_still` when `!OPEN_ACTIVE`.
    - `vr_hand_items_tick` computed `(is_throwable, is_trident)` booleans with zero `String` allocation.
    - `vr_world_hand_tick` skipped the `self.mobs` scan when `FeedAnimals` and `Pet` are off.
    - Replaced per-slot `HudBatch` + `Text::literal` allocations in `vr_draw_texts` with `vr_draw_billboard_strs` using `block_entity_render::push_text` + `fmt_count_stack` and single billboard basis per call.
    - Reused thread-local `FRAME_SCRATCH` (`slots`, `hovered`, `occupied`, `texts`, `counts`).
    - Added `closest_containing_slot` for single exact selection/highlight in dense 3×3×3 grids.
  - Implemented true 3×3×3 all-layers-at-once layouts:
    - Chest (`push_chest_3x3x3_slots`): all 27 slots (54 for double chest) simultaneously at `-[0.16, 0.32, 0.48]` m vertically, `3/16` m horizontally, `hit: 0.14`, `guide_size: 0.115`, `size: 0.21`, `input: true`; repeat-trigger paging limited to `barrel` and `*_shulker_box`.
    - Bag (`push_bag_3x3x3_slots`): all 27 inventory slots (`9..36`) floating above `f.top` at `up * [0.24, 0.13, 0.02]` m, `0.115` m horizontal spacing, `hit: 0.095`, `guide_size: 0.078`, `size: 0.17`, `input: true`; 2×2 crafting grid (`100..103`) and result (`200`) beside it; removed obsolete `730` (`>`) page button.
  - Added 3 unit tests: `chest_3x3x3_all_layers_no_overlap`, `bag_3x3x3_above_bag_no_overlap`, `open_active_tracks_set_open`.
  - Test result before rollback: `13 passed; 0 failed` (`vr_immersive::tests`).

---

## 3. Preserved Work (NOT Rolled Back)

- **Horizon VR Keybinds & Controls** agent:
  - `crates/horizon-client/src/game/interface/pad_menu.rs` — handled `key.inventory` when a screen is open instead of queuing it in `LATE_CLICKS`.
  - `crates/horizon-client/src/game/interface/pad/mod.rs` (and `vr_pad`) — game↔menu transition guard and raw per-hand clicks `[offhand, main]`.
  - `crates/horizon-client/src/game/vr/vr_player.rs` — 2 additional assertions in `vr_visor_two_handed_click_keeps_active_hand_until_new_press`.
- **Baseline VR optimizations** (`crates/horizon-vr/src/lib.rs`, `crates/horizon-client-render/src/gfx.rs`, `crates/horizon-client/src/game/interface/options.rs`, and original `VR_HELD_LID` / `VR_HIDDEN_LECTERN` statics).

---

## 4. Exact Rollback Actions Performed

1. Restored `vr_immersive.rs`, `vr_immersive_settings.rs`, and `vr_trackers.rs` from `horizon-vivecraft-vr\horizon-client-vr\vr\`.
2. Restored `crates/horizon-client/src/game/interface/inventory_slots.rs` via `git checkout --`.
3. Removed only `self.vr_immersive_pre_render();` from `crates/horizon-client/src/game.rs`.
4. Removed only `VR_HELD_LID_ACTIVE` and its guard from `crates/horizon-client-render/src/block_entity_anim.rs`.
5. Removed only `VR_HIDDEN_LECTERN_ACTIVE` and its guard from `crates/horizon-client-render/src/block_entity_render.rs`.
