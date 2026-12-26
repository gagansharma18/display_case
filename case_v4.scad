// ======================================================
// 4.3" Flat Portrait LCD Top-Mount for CPU Cooler (in mm)
// Styled after Gamdias Boreas M2-61L integrated LCD shroud
// Separate Base Shroud + Press-Fit Top Bezel Frame
// Version: v4 (previous versions archived as case_v1.scad .. case_v3.scad)
// ======================================================

/* [View & Export Mode] */
// "print_layout" = 2 separate printable parts; "exploded" / "assembly" = fit preview
view_mode = "print_layout"; // [print_layout, exploded, assembly, base_only, frame_only]
// Show translucent heatsink, fan, copper pipes, and LCD for fit check
show_mockup = false;

/* [Screen Dimensions (Portrait Orientation)] */
scr_w = 67.0;          // Width in portrait orientation (X)
scr_h = 105.0;         // Length/height in portrait orientation (Y)
scr_t = 10.0;          // Total thickness including back PCB & components (Z)
panel_t = 4.0;         // LCD panel edge thickness (creates stepped support seat)
tol = 0.4;             // Fit tolerance (total clearance)
snug_rib = 0.2;        // Small inward alignment ribs in upper seat (0 = none)

/* [Top Frame Border Hiding & Retention (mm)] */
bezel_lip = 2.5;       // Screen overlap on Left (-X), Top (+Y), and Bottom (-Y) borders
bezel_lip_right = 5.5; // Wider screen overlap on Right (+X) to hide blue glass + orange flex
bezel_extra_right = 3.0; // Extra outer width added ONLY on Right (+X) bezel (Left stays 7.9mm)
flex_relief = 1.2;     // Inner pocket relief on Right (+X) for protruding orange flex tab
hold_down = 0.35;      // Downward retaining step on top frame to prevent Z rattle

/* [CPU Cooler Heatsink Dimensions] */
cooler_w = 50.0;       // Heatsink width (X, left-to-right)
cooler_l = 120.0;      // Heatsink length at outer edges (Y, front-to-back)
cooler_l_mid = 118.0;  // Heatsink length in the recessed middle section (Y)
cooler_mid_w = 27.0;   // Width of the recessed 118mm middle section (X)
pipe_h = 10.0;         // Exposed copper heatpipe height above top plate
grip_depth = 8.0;      // How far down the width walls grip the heatsink fins
// Trim right (+X) corner of lower skirt to clear the 120mm fan wire clips
fan_clearance_right = true;
// Shift screen/shroud X offset (0 = centered on heatsink; 8.5 = flush left, over fan)
screen_offset_x = 0.0;

/* [Heatsink Fin Snap Clips (on all 50mm Width Strips)] */
fin_clip_depth = 1.0;  // How far each clip hooks into the cooler fin gap
fin_clip_w = 5.5;      // Width of each snap-fit clip tab
fin_clip_z = 3.5;      // Center height from bottom of grip wall (4.5mm below top plate)

/* [Circular Airflow Holes & Wire Routing] */
air_hole_d = 5.0;      // Diameter of circular airflow holes
air_spacing = 9.0;     // Center-to-center hole spacing
wire_hole_d = 5.0;     // Wire exit hole diameter (on left side, -X)
wire_hole_y = -10.0;   // Wire hole Y offset from center (- = toward front, matches PCB)

/* [Structure & Top Frame Settings] */
wall = 2.4;            // Wall and divider deck thickness
bezel_t = 2.4;         // Top frame face thickness
bezel_chamfer = 1.4;   // Top outer 45-deg bevel (Boreas M2-61L style)
lip_h = 2.5;           // Press-fit rabbet lip height for separate top frame
fit_tol = 0.2;         // Top-frame-to-base press-fit clearance
corner_r = 2.5;        // Outer corner fillet radius
$fn = 48;

// Calculated dimensions
in_w = scr_w + tol;
in_h = scr_h + tol;
in_t = scr_t + tol;

cap_w = cooler_w + wall * 2 + tol;
cap_l = cooler_l + wall * 2 + tol;
cap_h = pipe_h + grip_depth + wall;

// Viewing window dimensions (unchanged so screen is never hidden)
win_w = in_w - bezel_lip - bezel_lip_right;
win_h = in_h - bezel_lip * 2;
win_x_rel = (bezel_lip - bezel_lip_right) / 2;

// Left bezel = 7.9mm (wall 5.4mm); Right bezel = 10.9mm (+3mm extra on right only, wall 5.4mm)
bezel_left_w = bezel_lip_right + wall;
bezel_right_w = bezel_lip_right + wall + bezel_extra_right;
wall_left = bezel_left_w - bezel_lip;
wall_right = bezel_right_w - bezel_lip_right;

// Full-length unified shroud footprint centered symmetrically on walls around LCD
out_w = in_w + wall_left + wall_right;
out_l = max(cap_l, in_h + wall * 2);
shroud_x = screen_offset_x + (wall_right - wall_left) / 2;
win_x_in_frame = (screen_offset_x + win_x_rel) - shroud_x;
pocket_x_in_frame = screen_offset_x - shroud_x;

// Front/rear plenum depth between inner LCD wall and outer shroud wall
plenum_l = (out_l / 2 - wall) - (in_h / 2 + wall);
plenum_y = in_h / 2 + wall + plenum_l / 2;

// 45-degree printable flare height from cooler cap to shroud (stays above fan when fan_clearance_right is true)
flare_dx = max(abs(shroud_x) + (out_w - cap_w) / 2, 0);
flare_min_z = fan_clearance_right ? (grip_depth + 0.2) : 1.0;
flare_z = max(flare_min_z, pipe_h + grip_depth - flare_dx);

// Stepped LCD support shelf inside pocket (supports outer rim while clearing back PCB)
shelf_w = 3.5;
shelf_h = max(0, scr_t - panel_t);

// Vent vertical center inside screen tray (below LCD panel, in PCB air cavity)
tray_vent_z = min(in_t - lip_h - air_hole_d / 2 - 1.5, max(air_hole_d / 2 + 1.5, 4.0));

// ------------------------------------------------------
// Helpers
// ------------------------------------------------------
module rounded_rect(w, l, r) {
    r_clamped = min(r, min(w, l) / 2 - 0.1);
    if (r_clamped > 0.1) {
        offset(r = r_clamped)
            square([w - r_clamped * 2, l - r_clamped * 2], center = true);
    } else {
        square([w, l], center = true);
    }
}

module rounded_prism(w, l, h, r) {
    linear_extrude(height = h)
        rounded_rect(w, l, r);
}

// Snap-in fin clip profile (protrudes in +Y, width along X)
module fin_clip_tab(w, depth, z_center) {
    rotate([90, 0, 90])
        linear_extrude(height = w, center = true)
        polygon([
            [-0.2, z_center - 2.0],
            [depth, z_center - 0.5],
            [depth, z_center + 0.5],
            [-0.2, z_center + 1.2]
        ]);
}

// Symmetric index count for hole grids
function hole_count_half(span, margin, hole_d, spacing) =
    max(0, floor(((span - margin) / 2 - hole_d / 2) / spacing));

// ------------------------------------------------------
// Part 1: Base Mount (Width-Side Cooler Walls + Clips + Flat Portrait Tray)
// ------------------------------------------------------
module base_mount() {
    heatpipe_vent_z = grip_depth + pipe_h / 2;

    nx_deck = hole_count_half(cooler_w, 6, air_hole_d, air_spacing);
    ny_deck = hole_count_half(min(cooler_l, in_h), 6, air_hole_d, air_spacing);

    nx_cap_y = hole_count_half(cooler_w, 6, air_hole_d, air_spacing);

    nx_tray = hole_count_half(in_w, 8, air_hole_d, air_spacing);
    ny_tray = hole_count_half(in_h, 8, air_hole_d, air_spacing);

    x_min_ext = min(-cap_w / 2, shroud_x - out_w / 2);
    x_max_ext = max(cap_w / 2, shroud_x + out_w / 2);

    union() {
        difference() {
            union() {
                // Lower cooler cap body (trimmed to width-side walls below deck)
                rounded_prism(cap_w, cap_l, cap_h, corner_r);

                // 45-degree printable transition flare along full shroud length
                hull() {
                    translate([0, 0, flare_z])
                        rounded_prism(cap_w, out_l, 0.1, corner_r);
                    translate([shroud_x, 0, pipe_h + grip_depth])
                        rounded_prism(out_w, out_l, 0.1, corner_r);
                }

                // Full-length upper shroud body (up to bezel rabbet step)
                translate([shroud_x, 0, pipe_h + grip_depth])
                    rounded_prism(out_w, out_l, wall + in_t - lip_h, corner_r);

                // Stepped perimeter collar for flush press-fit top frame
                translate([shroud_x, 0, cap_h + in_t - lip_h])
                    rounded_prism(
                        out_w - wall,
                        out_l - wall,
                        lip_h,
                        max(0.5, corner_r - wall / 2)
                    );
            }

            // 1. Pocket for CPU cooler heatsink fins (120mm edges, 118mm middle) + 10mm exposed copper pipes
            translate([-(cooler_w + tol) / 2, -(cooler_l + tol) / 2, -0.1])
                cube([cooler_w + tol, cooler_l + tol, pipe_h + grip_depth + 0.1]);

            // 1a. Keep walls on the 50mm width sides (-Y / +Y) ONLY; open both 120mm airflow/fan sides (-X / +X)
            translate([x_min_ext - 1.0, -(cooler_l + tol) / 2, -0.1])
                cube([x_max_ext - x_min_ext + 2.0, cooler_l + tol, pipe_h + grip_depth + 0.1]);

            // 1b. Clearance on right (+X) corner of lower skirt for 120mm fan wire clips
            if (fan_clearance_right) {
                translate([cooler_w / 2 - 2.5, -cap_l / 2 - 1.0, -0.1])
                    cube([cap_w, cap_l + 2.0, grip_depth + 0.1]);
            }

            // 1c. Spring-tab relief slots dividing width walls into 5 flexible clip strips
            slot_h = max(grip_depth + 2.0, pipe_h + grip_depth - 2.5);
            for (slot_x = [-22.5, -13.5, -4.5, 4.5, 13.5]) {
                translate([slot_x - 0.6, -out_l / 2 - 0.5, -0.1])
                    cube([1.2, (out_l - cooler_l) / 2 + 2.5, slot_h + 0.1]);
                translate([slot_x - 0.6, cooler_l / 2 - 1.5, -0.1])
                    cube([1.2, (out_l - cooler_l) / 2 + 2.5, slot_h + 0.1]);
            }

            // 1d. Slight outer flex relief on spring-tab hinges above fin grip (z = grip_depth .. slot_h)
            if (slot_h > grip_depth) {
                for (sy = [-1, 1]) {
                    translate([-22.5, sy * (out_l / 2 - 0.3) - 0.5, grip_depth])
                        cube([45.0, 1.0, slot_h - grip_depth]);
                }
            }

            // 2. Stepped portrait LCD seat (upper gap supports panel rim; lower well clears PCB)
            translate([screen_offset_x - in_w / 2, -in_h / 2, cap_h + shelf_h])
                cube([in_w, in_h, in_t - shelf_h + 0.5]);
            translate([screen_offset_x - (in_w - shelf_w * 2) / 2, -(in_h - shelf_w * 2) / 2, cap_h])
                cube([in_w - shelf_w * 2, in_h - shelf_w * 2, shelf_h + 0.5]);

            // 2a. Wire channel gap through left (-X) support shelf + bend relief in widened left wall
            if (shelf_h > 0) {
                translate([screen_offset_x - in_w / 2 - 0.1, wire_hole_y - 7.0, cap_h - 0.1])
                    cube([shelf_w + 0.5, 14.0, shelf_h + 0.2]);
            }
            if (wall_left > wall + 0.5) {
                // Keep a clean 2.4mm outer wall at the 5mm wire hole; hollow inside so wires don't push LCD
                translate([shroud_x - out_w / 2 + wall, wire_hole_y - 7.0, cap_h])
                    cube([wall_left - wall + 0.5, 14.0, min(in_t - lip_h - 0.5, shelf_h + 1.5)]);
            }

            // 2b. Shallow upper-edge relief on Right (+X) for protruding orange flex tab
            if (flex_relief > 0) {
                translate([screen_offset_x + in_w / 2 - 0.1, -18, cap_h + in_t - 4.5])
                    cube([flex_relief + 0.1, 36, 5.0]);
            }

            // 3. Front & rear airflow plenum pockets (lightweight + thermal exhaust path)
            if (plenum_l > 1.5) {
                for (sy = [-1, 1]) {
                    translate([screen_offset_x - in_w / 2, sy * plenum_y - plenum_l / 2, cap_h])
                        cube([in_w, plenum_l, in_t + 0.5]);
                }
            }

            // 4. 5mm circular airflow holes through cooler cap deck (under LCD + plenums)
            for (ix = [-nx_deck : 1 : nx_deck]) {
                for (iy = [-ny_deck : 1 : ny_deck]) {
                    translate([ix * air_spacing, iy * air_spacing, pipe_h + grip_depth - 0.5])
                        cylinder(d = air_hole_d, h = wall + 1.0);
                }
                if (plenum_l >= air_hole_d + 0.6) {
                    for (sy = [-1, 1]) {
                        translate([ix * air_spacing, sy * plenum_y, pipe_h + grip_depth - 0.5])
                            cylinder(d = air_hole_d, h = wall + 1.0);
                    }
                }
            }

            // 5. 5mm circular airflow holes on front & rear (50mm width) heatpipe walls
            for (ix = [-nx_cap_y : 1 : nx_cap_y]) {
                translate([ix * air_spacing, -out_l / 2 - 0.5, heatpipe_vent_z])
                    rotate([-90, 0, 0])
                    cylinder(d = air_hole_d, h = (out_l - cooler_l) / 2 + 1.5);
                translate([ix * air_spacing, cooler_l / 2 - 0.5, heatpipe_vent_z])
                    rotate([-90, 0, 0])
                    cylinder(d = air_hole_d, h = (out_l - cooler_l) / 2 + 1.5);
            }

            // 6. 5mm circular airflow holes in upper shroud (front & rear, through plenums + shelf)
            for (ix = [-nx_tray : 1 : nx_tray]) {
                translate([screen_offset_x + ix * air_spacing, -out_l / 2 - 0.5, cap_h + tray_vent_z])
                    rotate([-90, 0, 0])
                    cylinder(d = air_hole_d, h = (out_l - in_h) / 2 + shelf_w + 1.0);
                translate([screen_offset_x + ix * air_spacing, in_h / 2 - shelf_w - 0.5, cap_h + tray_vent_z])
                    rotate([-90, 0, 0])
                    cylinder(d = air_hole_d, h = (out_l - in_h) / 2 + shelf_w + 1.0);
            }

            // 7. 5mm circular airflow holes in upper shroud right wall (+X, through shelf)
            for (iy = [-ny_tray : 1 : ny_tray]) {
                translate([screen_offset_x + in_w / 2 - shelf_w - 0.5, iy * air_spacing, cap_h + tray_vent_z])
                    rotate([0, 90, 0])
                    cylinder(d = air_hole_d, h = wall_right + shelf_w + 1.0);
            }

            // 8. 5mm circular wire exit hole on the left side (-X) of the screen tray
            translate([shroud_x - out_w / 2 - 0.5, wire_hole_y, cap_h + tray_vent_z])
                rotate([0, 90, 0])
                cylinder(d = wire_hole_d, h = wall_left + 1.0);
        }

        // 9. Middle heatsink step (118mm vs 120mm edges) + snap-fit fin clips on ALL 5 strips
        mid_step_y = max(0, (cooler_l - cooler_l_mid) / 2);
        if (mid_step_y > 0) {
            for (cx = [-9.0, 0.0, 9.0]) {
                // Inner shim matching the recessed 118mm middle fin profile (width 7.8mm per strip)
                translate([cx - 3.9, -(cooler_l + tol) / 2 - 0.2, 0])
                    cube([7.8, mid_step_y + 0.2, grip_depth]);
                translate([cx - 3.9, (cooler_l_mid + tol) / 2, 0])
                    cube([7.8, mid_step_y + 0.2, grip_depth]);
            }
        }

        // Clips on outer 120mm edge strips (-18, +18) and middle 118mm strips (-9, 0, +9)
        for (cx = [-18.0, 18.0]) {
            translate([cx, -(cooler_l + tol) / 2, 0])
                fin_clip_tab(fin_clip_w, fin_clip_depth, fin_clip_z);
            translate([cx, (cooler_l + tol) / 2, 0])
                mirror([0, 1, 0])
                fin_clip_tab(fin_clip_w, fin_clip_depth, fin_clip_z);
        }
        for (cx = [-9.0, 0.0, 9.0]) {
            translate([cx, -(cooler_l_mid + tol) / 2, 0])
                fin_clip_tab(fin_clip_w, fin_clip_depth, fin_clip_z);
            translate([cx, (cooler_l_mid + tol) / 2, 0])
                mirror([0, 1, 0])
                fin_clip_tab(fin_clip_w, fin_clip_depth, fin_clip_z);
        }

        // 10. Snug alignment ribs in upper LCD seat to eliminate X/Y movement
        if (snug_rib > 0) {
            rib_h = max(1.0, in_t - shelf_h - 0.6);
            rib_w = 3.0;
            for (sy = [-1, 1]) {
                // Left & Right wall ribs (avoiding flex relief and wire channel)
                translate([screen_offset_x - in_w / 2, sy * 32 - rib_w / 2, cap_h + shelf_h])
                    cube([snug_rib, rib_w, rib_h]);
                translate([screen_offset_x + in_w / 2 - snug_rib, sy * 32 - rib_w / 2, cap_h + shelf_h])
                    cube([snug_rib, rib_w, rib_h]);
            }
            for (sx = [-1, 1]) {
                // Front & Rear wall ribs
                translate([screen_offset_x + sx * 18 - rib_w / 2, -in_h / 2, cap_h + shelf_h])
                    cube([rib_w, snug_rib, rib_h]);
                translate([screen_offset_x + sx * 18 - rib_w / 2, in_h / 2 - snug_rib, cap_h + shelf_h])
                    cube([rib_w, snug_rib, rib_h]);
            }
        }
    }
}

// ------------------------------------------------------
// Part 2: Separate Snap/Press-Fit Top Frame (Hides Screen Borders)
// ------------------------------------------------------
module top_frame() {
    ch = min(bezel_chamfer, bezel_t - 0.4);

    difference() {
        union() {
            difference() {
                union() {
                    // Outer locating skirt engaging the base's stepped collar
                    rounded_prism(out_w, out_l, lip_h + 0.1, corner_r);

                    // Lower vertical band of top frame
                    if (bezel_t - ch > 0) {
                        translate([0, 0, lip_h])
                            rounded_prism(out_w, out_l, bezel_t - ch + 0.05, corner_r);
                    }

                    // Sleek 45-degree chamfered top outer perimeter
                    if (ch > 0) {
                        hull() {
                            translate([0, 0, lip_h + bezel_t - ch])
                                rounded_prism(out_w, out_l, 0.05, corner_r);
                            translate([0, 0, lip_h + bezel_t - 0.05])
                                rounded_prism(
                                    out_w - ch * 2,
                                    out_l - ch * 2,
                                    0.05,
                                    max(0.5, corner_r - ch)
                                );
                        }
                    }
                }

                // Inner skirt clearance around the base's stepped collar
                translate([0, 0, -0.1])
                    rounded_prism(
                        out_w - wall + fit_tol,
                        out_l - wall + fit_tol,
                        lip_h + 0.1,
                        max(0.5, corner_r - wall / 2)
                    );
            }

            // Downward hold-down rim around LCD border (aligned to LCD pocket) to lock display vertically
            if (hold_down > 0) {
                translate([pocket_x_in_frame - (in_w - 0.6) / 2, -(in_h - 0.6) / 2, lip_h - hold_down])
                    cube([in_w - 0.6, in_h - 0.6, hold_down + 0.1]);
            }
        }

        // Portrait LCD viewing window (hides white bezel + right-side blue/flex border)
        translate([win_x_in_frame - win_w / 2, -win_h / 2, -0.1])
            cube([win_w, win_h, lip_h + bezel_t + 0.2]);
    }
}

// ------------------------------------------------------
// Optional Fit Mockup (Heatsink, Fan, Copper Pipes, 4.3" LCD)
// ------------------------------------------------------
module hardware_mockup() {
    // Heatsink fin stack (50mm wide: 120mm at outer edges, 118mm in middle)
    %union() {
        translate([-cooler_w / 2, -cooler_l / 2, -20])
            cube([(cooler_w - cooler_mid_w) / 2, cooler_l, 20 + grip_depth]);
        translate([cooler_mid_w / 2, -cooler_l / 2, -20])
            cube([(cooler_w - cooler_mid_w) / 2, cooler_l, 20 + grip_depth]);
        translate([-cooler_mid_w / 2, -cooler_l_mid / 2, -20])
            cube([cooler_mid_w, cooler_l_mid, 20 + grip_depth]);
    }

    // 120mm fan clipped on the right (+X) side of heatsink
    %translate([cooler_w / 2, -60, -112 + grip_depth])
        cube([25, 120, 120]);

    // 12 exposed copper heatpipe tips (6 U-pipes, 10mm tall)
    %for (px = [-13, 0, 13]) {
        for (py = [-44, -32, 32, 44]) {
            translate([px, py, grip_depth])
                cylinder(d = 6.0, h = pipe_h);
        }
    }

    // 4.3" Portrait LCD module (67 x 105 x 10 mm) + active display area (53.86 x 95.04 mm)
    %translate([screen_offset_x - scr_w / 2, -scr_h / 2, cap_h])
        cube([scr_w, scr_h, scr_t]);
    %translate([screen_offset_x - scr_w / 2 + 3.9, -95.04 / 2, cap_h + scr_t])
        color("DeepSkyBlue", 0.5) cube([53.86, 95.04, 0.2]);
}

// ------------------------------------------------------
// Render Selection
// ------------------------------------------------------
if (view_mode == "assembly") {
    color("DimGray") base_mount();
    color("LightSlateGray")
        translate([shroud_x, 0, cap_h + in_t - lip_h])
        top_frame();
    if (show_mockup) hardware_mockup();
} else if (view_mode == "exploded") {
    color("DimGray") base_mount();
    color("LightSlateGray")
        translate([shroud_x, 0, cap_h + in_t + 22])
        top_frame();
    // Show LCD dropping in from top between base and separate bezel frame
    translate([screen_offset_x - scr_w / 2, -scr_h / 2, cap_h + 11])
        color("Silver", 0.85) cube([scr_w, scr_h, scr_t]);
} else if (view_mode == "print_layout") {
    color("DimGray") base_mount();
    // Separate bezel top frame flipped upside down so top face prints flat on bed
    color("LightSlateGray")
        translate([max(cap_w / 2, shroud_x + out_w / 2) + out_w / 2 + 12, 0, lip_h + bezel_t])
        rotate([0, 180, 0])
        top_frame();
} else if (view_mode == "base_only") {
    color("DimGray") base_mount();
} else if (view_mode == "frame_only") {
    color("LightSlateGray")
        translate([0, 0, lip_h + bezel_t])
        rotate([0, 180, 0])
        top_frame();
}
