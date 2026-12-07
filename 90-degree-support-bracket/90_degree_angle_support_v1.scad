// Parametric 90-degree angle support bracket with four U-shaped edge notches
// All dimensions in millimetres. F6 renders the model for STL export.

/* [Bracket dimensions] */
base_length = 55;
upright_height = 55;
bracket_width = 32;
wall_thickness = 3;

/* [Reinforcement] */
add_gussets = true;
gusset_thickness = 3;
gusset_length = 25; // measured from inside corner
gusset_height = 25; // measured from inside corner

/* [Mounting holes] */
add_mounting_holes = true;
hole_diameter = 12;
base_hole_position = 18; // from outside back face
upright_hole_position = 18; // from bottom face

/* [Horizontal arm (X) U cut-outs] */
x_notches = true;
x_notch_width = 10; // opening measured along the arm
x_notch_inset = 7; // depth measured inward from each side edge
x_notch_position_left = 38; // centre from outside corner
x_notch_position_right = 38;

/* [Upright arm (Y in side drawing, Z in 3D) U cut-outs] */
y_notches = true;
y_notch_width = 10;
y_notch_inset = 7;
y_notch_position_left = 38; // centre from bottom of bracket
y_notch_position_right = 38;

/* [Hidden] */
$fn = 64;
eps = 0.02;

module gusset(y) {
    // Triangle in X/Z plane, extruded along the bracket width.
    translate([wall_thickness-eps, y+gusset_thickness, wall_thickness-eps])
        rotate([90,0,0])
            linear_extrude(height=gusset_thickness)
                polygon([[0,0],[gusset_length+eps,0],[0,gusset_height+eps]]);
}

// Local 2D profile: X = along arm; Y = inward from side edge.
// A true semicircular end when inset >= width/2; otherwise rounded
// corners with a flat middle. The overall width and inset are exact.
module u_profile(w, d) {
    r = min(w/2, d);
    union() {
        translate([-w/2, -eps]) square([w, d-r+eps]);
        hull() {
            translate([-w/2+r, d-r]) circle(r=r);
            translate([ w/2-r, d-r]) circle(r=r);
        }
    }
}

module arm_notch_pair(w, d, left_pos, right_pos, arm_length, cut_height) {
    assert(w > 0 && d > 0 && 2*d < bracket_width,
        "Notch width and inset must be positive; leave material between notches.");
    assert(left_pos-w/2 > wall_thickness && left_pos+w/2 < arm_length,
        "Left notch must fit between corner and end of arm.");
    assert(right_pos-w/2 > wall_thickness && right_pos+w/2 < arm_length,
        "Right notch must fit between corner and end of arm.");
    translate([left_pos, 0, -eps])
        linear_extrude(height=cut_height+2*eps) u_profile(w,d);
    translate([right_pos, bracket_width, -eps])
        mirror([0,1,0])
            linear_extrude(height=cut_height+2*eps) u_profile(w,d);
}

module angle_support() {
    assert(wall_thickness > 0 && base_length > wall_thickness && upright_height > wall_thickness && bracket_width > 0);
    if (add_gussets) {
        assert(gusset_thickness > 0 && 2*gusset_thickness <= bracket_width);
        assert(gusset_length > 0 && gusset_length <= base_length-wall_thickness);
        assert(gusset_height > 0 && gusset_height <= upright_height-wall_thickness);
    }
    if (add_mounting_holes) {
        assert(hole_diameter > 0 && hole_diameter < bracket_width);
        assert(base_hole_position-hole_diameter/2 > wall_thickness && base_hole_position+hole_diameter/2 < base_length);
        assert(upright_hole_position-hole_diameter/2 > wall_thickness && upright_hole_position+hole_diameter/2 < upright_height);
    }
    difference() {
        union() {
            cube([base_length,bracket_width,wall_thickness]);
            cube([wall_thickness,bracket_width,upright_height]);
            if (add_gussets) {
                gusset(0);
                gusset(bracket_width-gusset_thickness);
            }
        }
        // Cut through the complete local section, including any gusset
        // intersected if a notch is moved closer to the corner.
        if (x_notches)
            arm_notch_pair(x_notch_width, x_notch_inset,
                x_notch_position_left, x_notch_position_right,
                base_length, upright_height);
        if (y_notches)
            // Swap local X and Z: local arm length becomes global Z,
            // local extrusion becomes global X, width remains global Y.
            multmatrix([[0,0,1,0],[0,1,0,0],[1,0,0,0],[0,0,0,1]])
                arm_notch_pair(y_notch_width, y_notch_inset,
                    y_notch_position_left, y_notch_position_right,
                    upright_height, base_length);
        if (add_mounting_holes) {
            translate([base_hole_position,bracket_width/2,-eps])
                cylinder(h=wall_thickness+2*eps,d=hole_diameter);
            translate([-eps,bracket_width/2,upright_hole_position])
                rotate([0,90,0])
                    cylinder(h=wall_thickness+2*eps,d=hole_diameter);
        }
    }
}

angle_support();
