// IWISTAO-style 6.5" back-loaded labyrinth speaker
// CNC-oriented parametric assembly, 12 MDF parts, board thickness 16 mm.
//
// IMPORTANT:
// This is a mechanical starting design based on the reference photograph and
// published outer dimensions. Replace the driver parameters and validate the
// acoustic response in Hornresp/AJHorn before production.
//
// Coordinate system: X = width, Y = depth (front is negative), Z = height.
// Set view = "assembly" for the 3D cabinet.

$fn = 48;

// ---------- Design inputs ----------
board = 16;
W = 222;
H = 300;
D = 270;

driver_cutout = 144;       // through hole, typical 6.5" IWISTAO value
driver_recess = 168;       // rebate diameter
driver_recess_depth = 4;
driver_z = 205;

// Six internal shelves form a folded left/right labyrinth.
// Their centre spacing and end clearances define the acoustic path.
side_clear = 18;
shelf_z = [38, 76, 114, 152, 190, 228];
shelf_len = D - 2*board;
shelf_width = W - 2*board;
end_gap = 28;
path_target = 1600;         // approximate centre-line length, mm

// 3D display options
view = "assembly";          // "assembly", "parts", or "exploded"
show_driver = true;
show_path = false;
explode = 18;
pair = true;                // render a stereo pair in assembly view
pair_gap = 80;

// ---------- Helpers ----------
module panel_box(x,y,z,at=[0,0,0], c=[0.68,0.50,0.16]) {
    color(c) translate(at) cube([x,y,z]);
}

module driver_holes(at=[0,0,0]) {
    // Front baffle: through hole + shallow rebate on the outside face.
    translate(at)
        rotate([90,0,0]) {
            cylinder(h=board+2, d=driver_cutout, center=true);
            translate([0,-board/2+driver_recess_depth/2,0])
                cylinder(h=driver_recess_depth+1, d=driver_recess);
        }
}

module driver_model() {
    color([0.08,0.08,0.08])
    translate([W/2,-board-5,driver_z])
        rotate([90,0,0]) {
            cylinder(h=32,d=driver_cutout-5);
            translate([0,5,0]) cylinder(h=8,d=driver_recess-8);
        }
}

// A 2D cutting view: select one part, press F6, export DXF.
// All panels are shown as their actual flat outline in XY.
module flat_panel(w,h,holes=false) {
    difference() {
        square([w,h]);
        if (holes) translate([w/2,driver_z]) circle(d=driver_cutout);
    }
}

// ---------- The 12 MDF parts ----------
// 01/02 side panels
module side_panel() {
    difference() {
        square([D,H]);
        // Shallow visual dado marks. On the real CNC these can be routed
        // as 8 mm deep dados after checking the chosen assembly method.
        for (z=shelf_z)
            translate([board,z-3]) square([D-2*board,6]);
    }
}

// 03 front baffle, 04 rear panel, 05 top, 06 bottom
module front_panel() {
    difference() {
        square([W,H]);
        translate([W/2,driver_z]) circle(d=driver_cutout);
        translate([W/2,driver_z]) circle(d=driver_recess);
    }
}

module rear_panel() { square([W,H]); }
module horizontal_panel() { square([W,D]); }

// 07..12 shelves. They alternate left and right openings, making a
// front-to-back folded path instead of a sealed stack of plates.
module shelf(n) {
    // Shelf is represented in top view as W x D. End blocks leave an opening.
    difference() {
        square([W,D]);
        if (n % 2 == 0)
            translate([W-end_gap,board]) square([end_gap+1,D-2*board]);
        else
            translate([-1,board]) square([end_gap+1,D-2*board]);
    }
}

// ---------- 3D assembly ----------
module assembled() {
    // Parts 01-06
    color([0.67,0.49,0.14]) {
        translate([0,0,0]) cube([board,D,H]);              // left side 01
        translate([W-board,0,0]) cube([board,D,H]);        // right side 02
        difference() {                                     // front 03
            translate([0,0,0]) cube([W,board,H]);
            translate([W/2,board/2,driver_z])
                rotate([90,0,0]) cylinder(h=board+2,d=driver_cutout,center=true);
        }
        translate([0,D-board,0]) cube([W,board,H]);        // rear 04
        translate([0,0,H-board]) cube([W,D,board]);        // top 05
        translate([0,0,0]) cube([W,D,board]);              // bottom 06
    }

    // Six shelves, alternately stopped at the left and right side.
    for (i=[0:5]) {
        z = shelf_z[i];
        if (i % 2 == 0)
            color([0.74,0.55,0.18])
                translate([end_gap,board,z]) cube([W-2*end_gap,D-2*board,board]);
        else
            color([0.74,0.55,0.18])
                translate([end_gap,board,z]) cube([W-2*end_gap,D-2*board,board]);
        // Short closing blocks force the alternating turn at each end.
        if (i % 2 == 0)
            color([0.74,0.55,0.18])
                translate([0,board,z]) cube([end_gap, D-2*board, board]);
        else
            color([0.74,0.55,0.18])
                translate([W-end_gap,board,z]) cube([end_gap,D-2*board,board]);
    }

    if (show_driver) driver_model();
}

module exploded_assembly() {
    // Exploded view: side panels separated, shelves pulled toward the front.
    color([0.67,0.49,0.14]) translate([-explode,0,0]) cube([board,D,H]);
    color([0.67,0.49,0.14]) translate([W-board+explode,0,0]) cube([board,D,H]);
    color([0.67,0.49,0.14]) translate([0,-explode,0]) cube([W,board,H]);
    color([0.67,0.49,0.14]) translate([0,D-board+explode,0]) cube([W,board,H]);
    color([0.67,0.49,0.14]) translate([0,0,H-board+explode]) cube([W,D,board]);
    color([0.67,0.49,0.14]) translate([0,0,-explode]) cube([W,D,board]);
    for (i=[0:5]) {
        z=shelf_z[i];
        color([0.74,0.55,0.18])
            translate([end_gap,board-i*explode,z])
                cube([W-2*end_gap,D-2*board,board]);
    }
}

// ---------- Part/DXF export ----------
// Set view to "parts", then set part to 1..12 and export the 2D result as DXF.
part = 0; // 0 = all parts in a layout, 1..12 = one part

module parts_layout() {
    // A readable nesting sheet (not an optimized sheet nesting).
    translate([0,0]) side_panel();
    translate([D+25,0]) side_panel();
    translate([2*D+50,0]) front_panel();
    translate([2*D+50,W+25]) rear_panel();
    translate([2*D+50,W+D+50]) horizontal_panel();
    translate([2*D+50,2*W+D+75]) horizontal_panel();
    for (i=[0:5])
        translate([(i%3)* (W+25), (i<3 ? H+30 : 2*H+55)])
            shelf(i);
}

module one_part(n) {
    if (n==1 || n==2) side_panel();
    if (n==3) front_panel();
    if (n==4) rear_panel();
    if (n==5 || n==6) horizontal_panel();
    if (n>=7 && n<=12) shelf(n-7);
}

if (view=="assembly") {
    assembled();
    if (pair)
        translate([2*W+pair_gap,0,0]) mirror([1,0,0]) assembled();
}
if (view=="exploded") exploded_assembly();
if (view=="parts") {
    if (part==0) parts_layout();
    else one_part(part);
}
