# Display Case — 4.3" Portrait LCD Top-Mount for CPU Cooler

Parametric OpenSCAD enclosure ([`case.scad`](case.scad)) for mounting a **4.3" portrait IPS LCD (`67 × 105 × 10 mm`)** flat on top of a single-tower **120 mm CPU air cooler heatsink**, styled after the **Gamdias Boreas M2-61L** integrated LCD shroud.

It is a **two-piece, top-loaded design**:
1. **`base_mount()`** — snaps onto the CPU cooler fin stack, clears the exposed copper heatpipes, supports the LCD perimeter, and vents heat on all sides.
2. **`top_frame()`** — separate press-fit, chamfered top bezel that drops on after the display is seated to hide its non-active borders and lock it in Z.

---

## Hardware & Measured Dimensions

### 4.3" LCD Module (`YB-TG480272C38C-BLG-W` / `480×272`)
- **Outer outline**: `67.0 × 105.0 × 10.0 mm` in portrait orientation (`scr_w = 67.0`, `scr_h = 105.0`, `scr_t = 10.0`)
- **Active display area**: `53.86 × 95.04 mm` (offset slightly right-of-center in dead border due to COF flex on `+X`)
- **Panel edge thickness**: `~4.0 mm` (`panel_t = 4.0`); rear driver PCB + capacitors occupy one portion of the back up to `10.0 mm` total thickness
- **Right (`+X`) border**: wider white rim + blue glass strip + protruding orange COF flex tab (`flex_relief = 0.5 mm`)
- **Fit tolerance**: `tol = 0.4 mm` (`in_w = 67.4 mm`, `in_h = 105.4 mm`, `in_t = 10.4 mm`)

### CPU Cooler Heatsink (ANT Esports Single-Tower 120 mm)
- **Width (`X`, left-to-right)**: `cooler_w = 50.0 mm` (120 mm fan is clipped flush on the right `+X` face)
- **Length (`Y`, front-to-back)**: stepped fin profile — **`120.0 mm` at the outer edges** (`cooler_l = 120.0`) and **`118.0 mm` in the recessed `27.0 mm`-wide middle** (`cooler_l_mid = 118.0`, `cooler_mid_w = 27.0`)
- **Exposed copper heatpipe tips**: `pipe_h = 10.0 mm` above the top aluminum plate (12 tips from 6 U-pipes)
- **Fin grip depth**: `grip_depth = 8.0 mm`

---

## Design Architecture & Key Details ([`case.scad`](case.scad))

### Coordinate Convention
- **`X` axis**: Portrait screen width (`67 mm`) / heatsink width (`50 mm`). `-X` = Left (toward motherboard VRM), `+X` = Right (120 mm fan / RAM side, orange flex edge).
- **`Y` axis**: Portrait screen length (`105 mm`) / heatsink length (`120 / 118 mm`). `-Y` = Front (toward side glass / GPU), `+Y` = Rear.
- **`Z` axis**: Vertical height. `z = 0..8 mm` grips heatsink fins, `z = 8..18 mm` clears `10 mm` copper pipes, `z = 18..20.4 mm` is the `2.4 mm` divider deck (`cap_h = 20.4 mm`), `z = 20.4..30.8 mm` is the LCD tray.

### Symmetrical Bezel Without Hiding Active Pixels
Because the LCD's active pixels sit closer to the left edge (`-X`) and have a wider dead border + COF flex on the right (`+X`):
- **Viewing window**: `win_w = 57.4 mm` × `win_h = 100.4 mm` (`bezel_lip = 2.5 mm` on Left/Top/Bottom, `bezel_lip_right = 7.5 mm` on Right)
- **Symmetrical outer Left/Right bezels (`9.9 mm` each)**: kept `wall_right = 2.4 mm` (`7.5 + 2.4 = 9.9 mm`) and widened only the left wall to `wall_left = 7.4 mm` (`2.5 + 7.4 = 9.9 mm`), giving `out_w = 77.2 mm`, `out_l = 125.2 mm`, and `shroud_x = -2.5 mm` centered on the viewing window.
- **Top/Bottom bezels**: `12.4 mm` each (`(125.2 - 100.4) / 2`).

### Cooler Mounting & Snap Clips
- **Width-side walls only (`-Y` / `+Y`)** below `z = 18.0 mm`: both `120 mm` length sides (`-X` / `+X`) are completely open for heatsink exhaust airflow and 120 mm fan clearance.
- **Fan clip clearance**: `fan_clearance_right = true` trims the rightmost corner (`x > cooler_w / 2 - 2.5`) of the lower `8 mm` skirt.
- **5 snap-fit fin clip strips per side** (`10` clips total): `1.2 mm` relief slots at `x = -22.5, -13.5, -4.5, 4.5, 13.5` divide each width wall into 5 spring tabs (`x = -18, -9, 0, +9, +18`). The middle 3 strips (`-9, 0, +9`) step inward `1.0 mm` to match the `118 mm` middle fins, while the outer 2 strips (`-18, +18`) match the `120 mm` outer edges.

### Display Retention & Cooling Vents
- **Stepped LCD seat**: `shelf_w = 3.5 mm`, `shelf_h = 6.0 mm` supports all 4 edges of the `4.0 mm` panel rim while leaving a full-depth center well for the driver PCB and capacitors.
- **X/Y/Z locking**: `snug_rib = 0.2 mm` side alignment ribs in the upper seat + `hold_down = 0.3 mm` downward rim on `top_frame()` (`lip_h = 2.5 mm`, `fit_tol = 0.2 mm`).
- **5.0 mm circular air vent holes (`air_spacing = 9.0 mm`)**: across the internal deck under the LCD, on the front/rear heatpipe walls (`z = 13.0 mm`), and on **all four sides** (`-X`, `+X`, `-Y`, `+Y`) of the upper shroud (`tray_vent_z = 3.9 mm`). No dedicated wire hole; route wires through any side vent or adjust as needed.

---

## How to Use (OpenSCAD → STL)

1. **Install OpenSCAD**: Download and install it from [openscad.org/downloads.html](https://openscad.org/downloads.html) (macOS, Windows, Linux).
2. **Open [`case.scad`](case.scad)** in OpenSCAD.
3. **Open the Customizer** (*Window → uncheck Hide Customizer* if not visible) to tweak any dimensions or choose `view_mode`:
   - `"print_layout"` *(default)*: places `base_mount()` and flipped `top_frame()` side-by-side flat on the build plate.
   - `"base_only"` / `"frame_only"`: isolate each piece to export separate STLs.
   - `"exploded"` / `"assembly"`: preview fit; enable `show_mockup = true` to show the translucent heatsink, 120 mm fan, 12 copper heatpipe tips, and LCD + active area.
4. **Preview**: Press **`F5`** (*Design → Preview*) for a fast interactive view.
5. **Render**: Press **`F6`** (*Design → Render*) and wait for the CSG mesh to finish rendering (required before exporting).
6. **Export STL**: Press **`F7`** (*File → Export → Export as STL...*) to save the rendered `.stl` file for your slicer (Bambu Studio, OrcaSlicer, PrusaSlicer, Cura).

### Optional CLI Export
If `openscad` is on your `PATH`, you can export both parts directly from the terminal:
```sh
openscad -o base_mount.stl -D 'view_mode="base_only"' case.scad
openscad -o top_frame.stl  -D 'view_mode="frame_only"' case.scad
```

## Printing & Assembly
- **`top_frame()`**: prints face-down (`print_layout` / `frame_only`) with **zero supports**.
- **`base_mount()`**: enable **build-plate-only supports** under the open `z = 18.0 mm` underside between the `-Y` and `+Y` legs.
- **Assembly order**: snap `base_mount()` onto the CPU cooler fins, drop the 4.3" LCD in from the top (routing wires out any side vent), then press `top_frame()` down over the stepped perimeter collar.

---

## Repository Files & Versioning Convention

> **Rule for future edits (human or AI):**
> [`case.scad`](case.scad) is always the active/latest design. Before making any new change to [`case.scad`](case.scad), **archive the previous [`case.scad`](case.scad) as `case_v<N>.scad`** and increment the version comment at the top of [`case.scad`](case.scad).

| File | Description |
| :--- | :--- |
| [`case.scad`](case.scad) | **Latest (`v6`)** — `bezel_lip_right = 7.5 mm`, symmetrical `9.9 mm` L/R bezels (`wall_left = 7.4 mm`, `wall_right = 2.4 mm`), dedicated wire hole removed, `5 mm` air vents on all 4 upper sides |
| [`case_v5.scad`](case_v5.scad) | `v5` — `+2 mm` right bezel (`7.5 mm`) & symmetrical `9.9 mm` L/R bezels with left wire hole + internal wire-bend relief |
| [`case_v4.scad`](case_v4.scad) | `v4` — `wall_left = 5.4 mm`, `wall_right = 5.4 mm` (`7.9 mm` left / `10.9 mm` right) |
| [`case_v3.scad`](case_v3.scad) | `v3` — `10.9 mm` symmetrical L/R bezels (`wall_left = 8.4 mm`, `wall_right = 5.4 mm`) + wire-bend pocket & active-area mockup |
| [`case_v2.scad`](case_v2.scad) | `v2` — first `10.9 mm` symmetrical bezel pass (`bezel_extra_right = 3.0 mm`) |
| [`case_v1.scad`](case_v1.scad) | `v1` — stepped `120 / 118 mm` cooler profile with 5 snap-clip strips per width side, `bezel_lip = 2.5 mm`, `bezel_lip_right = 5.5 mm` |
| `case.3mf`, `casev2.3mf` | Exported 3MF slicer/print files |
| `case_BKP1.scad`, `case copy.scad`, `case copy.txt` | Earlier manual backups |
