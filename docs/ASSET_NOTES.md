# 绛霓巷 Jiangni Alley Night Market — ASSET_NOTES

Commercial, interactive Flutter Scene pack. This note is the name table, animation table, ad-slot spec, and known limits for `alley_hero.glb` / `alley_runtime.glb`.

## 0. Files

- **blend**: `source/jiangni_night_market.blend (not in this repo; ask for the full pack)` — 76.49 MB
- **alley_hero.glb**: `assets/alley_hero.glb` — 24.60 MB
- **alley_runtime.glb**: `assets/alley_runtime.glb` — 5.15 MB
- **alley_preview.glb**: `assets/alley_preview.glb` — 4.42 MB
- **collision_only.glb**: `assets/collision_only.glb` — 0.02 MB
- **JiangniAlley_Showcase.glb**: `assets/JiangniAlley_Showcase.glb (legacy +X-forward)` — 24.60 MB
- **JiangniAlley_KitOverview.glb**: `export/JiangniAlley_KitOverview.glb (full pack only)` — 24.44 MB
- **ASSET_NOTES.md**: `docs/ASSET_NOTES.md`
- **textures/**: `textures/ (full pack only)`
- **jiangni_night.exr**: `env/jiangni_night.exr (full pack; hook as IBL, not embedded)` — 24.02 MB
- **jiangni_dusk.exr**: `env/jiangni_dusk.exr (full pack; hook as IBL, not embedded)` — 24.02 MB

## 1. Axes and origin

Two spaces are in use:

1. **Authoring space** (the `.blend`, catalog, and the legacy `JiangniAlley_Showcase.glb`): Blender Z-up. The west gate is near `(0, 2, 0)`. Alley forward is **+X**, up is **+Z**, street width is along **+Y**. After the ordinary glTF Y-up export (no `Alley_Root` bake), forward stays **+X** in the glb.
2. **Delivered hero / runtime / preview / collision glbs**: nodes are parented to `Alley_Root`, the scene bounds are **centered at the world origin**, then rotated **+90° around Z** before Y-up export. In the glb:
   - **Alley forward = −Z**
   - **Up = +Y**
   - **Right (when facing down the alley) = +X**

Authoring bounds used for the bake (meters): min `[-2.0, -3.2471225261688232, -0.07999999821186066]`, max `[22.799999237060547, 12.75, 6.519999980926514]`, center `[10.399999618530273, 4.751438617706299, 3.2200000286102295]`.

Conversion of an authoring point `(x, y, z)` into delivered-glb space:

```
glTF = ( -(y - cy),  (z - cz),  -(x - cx) )
```

Units are meters in both spaces. Do **not** play camera orbit / zoom / pan from the asset — Flutter already handles orbit gestures. The pack only ships object clips and helper nodes.

## 2. Name mapping (legacy → commercial)

| Legacy name | Current name | Role |
|---|---|---|
| S_Door_00 | Door_S_01 (+ DoorFrame_S_01) | South door leaf (interactive) and wall frame |
| N_Door_00 | Door_N_01 (+ DoorFrame_N_01) | North door leaf (interactive) and wall frame |
| S_Shop_BBQ | Shop_BBQ | South BBQ shopfront |
| S_Shop_Noodle | Shop_Noodle | South noodle shopfront |
| N_Shop_Tea | Shop_Tea | North tea shopfront |
| N_Shop_Wine | Shop_Wine | North wine shopfront |
| E_Shop_Mart | Shop_Mart | East mart shopfront |
| S_Awning_00 / S_Awning_01 | Awning_S_00 / Awning_S_01 + AwningFrame_S_* | Cloth (animated) + metal frame |
| N_Awning_00 / N_Awning_01 | Awning_N_00 / Awning_N_01 + AwningFrame_N_* | Cloth (animated) + metal frame |
| E_Awning_00 | Awning_E_00 + AwningFrame_E_00 | Cloth (animated) + metal frame |
| Neon_* | Sign_Neon_* | Neon signs |
| Lantern_00.. | Lantern_01.. (1-based) | Hook-pivot lanterns; string children stay LStr_*_Lantern_* |
| SM_Door_2m | SM_DoorFrame_2m + SM_DoorLeaf | Split master meshes |
| SM_Awning_4m | SM_AwningFrame_4m + SM_AwningCloth_4m | Split master meshes |

## 3. Interactive vs decoration nodes

### 3.1 Interactive / contract nodes

| Node | Type |
|---|---|
| DoorFrame_S_01 | MESH |
| Door_S_01 | MESH |
| Awning_S_00 | MESH |
| Awning_S_01 | MESH |
| DoorFrame_N_01 | MESH |
| Door_N_01 | MESH |
| Awning_N_00 | MESH |
| Awning_N_01 | MESH |
| Awning_E_00 | MESH |
| ArchGate_Entry | MESH |
| Lantern_01 | MESH |
| Lantern_02 | MESH |
| Lantern_03 | MESH |
| Lantern_04 | MESH |
| Lantern_05 | MESH |
| Lantern_06 | MESH |
| Lantern_07 | MESH |
| Lantern_08 | MESH |
| Lantern_09 | MESH |
| Lantern_10 | MESH |
| Lantern_11 | MESH |
| Lantern_12 | MESH |
| Lantern_13 | MESH |
| Lantern_14 | MESH |
| Lantern_15 | MESH |
| Lantern_16 | MESH |
| Lantern_17 | MESH |
| Sign_Neon_S_00 | MESH |
| Sign_Neon_S_01 | MESH |
| Sign_Neon_Open_00 | MESH |
| Sign_Neon_24_00 | MESH |
| Sign_Neon_N_00 | MESH |
| Sign_Neon_N_01 | MESH |
| Sign_Neon_Tea_00 | MESH |
| Sign_Neon_E_00 | MESH |
| LStr_0_Lantern_00 | MESH |
| LStr_0_Lantern_01 | MESH |
| LStr_0_Lantern_02 | MESH |
| LStr_0_Lantern_03 | MESH |
| LStr_0_Lantern_04 | MESH |
| LStr_1_Lantern_00 | MESH |
| LStr_1_Lantern_01 | MESH |
| LStr_1_Lantern_02 | MESH |
| LStr_1_Lantern_03 | MESH |
| LStr_1_Lantern_04 | MESH |
| LStr_2_Lantern_00 | MESH |
| LStr_2_Lantern_01 | MESH |
| LStr_2_Lantern_02 | MESH |
| LStr_2_Lantern_03 | MESH |
| LStr_2_Lantern_04 | MESH |
| LStr_3_Lantern_00 | MESH |
| LStr_3_Lantern_01 | MESH |
| LStr_3_Lantern_02 | MESH |
| LStr_3_Lantern_03 | MESH |
| LStr_3_Lantern_04 | MESH |
| LStr_E0_Lantern_00 | MESH |
| LStr_E0_Lantern_01 | MESH |
| LStr_E0_Lantern_02 | MESH |
| LStr_E0_Lantern_03 | MESH |
| LStr_E0_Lantern_04 | MESH |
| Ad_Slot_Wall_2x1m | EMPTY |
| Ad_Panel_Wall_2x1m | MESH |
| Ad_Slot_Banner_01 | EMPTY |
| Ad_Panel_Banner_01 | MESH |
| Ad_Slot_Shop_Window_01 | EMPTY |
| Ad_Panel_Shop_Window_01 | MESH |
| POI_WineShop | EMPTY |
| Cam_POI_WineShop | EMPTY |
| POI_ArchGate | EMPTY |
| Cam_POI_ArchGate | EMPTY |
| POI_LanternStreet | EMPTY |
| Cam_POI_LanternStreet | EMPTY |
| POI_WindowGlow | EMPTY |
| Cam_POI_WindowGlow | EMPTY |
| Bounds_Scene | EMPTY |
| Spawn_Camera_Start | EMPTY |
| Spawn_Player | EMPTY |
| Nav_Walkable | EMPTY |
| Trigger_Door_S_01 | EMPTY |
| Trigger_Door_N_01 | EMPTY |
| Neon_Pulse_Driver | EMPTY |

### 3.2 Decoration nodes

Everything else in the assembled scene is decoration (facade modules, roofs, pavement, stalls, clutter, utility). Masters keep the `SM_*` prefix. Showcase instances use English + underscores, no Chinese names, no `Cube.001`.

Decoration instance count: **150**. Full inventory: `docs/inventory.md`.

## 4. Animation table

| Clip | Kind | Duration | Target nodes / materials | Channels |
|---|---|---|---|---|
| Lantern_Sway_Loop | loop | 4.0 s (96f @ 24 fps) | Lantern_01, Lantern_02, Lantern_03, Lantern_04, Lantern_05, Lantern_06, Lantern_07, Lantern_08, Lantern_09, Lantern_10, Lantern_11, Lantern_12… | rotation_euler X/Y (hook pivot) |
| Cloth_Awning_Loop | loop | 5.0 s (120f @ 24 fps) | Awning_S_00, Awning_S_01, Awning_N_00, Awning_N_01, Awning_E_00 | rotation_euler X/Z (wall-hinge pivot at awning back edge) |
| Neon_Pulse_Loop | loop | 2.4 s (58f @ 24 fps) | M_NeonRed, M_NeonCyan, M_NeonGold, M_NeonMagenta, M_NeonGreen, M_Signage | Principled BSDF Emission Strength (KHR_animation_pointer) + Neon_Pulse_Driver.location.z 0-1 |
| Door_S_01_Open | one-shot | 1.25 s (30f @ 24 fps) | Door_S_01 | rotation_euler Z, 0 to -95.0 deg (inward, hinge pivot) |
| Door_S_01_Close | one-shot | 1.25 s (30f @ 24 fps) | Door_S_01 | rotation_euler Z, -95.0 deg to 0 (hinge pivot) |
| Door_N_01_Open | one-shot | 1.25 s (30f @ 24 fps) | Door_N_01 | rotation_euler Z, 0 to -95.0 deg (inward, hinge pivot) |
| Door_N_01_Close | one-shot | 1.25 s (30f @ 24 fps) | Door_N_01 | rotation_euler Z, -95.0 deg to 0 (hinge pivot) |

Playback notes:

- Loop clips are cyclic. First and last keys match. Play with wrap-around.
- Door clips are one-shots. `*_Open` holds the last frame (leaf at −95° around the hinge, swinging **inward**). Play `*_Close` to return to rest. Rest pose is closed.
- Door pivots sit on the **left jamb** (street-facing left) at mid-leaf thickness, Z = 0. The leaf node is `Door_S_01` / `Door_N_01`; the surrounding wall is `DoorFrame_*` and does not rotate.
- Awning cloth pivots sit on the **back edge** at the wall, so a small X rotation reads as wind lift. Frames stay still.
- Lantern origins are the **hook**. Rotation is a small pendulum on X/Y, phase-offset per instance.
- `Neon_Pulse_Loop` animates Principled `Emission Strength` on the neon and signage materials (shared, so every sign of that color pulses together, with a per-material phase). Exported with `KHR_animation_pointer` when the viewer supports it. `Neon_Pulse_Driver.location.z` is a 0–1 scalar for Flutter to bind if material pointers are ignored.
- Clips must not be baked into a camera. There is no camera animation in the glb.

## 5. Ad slots

| Slot empty | Size (W × H) | Facing (authoring) | Authoring loc (m) | Delivered-glb loc (m) | Panel mesh |
|---|---|---|---|---|---|
| Ad_Slot_Wall_2x1m | [2.0, 1.0] m | +X (street of the north leg) | [14.1, 9.0, 2.3] | [-4.248561382293701, -0.9200000286102297, -3.700000381469726] | Ad_Panel_Wall_2x1m |
| Ad_Slot_Banner_01 | [0.6, 1.4] m | +Y (south sidewalk, facing the street / north) | [15.2, -1.7, 4.15] | [6.451438617706299, 0.9299999713897709, -4.800000381469726] | Ad_Panel_Banner_01 |
| Ad_Slot_Shop_Window_01 | [1.2, 0.9] m | +Y (Shop_BBQ upper window, south side) | [5.2, -1.9, 4.1] | [6.651438617706299, 0.8799999713897702, 5.199999618530273] | Ad_Panel_Shop_Window_01 |

Default poster is `M_AdPlaceholder` / `T_AdPlaceholder_BaseColor.png` — fictional “slot” art only, **no real trademarks**. Swap the panel’s base-color (and optional emissive) texture at runtime. Slot empty local **+Y** is the panel normal; the empty already carries the world yaw.

## 6. POI and spawn helpers

| POI | Suggested camera empty | Target (authoring) | Target (glb) | Camera (authoring) | Camera (glb) | Notes |
|---|---|---|---|---|---|---|
| POI_WineShop | Cam_POI_WineShop | [10.0, 5.15, 1.5] | [-0.3985613822937015, -1.7200000286102295, 0.39999961853027344] | [10.0, 3.2, 1.65] | [1.5514386177062987, -1.5700000286102296, 0.39999961853027344] | North-side wine shop front, mid-counter height. |
| POI_ArchGate | Cam_POI_ArchGate | [0.15, 2.0, 2.4] | [2.751438617706299, -0.8200000286102296, 10.249999618530273] | [-2.6, 1.65, 1.62] | [3.101438617706299, -1.6000000286102294, 12.999999618530273] | Looking into the alley through the entry gate. |
| POI_LanternStreet | Cam_POI_LanternStreet | [8.0, 2.0, 3.4] | [2.751438617706299, 0.17999997138977042, 2.3999996185302734] | [8.0, 0.6, 1.8] | [4.151438617706299, -1.4200000286102294, 2.3999996185302734] | Under the main-street lantern strings, mid-block. |
| POI_WindowGlow | Cam_POI_WindowGlow | [5.2, -2.0, 4.1] | [6.751438617706299, 0.8799999713897702, 5.199999618530273] | [5.2, 0.4, 2.4] | [4.3514386177062985, -0.8200000286102296, 5.199999618530273] | Warm upper window of Shop_BBQ. |

| Node | Authoring loc | Delivered-glb loc | Notes |
|---|---|---|---|
| Bounds_Scene | [11.0, 5.0, 3.2] | [-0.24856138229370117, -0.020000028610229315, -0.6000003814697266] | Cube empty. After hero/runtime Alley_Root bake this sits at the origin. |
| Spawn_Camera_Start | [-2.6, 1.65, 1.62] | [3.101438617706299, -1.6000000286102294, 12.999999618530273] | Matches the pack's hero preview camera. Empty -Z is the look axis (Blender camera convention). |
| Spawn_Player | [1.6, 2.0, 0.0] | [2.751438617706299, -3.2200000286102295, 8.799999618530274] | On the road just inside the gate, at ground level. Reserved for a future player pawn. |
| Nav_Walkable | — | — | Reserved marker. The walkable / collision mesh is in export/collision/collision_only.glb (COL_* and Walkable_Ground). |
| Trigger_Door_S_01 | [1.0, -0.6, 1.1] | [5.3514386177062985, -2.1200000286102294, 9.399999618530273] | Stand-in trigger volume in front of Door_S_01 (south, X=0..2). |
| Trigger_Door_N_01 | [7.0, 4.6, 1.1] | [0.15143861770629918, -2.1200000286102294, 3.3999996185302734] | Stand-in trigger volume in front of Door_N_01 (north, X=6..8). |

Suggested POI cameras look down their empty **−Z** axis (Blender camera convention). After the Y-up export that is still the camera look axis in glTF.

## 7. Materials and emissive hierarchy

PBR metallic-roughness: BaseColor, Metallic, Roughness, tangent Normal, AO (glTF occlusion group), Emissive where needed. Distinct materials: `M_AsphaltWet`, `M_MetalPaint` / `M_MetalRusty` / `M_BlackMetal`, `M_Wood`, `M_WindowGlow` (night interior glass, **not** refractive transmission), `M_LanternPaper`, `M_Neon*` tubes, `M_Signage`, `M_Awning`, `M_Banner`, `M_Foliage` (cutout / mask, not blend).

Emissive strength hierarchy (Principled Emission Strength, plus `KHR_materials_emissive_strength`):

| Tier | Materials | Strength |
|---|---|---:|
| Main signs | `M_NeonRed/Cyan/Gold/Magenta/Green`, `M_Signage` | 8–14 |
| Ambient lamps | `M_LanternPaper`, `M_BulbWarm` | 4.5–5 |
| Accents | `M_WindowGlow`, `M_AdPlaceholder` | 1.6–2.5 |

Prefer cutout (`M_Foliage`) over blend. Awning / banner cloth use opaque shaders with backface culling off rather than alpha blend.

## 8. Runtime budget

- unique_meshes: **54**
- unique_triangles: **9192**
- showcase_instances_mesh: **213**
- showcase_triangles_instanced: **43804**
- hero_nodes: **232**
- hero_meshes: **56**
- hero_materials: **25**
- hero_MB: **24.6**
- runtime_nodes: **232**
- runtime_meshes: **56**
- runtime_materials: **25**
- runtime_MB: **5.15**
- extensions_hero: **['KHR_materials_emissive_strength', 'KHR_animation_pointer']**

The assembled unique-mesh count is intentionally light (stylized kit, instanced props). It is **well under** the 150k–300k triangle guidance; meshes were not inflated to hit that number. Repeated lanterns, stools, crates, and signs share mesh data. Material count stays under 30–50. Runtime textures are JPEG-compressed in `alley_runtime.glb`; hero keeps lossless/AUTO images. Source PNGs stay unsqueezed in `textures/`.

## 9. Environment

- Night HDR (required): `env/jiangni_night.exr (full pack; hook as IBL, not embedded)`
- Dusk HDR (optional): `env/jiangni_dusk.exr (full pack; hook as IBL, not embedded)`
- These are procedural lat-long EXRs (authoring / IBL). The glb itself does not embed the HDR; hook it as the Flutter Scene IBL / environment. Preview renders in the `.blend` use the night EXR plus preview-only area lights (those lights are **not** exported).

## 10. Overlaps (z-fighting)

- Inter-object coplanar pairs ≥ 0.01 m²: **0** (must be 0).
- Intra-mesh leftovers ≥ 0.01 m²: **0** — none
- Section 3.1 (kill z-fighting) was completed in a previous pass (14 m north facade, `SM_Wall_Corner_NW`, abutting roofs including `SM_RoofEave_2m`, punched door/window openings). This pass keeps those fixes and clears leftover shop-sign intra overlaps when possible.

## 11. Known limits

- Stylized vertical slice, not a 400+ piece city kit. Shop interiors are shallow false fronts, not walk-in rooms.
- No character skins, no rain VFX, no baked lightmaps.
- LOD: `alley_preview.glb` is the merchandising / far-view subset (architecture, signs, lanterns, helpers; clutter stripped). `alley_runtime.glb` is the default mobile load. There are no per-mesh LOD1/LOD2 groups inside a single file — unique + instanced cost is already mobile-light.
- Collision is a separate `collision_only.glb` (axis-aligned blocks + `Walkable_Ground`). It is a preview, not a polished navmesh.
- `KHR_animation_pointer` is required for the emissive pulse to play in a viewer. If a viewer ignores it, bind `Neon_Pulse_Driver.location.z` in Flutter or pulse `emissiveStrength` in code.
- Placeholder shop names (绛霓面馆, 夜巷烧烤, 阿棠茶铺, etc.) and ad posters are fictional. Do not treat them as real trademarks.
- Preview-only Blender lights and bloom compositor are not in the glb. Match the look with IBL + bloom in Flutter Scene.
- `JiangniAlley_Showcase.glb` keeps the **authoring orientation** (forward +X after Y-up) so existing framing in a test app still roughly matches; it does include the new names, helpers, and clips. Use `alley_runtime.glb` / `alley_hero.glb` for the commercial −Z-forward, origin-centered contract.

## 12. Section 9 acceptance checklist

| Item | Result | Notes |
|---|---|---|
| Near-camera z-fighting / coplanar overlaps ≥ 0.01 m² | PASS | inter_count=0, largest=0.0 |
| Normals / holes / black seams (builder-side) | PASS | Facades still use punched openings and abutting roofs from the previous fix; no flip of those meshes. |
| Name table + interactive node table | PASS | See sections 2–3 of this document. |
| Runtime size and triangle budget | PASS | runtime=5.15 MB (target < 15–25 MB); unique tris=9192; instanced tris=43804; materials=25 |
| ≥3 loop atmosphere clips playable in a glTF viewer | PASS | hero clips=['Cloth_Awning_Loop', 'Door_N_01_Open', 'Door_N_01_Close', 'Door_S_01_Open', 'Door_S_01_Close', 'Lantern_Sway_Loop', 'Neon_Pulse_Loop']; missing=[] |
| ≥2 door one-shots with hinge pivots | PASS | Door_S_01 / Door_N_01 origin at left jamb hinge; open is -95° inward around local Z. |
| Ad_Slot_* / POI_* / Spawn_* / Bounds_Scene present | PASS | missing=none; also Trigger_Door_* , Nav_Walkable, POI_WindowGlow, Cam_POI_* |
| Hero + Runtime glb + source + ASSET_NOTES.md + HDR | PASS | hero=25799028 B, runtime=5402012 B, hdr=env/jiangni_night.exr (full pack; hook as IBL, not embedded), blend=source/jiangni_night_market.blend (not in this repo; ask for the full pack) |
| No unauthorized trademarks; placeholder brands swappable | PASS | Shop names are fictional; ad panels use M_AdPlaceholder / T_AdPlaceholder_BaseColor.png. |

Rebuild:

```
blender -b -noaudio --python source/build_pack.py
```

Optional env vars: `JIANGNI_SKIP_RENDER=1`, `JIANGNI_SKIP_PREFABS=1`.
