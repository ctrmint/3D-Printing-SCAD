// ELLAN LABS / APEX — original geometric lettermark and wordmark
// All geometry is defined in millimetres. No external fonts or libraries.
// Print plaque face-up (as modelled). Optional foot: print two copies.
/* [Output] */
part = "logo"; // [logo,foot,backplate,lettering,accent]
/* [Size] */
logo_scale = 1;
back_thickness = 3.6;
letter_relief = 2.4;
accent_relief = 2.4;
foot_clearance = 0.45;
/* [Preview colours] */
body_colour = "#202833";
letter_colour = "#e3e8eb";
accent_colour = "#16c8c0";
/* [Hidden] */
$fn = 40;
eps = 0.03;

// Asymmetric silhouette. The left end is a faceted monogram housing;
// the right end has the profile of a swept wing, rather than a rectangle.
module outline() {
    polygon([[0,30],[0,42],[28,70],[52,70],[65,57],[166,57],
             [184,39],[184,17],[168,1],[43,1],[35,0],[7,23]]);
}
module vents() {
    // The actual through-holes give the left emblem a sculptural frame.
    polygon([[5,35],[5,41],[30,65],[47,65],[44,62],[31,62],[8,39],[8,32]]);
    polygon([[9,24],[13,22],[32,6],[40,6],[37,9],[33,9],[14,26],[12,28]]);
    polygon([[58,53],[61,50],[56,43],[53,43]]);
    // small negative-space cut at the right wing tip
    polygon([[174,38],[179,33],[179,22],[175,18],[175,29],[170,34]]);
}
module base_shape() {
    difference() {
        outline();
        // Keep all raised surfaces on solid material, including beside vents.
        difference() {
            vents();
            offset(delta=0.65) union() { lettering(); accent(); }
        }
    }
}
// Stylised E and L. Their diagonals share the same visual axis;
// the two raised forms are separated by a narrow, intentional channel.
module monogram() {
    polygon([[10,31],[27,57],[54,57],[47,50],[32,50],[27,42],
             [44,42],[37,35],[22,35],[17,27],[35,27],[28,20],[14,20]]);
    polygon([[48,34],[57,43],[61,43],[43,15],[61,15],[54,8],[30,8]]);
}
// Custom squared-off glyphs, drawn as polygons so the output is portable.
// Cap height 20, nominal width 17. Angled shear applied to the wordmark.
module glyph(c) {
    if(c=="E") polygon([[0,0],[17,0],[17,4],[4.4,4],[4.4,8.2],[14.5,8.2],
        [14.5,12.2],[4.4,12.2],[4.4,16],[17,16],[17,20],[2,20],[0,18]]);
    if(c=="L") polygon([[0,0],[17,0],[17,4],[4.4,4],[4.4,20],[0,20]]);
    if(c=="A") difference() {
        polygon([[0,0],[0,13.8],[6.2,20],[12,20],[18,13.8],[18,0],
                 [13.7,0],[13.7,6.4],[4.3,6.4],[4.3,0]]);
        polygon([[4.3,10.4],[13.7,10.4],[13.7,12.4],[10.1,16],[8,16],[4.3,12.4]]);
    }
    if(c=="N") polygon([[0,0],[4.3,0],[4.3,13.7],[13.6,0],[18,0],
        [18,20],[13.7,20],[13.7,6.5],[4.4,20],[0,20]]);
    if(c=="B") difference() {
        polygon([[0,0],[14.6,0],[18,3.4],[18,8],[15.6,10.4],[17.1,12],
                 [17.1,16.8],[13.9,20],[0,20]]);
        polygon([[4.4,4],[12.7,4],[13.7,5],[13.7,7.3],[12.7,8.3],[4.4,8.3]]);
        polygon([[4.4,12.3],[11.9,12.3],[12.9,13.3],[12.9,15],[11.9,16],[4.4,16]]);
    }
    if(c=="S") polygon([[0,0],[14,0],[18,4],[18,9],[14.5,12.5],[5.1,12.5],
        [4.3,13.3],[4.3,15.2],[5.1,16],[17.3,16],[17.3,20],[3.8,20],
        [0,16.2],[0,12],[3.5,8.5],[12.9,8.5],[13.7,7.7],[13.7,4.8],[12.9,4],[0,4]]);
}
module sheared_glyph(c) {
    multmatrix([[1,0.16,0,0],[0,1,0,0],[0,0,1,0],[0,0,0,1]]) glyph(c);
}
module lettering() {
    top = ["E","L","L","A","N"];
    bottom = ["L","A","B","S"];
    // ELLAN is wide and tightly tracked. LABS is deliberately smaller and spaced.
    for(i=[0:4]) translate([66+i*19.7,29]) scale([1,1.02]) sheared_glyph(top[i]);
    for(i=[0:3]) translate([67+i*18,10]) scale([0.68,0.64]) sheared_glyph(bottom[i]);
}
module accent() {
    monogram();
    // Flight/velocity motif balances the smaller word without adding tiny details.
    polygon([[143,10],[147,10],[160,23],[156,23]]);
    polygon([[151,10],[155,10],[168,23],[164,23]]);
    polygon([[65,25],[160,25],[162,27],[66,27]]);
}
module relief(h) { translate([0,0,back_thickness-eps]) linear_extrude(h+eps) children(); }
module plaque() {
    union() {
        color(body_colour) linear_extrude(back_thickness) base_shape();
        color(letter_colour) relief(letter_relief) lettering();
        color(accent_colour) relief(accent_relief) accent();
    }
}
// Compact removable feet. Slot is open at top; no bridging or support needed.
// Slot accommodates the plain bottom edge of the plaque at x=75 and x=145.
module foot() {
    w=26*logo_scale; d=34*logo_scale; h=12*logo_scale;
    slot=back_thickness*logo_scale+foot_clearance;
    difference() {
        hull() for(x=[2,w-2],y=[2,d-2]) translate([x,y,0]) cylinder(h=h,r=2);
        translate([-1,(d-slot)/2,3*logo_scale]) cube([w+2,slot,h]);
    }
}
assert(logo_scale>0 && back_thickness>0 && letter_relief>0 && accent_relief>0);
if(part=="foot") foot();
else scale([logo_scale,logo_scale,logo_scale]) {
    if(part=="logo") plaque();
    if(part=="backplate") linear_extrude(back_thickness) base_shape();
    if(part=="lettering") translate([0,0,back_thickness]) linear_extrude(letter_relief) lettering();
    if(part=="accent") translate([0,0,back_thickness]) linear_extrude(accent_relief) accent();
}
