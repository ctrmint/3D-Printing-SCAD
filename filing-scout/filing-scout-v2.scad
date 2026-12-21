// Filing Scout V2 | 50 mm one-piece desktop figurine
// OpenSCAD 2021.01 or later. Units are millimetres. Front is -Y.
// F5 previews the colour guide. F6 merges the parts for a single-material STL.
// For a first print, leave the base and lens in place and enable supports
// under the brim, head, bag, arms and props. The base rests on Z=0.

/* [Size and display] */
// Overall height, including the plinth when fitted
height_mm = 50; // [50:1:200]
include_base = true;
show_name = true;
nameplate = "FILING SCOUT";
// A solid recessed lens with raised highlights, or an open ring
solid_lens = true;
// Number of segments around the principal curves. Multiples of four work best.
resolution = 64; // [32:4:100]

/* [Hidden] */
channel = -1; // Whole model. Individual material numbers are for preview renders.
N = $preview ? min(44,resolution) : resolution;
S = max(16,4*round(N/8));
$fn = S;
// Initial camera for the interactive preview.
$vpr = [85,0,10];
$vpt = [0,0,height_mm/2];
$vpd = height_mm*3;
palette = [
 "#192e32", // 0 deep pine
 "#e9aa49", // 1 brass
 "#fff5de", // 2 warm white
 "#613621", // 3 leather
 "#cb8b4b", // 4 hat
 "#e3b679", // 5 khaki
 "#ffcca8", // 6 skin
 "#21191f", // 7 eyes
 "#eb8080", // 8 blush
 "#c12628", // 9 scarf
 "#837542", // 10 canvas
 "#52472b", // 11 piping
 "#ffbd42", // 12 folder
 "#4988ae", // 13 dividers
 "#a5bac3", // 14 metal
 "#77cabb", // 15 glass
 "#efa567"  // 16 inner ears
];
module paint(k) { if (channel<0 || channel==k) color(palette[k]) children(); }
module oval(p,r,n=S) {translate(p) scale(r) sphere(1,$fn=n);}
module bead(p,r) { translate(p) sphere(r,$fn=max(12,S-8)); }
module link(a,b,r,rb=undef) {
 hull() {bead(a,r); bead(b,is_undef(rb)?r:rb);}
}
module cord(points,r) {
 for (i=[0:len(points)-2]) link(points[i],points[i+1],r);
}
// Rounded rectangular solid. The radius applies to all twelve edges.
module soft(p,d,r) {
 translate(p) hull() for(a=[-1,1],b=[-1,1],c=[-1,1])
  translate([a*(d.x/2-r),b*(d.y/2-r),c*(d.z/2-r)]) sphere(r,$fn=16);
}
module slab(z,h,w,d,r) {
 translate([0,0,z]) linear_extrude(height=h)
 offset(r=r) square([w-2*r,d-2*r],center=true);
}
// Each loop contains [horizontal radius, depth, height].
// The brim dips down at the sides. The last argument rounds the head in plan.
function signedpow(x,p) = sign(x)*pow(abs(x),p);
module loft(rows,fall=0,power=1,n=N,ring=false) {
 m=len(rows);
 v=[for(row=rows, j=[0:n-1])
  let(a=j*360/n,x=row[0]*signedpow(cos(a),power),y=row[1]*signedpow(sin(a),power))
  [x,y,row[2]-(row[0]<=6 ? 0 : fall*pow(x/49,2))]];
 // Triangulate each curved band. For the edge binding, join first to last.
 f=concat(ring ? [] : [[for(j=[0:n-1]) j]],
  [for(k=[0:m-2],j=[0:n-1])
    let(a=k*n+j,b=k*n+(j+1)%n) each [[a,a+n,b+n],[a,b+n,b]]],
  ring ? [for(j=[0:n-1]) let(a=(m-1)*n+j,b=(m-1)*n+(j+1)%n)
   each [[a,j,(j+1)%n],[a,(j+1)%n,b]]] :
   [[for(j=[n-1:-1:0]) (m-1)*n+j]]);
 polyhedron(points=v,faces=f,convexity=8);
}
module front_disc(p,r,h,n=S) {
 translate(p) rotate([90,0,0]) cylinder(h=h,r=r,center=true,$fn=n);
}
module panel(p,thick,rad,points) {
 translate(p) rotate([90,0,0]) linear_extrude(height=thick,center=true)
 offset(r=rad) polygon(points);
}
module plinth(){
 paint(0) slab(0,6.5,73,49,13);
 paint(1) slab(.82,.85,73.7,49.7,13.35);
 paint(11) slab(6.3,.7,71.5,47.5,12.25);
 if(show_name && len(nameplate)>0)
  paint(2) translate([0,-24.28,4.02]) rotate([90,0,0])
   linear_extrude(height=.9) text(nameplate,size=min(4.05,53/len(nameplate)),
   font="Liberation Sans:style=Bold",halign="center",valign="center",$fn=24);
}
module uniform(){
 for (s=[-1,1]){
  paint(3) translate([s*7.3,-1.6,0]) rotate([0,0,s*9]){
   soft([0,-1,8.15],[10,14,3.2],1.35);
   oval([0,-1.5,9.95],[5.1,7,3.35]);
  }
  paint(5) soft([s*7,0,13.45],[11.85,13.5,7.25],2.6);
  paint(4) soft([s*7,0,12.6],[12.3,13.95,1.6],.69);
 }
 paint(5) loft([[11.1,8,13],[14,10.5,14],[15.6,11.6,16],
  [16.3,12.1,19],[16.7,12.4,25],[16.5,12.2,29],[15.9,11.9,32],
  [14.3,10.6,34.7],[11.4,8.6,36.9],[6,5,38]],power=.85);
 paint(3) loft([[15.8,11.9,15.6],[16.55,12.4,16.2],[16.94,12.85,19.1],[16.5,12.51,19.55]],power=.85);
 paint(1) soft([0,-12.83,17.7],[6.65,2.32,5.15],1.03);
 paint(3) soft([0,-13.95,17.7],[4.7,1.05,3.26],.47);
 paint(1) soft([-.98,-14.44,17.7],[2.9,.84,.95],.37);
 paint(4) soft([0,-12.1,24.57],[1.6,1.13,9.64],.54);
 for(z=[21.85,25.1,28.2]) paint(3) front_disc([0,-12.8,z],.8,.8);
 // Patch pocket with a pointed flap
 translate([-8.9,-10.56,24.3]) rotate([0,0,-21]){
  paint(4) soft([0,0,0],[6.5,2.45,6.55],.96);
  paint(5) panel([0,-1.12,1.28],1.25,.42,[[-2.88,1.29],[2.88,1.29],[2.88,-.47],[0,-1.53],[-2.88,-.47]]);
  paint(3) front_disc([0,-1.87,.95],.63,.66);
 }
 for (s=[-1,1]) scale([s,1,1]){
  paint(10) cord([[12.45,5,33],[14.55,-3.8,32.15],[14.22,-7.65,29],[13,-8.2,23],[13.94,-6.9,19.15]],1.71);
  paint(9) cord([[12,0,34.2],[10,-8.5,32.6],[6,-12.2,31],[0,-13.9,30.3]],1.93);
 }
 paint(9) {
  panel([0,-13.81,30],1.97,.55,[[-.65,.34],[-4.36,-1.76],[-6.25,-6.46],[-2.58,-4.73],[.26,-.57]]);
  panel([0,-13.71,30],1.9,.52,[[.18,0],[4,-.61],[6.2,-5.38],[2.41,-3.72],[-.41,-.41]]);
  oval([0,-14.78,30.12],[2.87,2.1,2.47]);
 }
}
module face(){
 // A broad, softly squared face, narrower under the chin
 paint(6) loft([[3.7,3.25,33.12],[8.65,7.6,33.52],[13.2,11.6,34.61],
  [17.8,15.4,36.38],[21.62,18.28,38.97],[24.46,20.62,42.3],
  [26.14,21.95,46.1],[26.97,22.63,50.2],[27.2,22.83,55],[27.02,22.63,60],
  [26.32,21.98,64],[24.57,20.2,67],[20,16,70]],power=.82);
 for(s=[-1,1]) scale([s,1,1]){
  paint(6) oval([26.31,-.3,49.7],[5.5,4.22,6.18]);
  paint(16) oval([27.73,-3.5,49.8],[2.92,1.12,3.68]);
  paint(3) oval([25.43,-4.9,56.65],[2.72,4.06,8.2]);
  // Each eye sits at a tangent to the cheek. Its highlights are raised.
  translate([15.37,-19.52,50.15]) rotate([0,0,23]) rotate([5,0,0]){
   paint(7) oval([0,0,0],[5.14,1.85,5.26],N);
   paint(2){
    oval([-s*1.68,-1.55,1.78],[1.49,.72,1.49]);
    oval([s*2.04,-1.52,1.04],[.89,.6,.89]);
   }
  }
  paint(8) translate([17.62,-16.89,43.51]) rotate([0,0,30]) rotate([26,0,0])
    oval([0,0,0],[3.07,1.09,1.38]);
 }
 paint(7) cord([for(a=[-74:18.5:74]) [3.43*sin(a),-20.79+1.51*cos(a),42.83-2.43*cos(a)]],.97);
}
module helmet(){
 // Sloping brim, bound rim and domed crown
 paint(4) loft([[6,5,64.65],[26,22.1,64.56],[35,29.1,63.76],
   [42,34.8,62.46],[47.6,39.18,60.86],[48.8,40.03,60.95],
   [49,40.24,61.96],[48.6,39.95,63.04],[46,37.9,64.15],
   [40,33.2,66.15],[32,26.7,67.72],[24,20,68.65],[6,5,69.5]],fall=4.8);
 paint(5) loft([[44,36.2,61.65],[48.9,40.18,61.16],[49.26,40.37,61.72],
  [49.09,40.29,62.6],[48.55,39.86,63.07],[44,36.14,63.46]],fall=4.8,ring=true);
 paint(4) loft([[29,24.9,63.7],[32.02,27.4,66.6],[32.15,27.5,70],
  [31.78,27.2,74.6],[30.69,26.27,78.92],[28.62,24.54,83.04],
  [25.5,21.9,87.31],[21.5,18.5,91.43],[16.4,14.09,95.25],
  [11.24,9.65,97.82],[7,6,99.28],[3.25,2.8,99.91],[1.1,.95,100]]);
 paint(3) loft([[31.75,27.29,68],[32.94,28.15,68.49],[32.9,28.1,69.83],
  [32.36,27.85,73.88],[32.16,27.55,74.5],[30.6,26.3,74.81]]);
 paint(5) loft([[31.55,27.25,68.49],[33.2,28.39,68.93],[33.12,28.25,69.74],[31.55,27.15,69.95]]);
 paint(3) front_disc([0,-28.1,71.66],4.78,2.33);
 paint(1) front_disc([0,-29.25,71.66],4.09,1.21);
 paint(3) front_disc([0,-29.91,71.66],3.43,.53);
 paint(1) translate([0,-30.32,71.66]){
  panel([0,0,0],.78,.19,[[0,2.78],[-.76,1.29],[0,-2.34],[.76,1.29]]);
  for(s=[-1,1]) scale([s,1,1]) {
   panel([0,0,0],.73,.17,[[.48,-.48],[1.14,.91],[1.89,1.14],[2.43,.51],[2.27,-.46],[1.73,.08],[.59,-1.25]]);
   link([0,-.12,-1.14],[1.14,-.12,-1.89],.34);
  }
  link([-1.28,-.33,-.96],[1.28,-.33,-.96],.37);
 }
}
module pack(){
 // Filled rucksack, flap, leather closure straps and a side pouch
 paint(10) soft([7.9,13.1,25.28],[42.5,19.3,27.2],5.15);
 paint(11) soft([8.4,13.4,15.14],[41.62,18.95,6.4],2.86);
 paint(10) soft([7.9,18.84,33.12],[41.78,9.35,11.58],3.69);
 paint(11) soft([7.9,21.16,28.7],[38.6,4.83,2.01],.91);
 for(x=[-3.75,19.7]){
  paint(3) soft([x,22.9,27.8],[4.35,2.04,18.23],.92);
  paint(1) soft([x,23.87,25.89],[5.41,1.25,4.33],.6);
  paint(3) soft([x,24.36,25.89],[3.28,.8,2.15],.38);
 }
 paint(10) soft([31.45,9.48,22.47],[12.32,15.26,18.87],3.35);
 paint(11) soft([32.8,4.85,22.24],[9.79,10.6,13.06],2.54);
 paint(10) soft([33.1,3.17,22.5],[8.28,8.1,11.97],2.07);
 paint(11) soft([33.1,.37,26.26],[8.82,4.19,5.62],1.88);
 paint(1) front_disc([33.14,-1.69,26.06],1.12,.85);
 // Divider tabs and loose sheets emerging from the side pocket
 for(j=[0:3]) translate([32-j*1.12,9.8-1.66*j,30]) rotate([0,18-j*2.6,0]){
  paint([2,12,8,13][j]) soft([0,0,5.73],[14.91,1.83,14.8+j*1.1],.83);
  if(j==3) paint(2) soft([.94,-.9,11.72],[8.81,.8,2.51],.32);
 }
}
module files(){
 // Folder held against the chest. Each successive sheet overlaps its neighbour.
 translate([17.6,-17.4,19.7]) rotate([0,-8,0]) {
  paint(12) panel([0,2.25,0],2.35,.96,
   [[-10.65,-7.13],[10.65,-7.13],[10.65,7.22],[-1.1,7.22],[-2.61,9.05],[-9.6,9.05]]);
  paint(13) soft([.46,1.09,.77],[20.87,1.85,15.94],.79);
  paint(13) soft([6.1,1.14,8.84],[4.86,1.85,2.6],.76);
  paint(2) soft([.13,-.11,.26],[20.62,1.81,15.41],.68);
  paint(5) soft([.77,-1.38,-.3],[20.4,1.52,14.54],.64);
  paint(2) soft([1.1,-2.47,-.34],[20.17,1.26,13.64],.53);
  paint(12) panel([1.29,-3.79,-.28],2.65,.89,
   [[-11.52,-7.18],[9.83,-7.18],[11.59,6.69],[3.1,6.69],[1.49,5.11],[-9.61,5.11]]);
 }
 paint(6) oval([28.61,-21.17,21.13],[3.47,3.71,4.52]);
 paint(6) oval([26.92,-22.91,22.61],[2.22,2.44,2.77]);
}
module arms(){
 paint(5){
  link([-13.83,-2.31,29.8],[-19.14,-6.63,26.27],5.37,4.7);
  link([13.84,-2.1,28.35],[22.04,-6.15,24.45],5.41,4.88);
 }
 paint(4){
  link([-18.19,-6,26.41],[-19.58,-7.51,25.92],5.19);
  link([21.31,-6,24.64],[22.98,-7.45,24.14],5.16);
 }
 paint(6){
  link([-19.28,-7.1,25.8],[-25.16,-17.54,24.88],4.04,3.54);
  link([22.59,-7.78,24.15],[28.32,-18.24,21.33],4.14,3.49);
 }
}
// Local +Z follows the handle towards the top of the rim.
module magnifier(){
 translate([-34.82,-20.34,46.25]) rotate([0,-22,0]){
  paint(3) link([0,0,-28.45],[0,0,-15.46],2.46,2.14);
  paint(14) translate([0,0,-16.88]) cylinder(r=1.78,h=5.4);
  paint(1) translate([0,0,-17.33]) cylinder(r=2.43,h=1.91);
  paint(7) difference(){
   front_disc([0,0,0],13.87,4.1,N);
   front_disc([0,0,0],10.31,5.1,N);
  }
  paint(14) difference(){
   front_disc([0,0,0],13.04,4.89,N);
   front_disc([0,0,0],11.02,5.94,N);
  }
  if(solid_lens){
   paint(15) front_disc([0,0,0],10.79,2.56,N);
   paint(2){
    cord([for(a=[119:7:154]) [7.82*cos(a),-1.28,7.82*sin(a)]],.98);
    front_disc([-7.48,-1.36,1.07],.84,.94);
   }
  }
  paint(6) oval([-1.55,-.6,-22.9],[3.49,3.77,4.16]);
  paint(6) oval([2.1,-.38,-21.15],[1.99,2.49,2.38]);
 }
}
module scout(){
 union(){
  if(include_base) plinth();
  // Cut only the boots to leave a flat sole when printing without a base.
  if(include_base) uniform();
  else intersection(){
    uniform();
    translate([-65,-60,6.65]) cube([130,120,100]);
  }
  pack(); arms(); files(); face(); helmet(); magnifier();
 }
}
floor_z = include_base ? 0 : 6.65;
scale(height_mm/(100-floor_z)) translate([0,0,-floor_z]) scout();
