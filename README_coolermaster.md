# Display Case — Cooler Master Build (PC #2)

Planning and reference for [`case_coolermaster.scad`](case_coolermaster.scad) (`v1`), a second top-mount OpenSCAD build for the **same 4.3" portrait LCD (`67 × 105 × 10 mm`)**, adapted to fit a **Cooler Master** tower CPU cooler on a second PC.

> **Do not break PC #1 ([`case.scad`](case.scad))**: [`case.scad`](case.scad) (`v6`, ANT Esports `50 × 120/118 mm` cooler) and its `case_v1.scad`–`case_v5.scad` history remain untouched. Iterate on the Cooler Master build in [`case_coolermaster.scad`](case_coolermaster.scad) using `case_coolermaster_v1.scad`, `case_coolermaster_v2.scad`, etc. before each edit.

---

## What Stays Identical to [`case.scad`](case.scad) (`v6`)

Reuse the exact verified screen, bezel, and retention geometry from [`case.scad`](case.scad) (`v6`):
- **4.3" Portrait LCD (`YB-TG480272C38C-BLG-W`)**: `scr_w = 67.0 mm`, `scr_h = 105.0 mm`, `scr_t = 10.0 mm`, `panel_t = 4.0 mm`, `tol = 0.4 mm` (`in_w = 67.4 mm`, `in_h = 105.4 mm`, `in_t = 10.4 mm`).
- **Separate 2-piece top-loaded design**: `base_mount()` + press-fit chamfered `top_frame()` (`lip_h = 2.5 mm`, `fit_tol = 0.2 mm`, `bezel_t = 2.4 mm`, `bezel_chamfer = 1.4 mm`, `corner_r = 2.5 mm`).
- **Symmetrical bezel without hiding active pixels**:
  - Viewing window: `win_w = 57.4 mm` × `win_h = 100.4 mm` (`bezel_lip = 2.5 mm` Left/Top/Bottom, `bezel_lip_right = 7.5 mm` Right).
  - Equal `9.9 mm` Left & Right outer bezels (`wall_left = 7.4 mm`, `wall_right = 2.4 mm`, `out_w = 77.2 mm`, `shroud_x = -2.5 mm`).
- **Screen retention**: stepped `3.5 mm` perimeter shelf (`shelf_h = 6.0 mm`), `snug_rib = 0.2 mm`, `flex_relief = 0.5 mm`, `hold_down = 0.3 mm`.
- **Cooling vents**: `5.0 mm` circular air vent holes (`air_spacing = 9.0 mm`) through the internal deck under the LCD, heatpipe chamber walls, and all 4 upper shroud walls (no dedicated wire hole; route cable through any side vent).

---

## New CPU Cooler: Cooler Master Measurements (from Reference Photos)

Observed from the two ruler reference photos of the Cooler Master heatsink:
- **Heatsink width (`cooler_w`)**: **`~52.0 mm`** (`0` to `5.2 cm` on ruler, measured from outer fin edge to the fan-side edge).
- **Heatsink length (`cooler_l`)**: **`~98.0 mm`** (`0` to `~9.8 cm` on ruler across the fin stack).
- **Copper heatpipes**: **6 exposed copper tips** (3 on each side in a staggered V/diagonal layout around the embossed `COOLER MASTER` center logo).
- **Top plate profile**:
  - The two corners away from the fan have large **45° chamfered corners**.
  - On the fan side, a **black plastic fan bracket/shroud** clips onto the front and rear fin edges (keep the fan side and bracket corners clear when designing the fin grip skirt and clips).
- **Key geometric difference vs [`case.scad`](case.scad)**:
  - Unlike the `120 / 118 mm` ANT Esports cooler (which was longer than the `105.4 mm` LCD pocket), this **`~98 mm` Cooler Master heatsink is shorter than the `105.4 mm` LCD pocket** (`out_l >= 110.2 mm`).
  - Therefore, the transition below the LCD tray deck (`z = grip_depth .. grip_depth + pipe_h`) will need to **flare outward in both `X` (`~52 → 77.2 mm`) and `Y` (`~98 → 110.2 mm`)** instead of using `out_l = cap_l`.

---

## Open Checks Before Generating `case_coolermaster.scad`

When resuming in a new chat, confirm these quick details:
1. **Exposed copper pipe height (`pipe_h`)**: measure how many mm the tallest copper heatpipe tip sticks up above the top silver plate (e.g., `10 mm` or `12 mm`).
2. **Exact fin stack length (`cooler_l`) & width (`cooler_w`)**: verify `98.0 mm` × `52.0 mm` (and whether the 92 mm/100 mm fan bracket tabs on the `-Y` / `+Y` ends require shifting the clip strip positions away from the fan-side edge).
3. **Orientation in PC #2**: confirm which side faces the case glass panel (front `-Y`) and whether the fan sits on the right (`+X`) or left (`-X`) so `fan_clearance_right` / `fan_clearance_left` matches.

---

## OpenSCAD Workflow (Same as [`README.md`](README.md))
- Install OpenSCAD from [openscad.org/downloads.html](https://openscad.org/downloads.html).
- Use `F5` (Preview), `F6` (Render), `F7` (Export STL) with `view_mode = "print_layout"`, `"base_only"`, or `"frame_only"`.
