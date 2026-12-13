// IWISTAO-style laminated front-exit labyrinth
// V2: twelve MDF laminations, 16 mm each.
// This file intentionally replaces the previous "box with shelves" concept.

$fn = 48;

board = 16;
layers = 12;
W = 222;
H = 300;
depth = layers * board;
driver_hole = 144;
driver_z = 218;
mouth_h = 28;
mouth_z = 18;
layer_gap = 24;             // only for exploded display
exploded = false;
show_driver = true;

// The channel is drawn in the front elevation (X/Z) and is cut through
// every lamination. It starts behind the driver and exits at the front
// mouth below it. Change these dimensions only after acoustic validation.
channel = 24;
throat = 18;

module rounded_slot(x, z, w, h, r=8) {
    hull() {
        translate([x+r,z+r]) circle(r=r);
        translate([x+w-r,z+r]) circle(r=r);
        translate([x+r,z+h-r]) circle(r=r);
        translate([x+w-r,z+h-r]) circle(r=r);
    }
}

module channel_2d() {
    // Continuous folded path: throat -> left -> right -> left -> front mouth.
    // The overlap between segments keeps the path continuous after milling.
    union() {
        // throat from driver
        rounded_slot(96,198,30,38,10);
        rounded_slot(64,198,66,channel,10);
        rounded_slot(52,150,channel,70,10);
        rounded_slot(52,150,120,channel,10);
        rounded_slot(160,105,channel,70,10);
        rounded_slot(70,105,110,channel,10);
        rounded_slot(58,58,channel,70,10);
        rounded_slot(58,58,140,channel,10);
        // final flare into the front mouth
        rounded_slot(184,20,38,channel+16,10);
        rounded_slot(58,20,140,channel+16,10);
        rounded_slot(184,20,38,channel+16,10);
    }
}

module driver_and_mouth_cutouts() {
    // Driver opening in the upper front area.
    translate([W/2,driver_z]) circle(d=driver_hole);
    // Front exit: open rectangular slot at the bottom of the front face.
    translate([W/2-70,mouth_z]) square([140,mouth_h]);
}

module laminated_plate(n) {
    // Every one of the 12 plates has the same outside profile and routed
    // channel. Only the first plate gets the visible driver/mouth openings.
    difference() {
        square([W,H]);
        channel_2d();
        if (n==0) driver_and_mouth_cutouts();
    }
}

module assembly() {
    for (n=[0:layers-1]) {
        y = exploded ? n*(board+layer_gap) : n*board;
        color(n==0 ? [0.76,0.61,0.22] : [0.64,0.46,0.14])
            translate([0,y,0])
                rotate([90,0,0])
                    linear_extrude(height=board)
                        laminated_plate(n);
    }
    if (show_driver)
        color([0.08,0.08,0.08])
            translate([W/2,-22,driver_z])
                rotate([90,0,0]) cylinder(h=30,d=driver_hole-6);
}

// For CNC: set layer_to_export from 0 to 11, press F6, export DXF.
layer_to_export = -1; // -1 = all layers as a layout
module cnc_layout() {
    if (layer_to_export >= 0)
        laminated_plate(layer_to_export);
    else
        for (n=[0:layers-1])
            translate([(n%3)*(W+25), floor(n/3)*(H+25)])
                laminated_plate(n);
}

if (layer_to_export == -2)
    cnc_layout();
else
    assembly();
