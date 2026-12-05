// Hollow extruded profile
// All dimensions in millimetres

/* [Base Dimensions] */
base_width  = 50;
base_height = 55;
base_depth  = 69;

/* [Bottom Cutout] */
cutout_width  = 20;
cutout_height = 30;

/* [Wall Configuration] */
wall_thickness = 6;

// Set to zero for open ends
front_wall_thickness = 0;
rear_wall_thickness  = 0;

/* [Calculated Positions] */
cutout_x = (base_width - cutout_width) / 2;
cutout_y = 0;

epsilon = 0.01;

// Complete 2D profile
module profile_2d() {
    difference() {
        square([base_width, base_height]);

        translate([cutout_x, cutout_y])
            square([cutout_width, cutout_height]);
    }
}

// Internal hollow profile
module hollow_profile_2d() {
    offset(delta = -wall_thickness)
        profile_2d();
}

// Complete 3D hollow structure
difference() {

    // External structure
    linear_extrude(height = base_depth)
        profile_2d();

    // Remove internal material
    translate([
        0,
        0,
        front_wall_thickness - epsilon
    ])
        linear_extrude(
            height = base_depth
                     - front_wall_thickness
                     - rear_wall_thickness
                     + 2 * epsilon
        )
            hollow_profile_2d();
}