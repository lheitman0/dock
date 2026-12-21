// Measuring kit for the focus dock: an end-zero ruler (stand it in the dish's hollow to read depth)
// and a step gauge for the gap under the foot rim. Print flat, PLA, 0.2 mm layers, no supports.

L = 160;   // ruler length, mm
W = 14;
T = 1.2;   // ruler thickness
tick_h = 0.4;

module ruler() {
    cube([L, W, T]);
    // Ticks start exactly at x = 0 (the left end face), so the end can sit on a surface and read height.
    for (mm = [1 : L - 1]) {
        len = mm % 10 == 0 ? 8 : mm % 5 == 0 ? 5.5 : 3.5;
        translate([mm - 0.2, W - len, T]) cube([0.4, len, tick_h]);
    }
    for (cm = [1 : floor((L - 1) / 10)])
        translate([cm * 10, 3, T]) linear_extrude(tick_h)
            text(str(cm * 10), size = cm < 10 ? 4 : 2.8, halign = "center", font = "Liberation Sans:style=Bold");
    translate([2, 3, T]) linear_extrude(tick_h) text("0", size = 4, font = "Liberation Sans:style=Bold");
}

// Steps 2.0 to 7.0 mm in 0.5 mm, 8 mm long each, thickness printed on the step.
module gap_gauge() {
    steps = [for (i = [0 : 10]) 2 + i * 0.5];
    for (i = [0 : len(steps) - 1]) {
        h = steps[i];
        translate([i * 8, 0, 0]) difference() {
            cube([8, 12, h]);
            translate([4, 6, h - 0.4]) linear_extrude(0.5)
                text(str(h), size = 2.6, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
        }
    }
}

ruler();
translate([0, W + 6, 0]) gap_gauge();
