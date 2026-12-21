// Parametric Dock insert for a pedestal dish. All dimensions are millimetres.
// Table is z = 0, x runs along the long side, and y across the short side.
//
// For a different dish, measure the hollow foot and change these values below:
//   open_l/open_w  inside length and width of the foot opening at the rim
//   depth_mid      rim-to-ceiling depth at the centre
//   depth_end      rim-to-ceiling depth near each short end
//   wall           foot rim width (outside minus inside opening, divided by two)
//   gap            height of the rim above the table
// Also update open_r if the opening corners are rounded differently. Re-export and test `part="fit"`
// before printing the tray. The insert stands on the table inside the hollow foot.
//
// Export printable parts from this file:
//   openscad -D 'part="tray"' -o stl/tray.stl dock.scad
//   openscad -D 'part="lid"'  -o stl/lid.stl dock.scad
//   openscad -D 'part="fit"'  -o stl/fit.stl dock.scad
// The measure kit is separate: openscad -o stl/measure.stl measure.scad.
// `part="lid"` is oriented for printing; `part="lid_view"` keeps the installed orientation.
// `build_viewer.sh` exports the individual pieces used by the interactive assembly guide.

part = "assembly";
$fn = 48;

// ---- the dish (opening and ends measured with the printed ruler; centre height from the v1 tower test) ----
gap = 0;            // rim height above the table: the rim sits flush (taller pads later just need more felt)
open_l = 160;       // hollow opening at the rim, inside edge to inside edge
open_w = 70;
open_r = 10;        // ESTIMATE: plan corner radius of the opening
// The v1 tower (top 35.0 mm) held the rim 3.5 mm up, so the ceramic over the centre is 31.5 mm above the
// table. The ruler read 35 there, so its readings ran ~3.5 high; the ends get the same correction.
depth_mid = 31.5;   // rim to ceiling at the centre (the top is curved, so the middle hangs lower)
depth_end = 34.5;   // rim to ceiling, near the short ends
fillet = 10;        // ESTIMATE: where the hollow's walls curve into the ceiling
wall = 14;          // rim width

function ceil_z(x) = gap + depth_mid + (depth_end - depth_mid) * pow(x / (open_l / 2), 2);

// ---- the insert ----
clear = 5;                      // air between tray and ceramic wall on every side (light escapes here)
tray_l = open_l - 2 * clear;    // 150
tray_w = open_w - 2 * clear;    // 60
tray_r = 8;
t = 1.6;                        // wall and floor thickness
tray_h = 22;
strip_w = 8;  strip_t = 2.2;    // COB strip on the inside of the wall, shining out through the slots
slot_z0 = t + 1;  slot_h = 6;  slot_len = 10;  slot_bridge = 3;
notch_x = -13;  notch_w = 8;  notch_h = slot_z0 + slot_h - t + 1;  // cord exit in the -y wall, where the strip's two ends meet

// Sensor tower. The TMAG5273 module is 20 x 15 mm with its sensor chip in the corner opposite the pin row,
// so the module sits off-centre: chip under the middle of the phone, pin end over an open shaft that the
// jumpers drop down. With no felt the chip sits `chip_clear` below the ceramic; a felt pad under the board
// closes that gap and presses the chip flat against it. Add or remove felt to tune, no reprint needed.
tmag = [20, 15, 1.6];  tmag_chip = 1.1;   // board; tallest part on top (trim the pin tips below this)
chip_at = [3.2, 5.1];                     // sensor centre from the no-pin short edge and from one long edge (photo)
pin_band = 4;                             // header strip along the pin edge
below = 7;                                // header spacer + pins under the board
chip_clear = 1.5;                         // chip top to ceramic with no felt
wallt = 1.6;  fit = 0.3;
bx0 = -chip_at[0];  bx1 = tmag[0] - chip_at[0];   // board extent with the chip at the origin, pins toward +x
by0 = -chip_at[1];  by1 = tmag[1] - chip_at[1];

tower_top = ceil_z(0) - chip_clear - tmag_chip - tmag[2];   // ledge the felt sits on
felt_c = chip_clear - 0.3;                     // modelled felt, chip 0.3 mm shy so the clash check ignores the contact
module_z = tower_top + felt_c;                 // board bottom, dish on

// Electronics (bought parts, for fit only)
gik = [46, 33, 1.6];  gik_x0 = -tray_l / 2 + t + strip_t + 2.5;  standoff = 4;
mini = [22.5, 18, 1.0];  header_gap = 2.5;  usb = [7.5, 9, 3.2];  plug = [20, 12, 7];
mini_dx = 5.6;   // SuperMini's far end from the board's end: its pins sit in strips 3-10 (board.html)
mos = [37, 17, 12];  mos_pos = [24, -8.5];   // light module, measured
mos_play = 1.2;  mos_rail = 3;               // pocket play; rail height that clears its terminal pins
finger = [5, 1.2, 7];                       // strip-holding fingers: length along the wall, thickness, height
lid_t = 1.6;  lid_fit = 0.3;  skirt = [1.2, 4];   // lid plate; skirt inside the walls: gap to the wall, thickness, depth
tower_gap = 1.5;                                  // lid hole clearance around the sensor tower

module rrect(l, w, r) { offset(r) square([l - 2 * r, w - 2 * r], center = true); }

// ---------------- dish ----------------
// The hollow, built as hulled slices under the curved ceiling, rounded by the fillet.
module hollow() {
  n = 16;
  xs = [for (i = [0 : n]) -open_l / 2 + fillet + i * (open_l - 2 * fillet) / n];
  minkowski() {
    union() for (i = [0 : n - 1]) hull() for (x = [xs[i], xs[i + 1]])
      translate([x - 0.01, -(open_w / 2 - fillet), -20]) cube([0.02, open_w - 2 * fillet, ceil_z(x) - fillet + 20]);
    sphere(r = fillet, $fn = 24);
  }
}

module foot() {
  difference() {
    translate([0, 0, gap]) linear_extrude(depth_end + 12) rrect(open_l + 2 * wall, open_w + 2 * wall, open_r + wall);
    hollow();
  }
}

// The tray top, visual only: a wide flared platter whose ends sweep up.
module platter() {
  for (s = [-1, 1]) hull() {
    translate([0, 0, ceil_z(0) + 6]) linear_extrude(4) rrect(150, 150, 20);
    translate([s * 120, 0, ceil_z(0) + 28]) rotate([0, s * 20, 0]) linear_extrude(4) rrect(30, 165, 10);
  }
}

module dish() { foot(); platter(); }

// ---------------- insert ----------------
module slots() {
  // Openings around the bottom band of the wall; the strip behind them faces out.
  per = 2 * (tray_l + tray_w);
  pitch = slot_len + slot_bridge;
  for (side = [0 : 3]) {
    along = side % 2 == 0 ? tray_l - 2 * tray_r : tray_w - 2 * tray_r;
    k = floor(along / pitch);
    for (i = [0 : k - 1]) {
      c = -along / 2 + (along - k * pitch) / 2 + pitch * (i + 0.5);
      rotate([0, 0, side * 90]) translate([c - slot_len / 2, (side % 2 == 0 ? tray_w : tray_l) / 2 - t - 1, slot_z0])
        cube([slot_len, t + 2, slot_h]);
    }
  }
}

module tray() {
  difference() {
    linear_extrude(tray_h) rrect(tray_l, tray_w, tray_r);
    translate([0, 0, t]) linear_extrude(tray_h) rrect(tray_l - 2 * t, tray_w - 2 * t, tray_r - t);
    slots();
    translate([notch_x - notch_w / 2, -tray_w / 2 - 1, t]) cube([notch_w, t + 2, notch_h]);
  }
  // Fences that locate the Gikfun board (on standoffs) and the light module.
  translate([gik_x0 + gik[0] / 2, 0, 0]) {
    for (sx = [-1, 1], sy = [-1, 1]) translate([sx * (gik[0] / 2 - 3), sy * (gik[1] / 2 - 3), 0]) cylinder(d = 5, h = t + standoff);
    fence([gik[0], gik[1]], t + standoff + 1.5);
  }
  translate([mos_pos[0] + mos[0] / 2, mos_pos[1] + mos[1] / 2, 0]) {
    fence([mos[0], mos[1]], t + mos_rail + 2, mos_play);
    // Two rails under the module's long edges, so the screw-terminal pins underneath hang free
    for (s = [-1, 1]) translate([-mos[0] / 2, s > 0 ? mos[1] / 2 - 2 : -mos[1] / 2, 0]) cube([mos[0], 2, t + mos_rail]);
  }
  strip_fingers();
  tower();
}

// Sensor tower. The module's chip sits at the origin (under the middle of the phone); the rest of the
// board runs toward +x. Felt under the chip end; an open shaft under the pin end for the header and
// jumpers, with a window at the bottom so the wires can leave toward the board.
module tower() {
  ox0 = bx0 - fit - wallt;  ox1 = bx1 + fit + wallt;
  oy0 = by0 - fit - wallt;  oy1 = by1 + fit + wallt;
  difference() {
    union() {
      translate([ox0, oy0, 0]) cube([ox1 - ox0, oy1 - oy0, tower_top]);
      translate([ox0, oy0, 0]) difference() {   // lip on all four sides, always below the chip, felt or not
        cube([ox1 - ox0, oy1 - oy0, tower_top + tmag[2] + tmag_chip - 0.5]);
        translate([wallt, wallt, -1]) cube([ox1 - ox0 - 2 * wallt, oy1 - oy0 - 2 * wallt, 200]);
      }
    }
    translate([bx1 - pin_band, by0 - fit, t]) cube([pin_band + fit, tmag[1] + 2 * fit, 200]);   // shaft
    translate([bx1 - pin_band, oy0 - 1, t]) cube([pin_band + fit, wallt + 2, 14]);              // wire window
  }
}

// Lid: rests on the wall tops, a skirt just inside the walls holds it by friction, and the sensor tower
// rises through a hole (also the finger hold for lifting it off). Keeps the wiring in place when the dish moves.
module lid() {
  ox0 = bx0 - fit - wallt - tower_gap;  ox1 = bx1 + fit + wallt + tower_gap;
  oy0 = by0 - fit - wallt - tower_gap;  oy1 = by1 + fit + wallt + tower_gap;
  so = [tray_l - 2 * t - 2 * lid_fit, tray_w - 2 * t - 2 * lid_fit, tray_r - t - lid_fit];
  difference() {
    union() {
      translate([0, 0, tray_h]) linear_extrude(lid_t) rrect(tray_l, tray_w, tray_r);
      translate([0, 0, tray_h - skirt[1]]) difference() {
        linear_extrude(skirt[1]) rrect(so[0], so[1], so[2]);
        translate([0, 0, -1]) linear_extrude(skirt[1] + 2) rrect(so[0] - 2 * skirt[0], so[1] - 2 * skirt[0], so[2] - skirt[0]);
      }
    }
    translate([(ox0 + ox1) / 2, (oy0 + oy1) / 2, tray_h - 1]) linear_extrude(lid_t + 2) rrect(ox1 - ox0, oy1 - oy0, 2);
  }
}

module fence(size, h, play = 0.8) {
  difference() {
    linear_extrude(h) rrect(size[0] + play + 2.4, size[1] + play + 2.4, 1.5);
    translate([0, 0, -1]) linear_extrude(h + 2) rrect(size[0] + play, size[1] + play, 0.5);
    // gaps so wires can leave the pocket
    for (s = [-1, 1]) translate([s * size[0] / 4 - 4, -50, t]) cube([8, 100, h]);
  }
}

// Fingers that keep the strip in its slot against the wall, lit side out, so it needs no glue: along both
// long walls and the +x end. At the -x end the board's fence does the same job.
module strip_fingers() {
  gap_y = tray_w / 2 - t - strip_t - 0.4;   // inner face of the strip slot, from the centre line
  gap_x = tray_l / 2 - t - strip_t - 0.4;
  for (s = [-1, 1], x = [-60 : 24 : 60])
    if (!(s < 0 && abs(x - notch_x) < notch_w / 2 + 6))   // keep clear of the cord notch
      translate([x - finger[0] / 2, s > 0 ? gap_y - finger[1] : -gap_y, 0]) cube([finger[0], finger[1], t + finger[2]]);
  for (y = [-14, 0, 14]) translate([gap_x - finger[1], y - finger[0] / 2, 0]) cube([finger[1], finger[0], t + finger[2]]);
}

// ---------------- bought parts (fit only) ----------------
// Each piece is its own module so the 3D viewer can load, colour and label it separately.
gz = t + standoff;                          // Gikfun board bottom
mz = gz + gik[2] + header_gap;              // SuperMini bottom
plug_z = mz + mini[2] + usb[2] / 2;         // centre line of the USB-C plug
plug_end = gik_x0 + mini_dx + mini[0] + 1 + plug[0];

module p_board() { translate([gik_x0, -gik[1] / 2, gz]) cube(gik); }
module p_mini() { translate([gik_x0 + mini_dx, -mini[1] / 2, mz]) {
  cube(mini);
  translate([mini[0] - usb[0] + 1, (mini[1] - usb[1]) / 2, mini[2]]) cube(usb);
} }
module p_plug() { translate([plug_end - plug[0], -plug[1] / 2, plug_z - plug[2] / 2]) cube(plug); }
// USB cord: from the plug, down to the floor, out through the notch and away under the rim.
module p_cord() {
  pts = [[plug_end, 0, plug_z], [plug_end + 6, -2, plug_z - 3], [notch_x, -14, 3.5], [notch_x, -tray_w / 2, 3.5],
         [notch_x, -open_w / 2 - wall - 5, 2], [notch_x - 10, -open_w / 2 - wall - 40, 2]];
  for (i = [0 : len(pts) - 2]) hull() { translate(pts[i]) sphere(d = 3.5, $fn = 16); translate(pts[i + 1]) sphere(d = 3.5, $fn = 16); }
}
module p_light() { translate([mos_pos[0], mos_pos[1], t + mos_rail]) cube(mos); }
// TMAG5273 on its felt, pressed against the ceramic; header and jumpers hang down the shaft
module p_felt() { translate([bx0, by0, tower_top]) cube([tmag[0] - pin_band, tmag[1], felt_c]); }
module p_sensor() { translate([bx0, by0, module_z]) cube(tmag); }
module p_chip() { translate([-1.5, -1.5, module_z + tmag[2]]) cube([3, 3, tmag_chip]); }
module p_jumpers() { translate([bx1 - 2.5, by0 + (tmag[1] - 12.7) / 2, module_z - below - 14]) cube([2.6, 12.7, below + 14]); }
// LED strip behind the slots (0.1 mm off the wall and floor so the clash check sees only real overlaps)
module p_strip() {
  translate([0, 0, t + 0.1]) difference() {
    linear_extrude(strip_w) rrect(tray_l - 2 * t - 0.2, tray_w - 2 * t - 0.2, tray_r - t - 0.1);
    translate([0, 0, -1]) linear_extrude(strip_w + 2) rrect(tray_l - 2 * t - 2 * strip_t, tray_w - 2 * t - 2 * strip_t, tray_r - t - strip_t);
  }
}

module parts() {
  color("seagreen") p_board(); color("black") p_mini(); color("gray") p_plug();
  color("royalblue") p_light();
  color("#d8d3c8") p_felt(); color("crimson") p_sensor(); color("black") p_chip(); color("#333") p_jumpers();
  color("orange") p_strip();
}

module insert_all() { tray(); lid(); parts(); }

// ---------------- outputs ----------------
if (part == "tray") tray();
else if (part == "lid") translate([0, 0, tray_h + lid_t]) rotate([180, 0, 0]) lid();   // printed top face down
else if (part == "lid_view") lid();
else if (part == "fit") difference() {   // footprint test, just the outline: drop it into the hollow
  linear_extrude(4) rrect(tray_l, tray_w, tray_r);
  translate([0, 0, -1]) linear_extrude(6) rrect(tray_l - 2 * t, tray_w - 2 * t, tray_r - t);
}
else if (part == "dish") dish();
else if (part == "parts") parts();
else if (part == "clash") intersection() { insert_all(); foot(); }   // must render empty
else if (part == "cutaway") {   // dish sliced lengthwise through the middle, to see the insert inside
  color("#7a1f1f") intersection() { dish(); translate([-200, 0, -1]) cube([400, 200, 200]); }
  color("#2a2b2e") tray(); color("#3a3b3f") lid(); parts();
}
// Single pieces, for the 3D viewer (build_viewer.sh exports them all)
else if (part == "foot") foot();
else if (part == "platter") platter();
else if (part == "board") p_board();
else if (part == "mini") p_mini();
else if (part == "plug") p_plug();
else if (part == "cord") p_cord();
else if (part == "light") p_light();
else if (part == "felt") p_felt();
else if (part == "sensor") p_sensor();
else if (part == "chip") p_chip();
else if (part == "jumpers") p_jumpers();
else if (part == "strip") p_strip();
else { color("#7a1f1f", 0.35) dish(); color("#2a2b2e") tray(); color("#3a3b3f") lid(); parts(); }
