// Pole float winder storage cartridge, in millimetres.
// Internal dimensions refer to the space between the outer walls.
// Four evenly spaced posts and an end-to-end top rail separate the winders.

/* [Cartridge dimensions] */
// Clear space between the outer wall and the central strut/rail.
usable_width_per_column = 22.5;
internal_length = 185;
overall_height = 130;

/* [Wall and base] */
wall_thickness = 2.4;
base_thickness = 2.4;
outer_corner_radius = 2;

/* [Central divider] */
// Turn off the divider to create a single open compartment.
divider_enabled = true;
// Thickness shared by the posts and the top rail.
divider_thickness = 1;
// Length of each post measured along the long axis of the cartridge.
strut_length = 8;
// Number of equally spaced vertical struts.
strut_count = 4; // [1:1:12]
// Top rail runs lengthwise, joining the struts to both outer end walls.
top_rail_enabled = true;
top_rail_height = 4;
// Height above the internal floor. Set to 0 for full internal height.
divider_height = 0;

/* [Side windows] */
// Identical cutouts in each of the two long walls.
windows_enabled = true;
windows_per_side = 4; // [1:1:12]
// Width of the ribs between windows, and clearance from the inner end walls.
window_spacing = 8;
// Solid material retained below and above the window, measured from the exterior.
window_bottom_margin = 10;
window_top_margin = 10;
// Corner radius of the rectangular side windows. Set to 0 for square corners.
window_corner_radius = 5;

/* [Hidden] */
$fn = 64;
eps = 0.02;
// Keep both columns exactly the requested width even if divider thickness changes.
internal_width = 2*usable_width_per_column + divider_thickness;
outer_width = internal_width + 2*wall_thickness;
outer_length = internal_length + 2*wall_thickness;
internal_height = overall_height - base_thickness;
bar_height = divider_height == 0 ? internal_height : divider_height;
column_width = (internal_width - (divider_enabled ? divider_thickness : 0))/2;
// Equal clear gaps between posts and between each end wall and its nearest post.
strut_gap = (internal_length - strut_count*strut_length)/(strut_count+1);
divider_x = wall_thickness + (internal_width-divider_thickness)/2;
window_width = (internal_length-(windows_per_side+1)*window_spacing)/windows_per_side;
window_height = overall_height-window_bottom_margin-window_top_margin;

assert(usable_width_per_column > 0 && internal_length > 0);
assert(wall_thickness > 0 && base_thickness > 0);
assert(overall_height > base_thickness);
assert(outer_corner_radius >= 0 && outer_corner_radius <= wall_thickness);
assert(!divider_enabled || (divider_thickness > 0 && divider_thickness < internal_width));
assert(!divider_enabled || (bar_height > 0 && bar_height <= internal_height));
assert(!divider_enabled || (strut_count >= 1 && strut_count == floor(strut_count)));
assert(!divider_enabled || (strut_length > 0 && strut_gap > 0),
       "Struts must fit inside the cartridge with a positive gap.");
assert(!divider_enabled || !top_rail_enabled ||
       (top_rail_height > 0 && top_rail_height <= bar_height));
assert(!windows_enabled || (windows_per_side >= 1 && windows_per_side == floor(windows_per_side)));
assert(!windows_enabled || (window_spacing > 0 && window_width > 0),
       "Windows must fit within the length with positive spacing.");
assert(!windows_enabled || (window_bottom_margin > base_thickness && window_top_margin > 0),
       "Retain material above the floor and below the rim.");
assert(!windows_enabled || window_height > 0,
       "Window height must be positive.");
assert(!windows_enabled || (window_corner_radius >= 0 &&
       2*window_corner_radius < min(window_width,window_height)),
       "Window corner radius must be less than half the smaller window dimension.");

module exterior_profile(w, l, r) {
    if (r == 0)
        square([w, l]);
    else
        translate([r, r])
            offset(r = r)
                square([w - 2*r, l - 2*r]);
}

// Rounded rectangular windows: straight sides with a variable corner radius.
module side_window(x, y) {
    translate([x, y, window_bottom_margin])
        rotate([90,0,90])
            linear_extrude(height=wall_thickness+2*eps)
                exterior_profile(window_width, window_height, window_corner_radius);
}

union() {
    // No internal rounding or taper: the floor meets each wall at 90 degrees.
    difference() {
        linear_extrude(height = overall_height)
            exterior_profile(outer_width, outer_length, outer_corner_radius);
        translate([wall_thickness, wall_thickness, base_thickness])
            cube([internal_width, internal_length, internal_height + eps]);

        if (windows_enabled)
            for (i = [0:windows_per_side-1]) {
                y = wall_thickness+window_spacing+i*(window_width+window_spacing);
                side_window(-eps, y);
                side_window(outer_width-wall_thickness-eps, y);
            }
    }

    if (divider_enabled) {
        // Each post overlaps the base for a robust one-piece union.
        for (i = [0:strut_count-1])
            translate([divider_x,
                       wall_thickness + strut_gap + i*(strut_length+strut_gap),
                       base_thickness-eps])
                cube([divider_thickness, strut_length, bar_height+eps]);

        // Continuous top rail runs lengthwise and overlaps both end walls.
        // It sits flush with the tops of the posts, leaving both slots open.
        if (top_rail_enabled)
            translate([divider_x,
                       wall_thickness-eps,
                       base_thickness+bar_height-top_rail_height])
                cube([divider_thickness, internal_length+2*eps, top_rail_height]);
    }
}

echo("Overall dimensions (mm):", outer_width, outer_length, overall_height);
echo("Internal footprint and depth (mm):", internal_width, internal_length, internal_height);
if (divider_enabled) {
    echo("Clear width per column (mm):", column_width);
    echo("Equal gaps between struts (mm):", strut_gap);
}

if (windows_enabled)
    echo("Windows per side; width, height (mm):", windows_per_side, window_width, window_height);
