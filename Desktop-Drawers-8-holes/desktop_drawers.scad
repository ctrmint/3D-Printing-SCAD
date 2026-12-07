// Handleless desktop drawer system, inspired by the stackable tackle box.
// Units: mm. Select a part in Customizer, F6, then export STL.
/* [Part selection] */
part = "assembly"; // [assembly,housing,drawer_1,drawer_2,drawer_3,drawer_4,drawer_5,drawer_6,drawer_7,drawer_8,drawer_custom]
custom_drawer = 1; // [1:1:10]
preview_open = 35; // [0:1:80]

/* [Housing] */
body_width = 140;
// Housing depth is derived from the drawer depth, back wall and rear clearance.
drawer_count = 6; // [1:1:10]
split_top_levels = 2; // [0:1:10]
center_wall = 3;
body_height = 300; // total external height, including all shelves
side_wall = 3.5;
back_wall = 3;
shelf = 3;
corner_radius = 3;

/* [Drawers] */
drawer_depth = 100; // external front-to-back dimension
side_clearance = 0.45; // each side
vertical_clearance = 0.45; // each side
rear_clearance = 1.2;
front_wall = 3;
drawer_wall = 2.4;
floor_thickness = 2.4;
finger_width = 30;
finger_depth = 12;
// Number of internal compartments per level, bottom to top.
// Split levels use one compartment in each narrow drawer.
compartments = [1,2,3,1,1,1];
divider_thickness = 2;
divider_height = 20;

/* [Front circular openings] */
front_holes = true;
wide_hole_count = 4;
narrow_hole_count = 2;
wide_hole_diameter = 16.1;
narrow_hole_diameter = 14;
hole_center_height = 18; // measured from bottom of drawer
hole_min_web = 3; // minimum material between holes and edges

/* [Hidden] */
$fn = 72;
eps = 0.02;
bay_height = (body_height - (drawer_count+1)*shelf)/drawer_count;
bay_width = body_width-2*side_wall;
drawer_width = bay_width-2*side_clearance;
body_depth = drawer_depth+back_wall+rear_clearance;
drawer_height = bay_height-2*vertical_clearance;
narrow_bay_width = (bay_width-center_wall)/2;
narrow_drawer_width = narrow_bay_width-2*side_clearance;
inner_width = drawer_width-2*drawer_wall;
function is_split(level) = level > drawer_count-split_top_levels;
function level_for_drawer(i) = i<=drawer_count-split_top_levels ? i : drawer_count-split_top_levels+ceil((i-(drawer_count-split_top_levels))/2);
function drawer_id(level, col=0) = is_split(level) ? drawer_count-split_top_levels+2*(level-(drawer_count-split_top_levels)-1)+col+1 : level;
function width_for_drawer(i) = is_split(level_for_drawer(i)) ? narrow_drawer_width : drawer_width;
inner_depth = drawer_depth-front_wall-drawer_wall;

assert(split_top_levels>=0 && split_top_levels<=drawer_count && floor(split_top_levels)==split_top_levels, "Invalid split level count");
assert(center_wall>0 && (split_top_levels==0 || narrow_drawer_width>2*drawer_wall+finger_width), "Invalid split drawer width");
assert(bay_height > 0, "Housing height must accommodate all shelves");
assert(drawer_count >= 1 && floor(drawer_count)==drawer_count, "Drawer count must be a positive integer");
assert(corner_radius >= 0 && corner_radius <= min(side_wall,shelf), "Outer corner radius cannot exceed wall or shelf thickness");
assert(side_wall>0 && back_wall>0 && shelf>0 && side_clearance>0 && vertical_clearance>0 && rear_clearance>0, "Thicknesses and clearances must be positive");
assert(drawer_width>2*drawer_wall && inner_depth>0 && drawer_height>floor_thickness, "Invalid drawer dimensions");
assert(finger_width>0 && finger_width<inner_width && finger_depth>0 && finger_depth<drawer_height-floor_thickness, "Invalid finger recess");

// A rounded X/Z profile extruded along Y, front at Y=0.
module housing_blank() {
    if (corner_radius==0) cube([body_width,body_depth,body_height]);
    else translate([0,body_depth,0]) rotate([90,0,0])
        linear_extrude(height=body_depth)
            hull() for(x=[corner_radius,body_width-corner_radius])
                for(z=[corner_radius,body_height-corner_radius])
                    translate([x,z]) circle(r=corner_radius);
}

module housing() {
    difference() {
        housing_blank();
        for(i=[1:drawer_count]) {
            z = shelf+(i-1)*(bay_height+shelf);
            if(is_split(i))
                for(col=[0:1])
                    translate([side_wall+col*(narrow_bay_width+center_wall),-eps,z])
                        cube([narrow_bay_width,body_depth-back_wall+eps,bay_height]);
            else
                translate([side_wall,-eps,z])
                    cube([bay_width,body_depth-back_wall+eps,bay_height]);
        }
    }
}

function compartment_count(i) = i<=len(compartments) ? max(1,compartments[i-1]) : 1;

// Open-topped tray with a recessed finger pull, no protruding handles.
module drawer(i=1) {
    level = level_for_drawer(i);
    assert(i>=1 && i<=drawer_count+split_top_levels, "Drawer index outside range");
    drawer_width = width_for_drawer(i);
    inner_width = drawer_width-2*drawer_wall;
    n = is_split(level) ? 1 : compartment_count(level);
    assert(n==floor(n) && inner_width>(n-1)*divider_thickness, "Invalid compartment count");
    hole_count = is_split(level) ? narrow_hole_count : wide_hole_count;
    hole_diameter = is_split(level) ? narrow_hole_diameter : wide_hole_diameter;
    hole_pitch = drawer_width/max(1,hole_count);
    assert(!front_holes || (hole_count>=0 && floor(hole_count)==hole_count), "Invalid front hole count");
    assert(!front_holes || hole_count==0 || (hole_diameter>0 && hole_min_web>=0 && hole_pitch-hole_diameter>=2*hole_min_web && hole_center_height-hole_diameter/2>=floor_thickness+hole_min_web && hole_center_height+hole_diameter/2<=drawer_height-finger_depth-hole_min_web), "Front holes need more clearance or a smaller diameter");
    difference() {
      union() {
        difference() {
            cube([drawer_width,drawer_depth,drawer_height]);
            translate([drawer_wall,front_wall,floor_thickness])
                cube([inner_width,inner_depth,drawer_height-floor_thickness+eps]);
            // Elliptical notch, open at the upper edge of the front face.
            translate([drawer_width/2,-eps,drawer_height])
                rotate([-90,0,0])
                    scale([finger_width/2,finger_depth,1])
                        cylinder(r=1,h=front_wall+2*eps);
        }
        if(n>1) for(j=[1:n-1])
            let(cell=(inner_width-(n-1)*divider_thickness)/n,
                x=drawer_wall+j*cell+(j-1)*divider_thickness)
                translate([x,front_wall-eps,floor_thickness-eps])
                    cube([divider_thickness,inner_depth+2*eps,min(divider_height,drawer_height-floor_thickness)+eps]);
      }
      // Drill through front face only, leaving rear and internal dividers intact.
      if(front_holes && hole_count>0)
          for(k=[0:hole_count-1])
              translate([(k+0.5)*hole_pitch,-eps,hole_center_height])
                  rotate([-90,0,0]) cylinder(d=hole_diameter,h=front_wall+2*eps);
    }
}

module assembly() {
    color("#444b54") housing();
    for(i=[1:drawer_count])
        for(col=[0:(is_split(i)?1:0)])
            let(id=drawer_id(i,col),
                x=side_wall+side_clearance+(is_split(i)?col*(narrow_bay_width+center_wall):0),
                pull=i==drawer_count ? (col==0?preview_open:0) : (i==drawer_count-1 ? (col==1?preview_open/3:0) : 0))
                color(i%2==0 ? "#418d91" : "#b6c3c8")
                    translate([x,-pull,shelf+vertical_clearance+(i-1)*(bay_height+shelf)])
                        drawer(id);
}

// Housing is exported back-down, openings facing up. No shelf bridging.
if(part=="housing") translate([0,0,body_depth]) rotate([-90,0,0]) housing();
else if(part=="assembly") assembly();
else if(part=="drawer_1") drawer(1);
else if(part=="drawer_2") drawer(2);
else if(part=="drawer_3") drawer(3);
else if(part=="drawer_4") drawer(4);
else if(part=="drawer_5") drawer(5);
else if(part=="drawer_6") drawer(6);
else if(part=="drawer_7") drawer(7);
else if(part=="drawer_8") drawer(8);
else if(part=="drawer_custom") drawer(custom_drawer);
