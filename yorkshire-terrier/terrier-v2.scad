// Coastal terrier V2 | a small, freestanding portrait in a striped jumper
// Units in mm. F5 for colours, F6 to union the sculpture and export STL.
// The four paw soles lie on Z=0. The nose points towards negative Y before posing.
// Print upright with supports under the belly, chin, tail and low tufts.
/* [Portrait] */
height_mm = 80; // [40:1:180]
head_turn = -46; // [-60:1:60]
head_tilt = 6; // [-12:1:12]
detail = 1; // [0:Draft,1:Normal,2:Fine]
fur = true;
// Small rounded tongue on the lower lip.
show_tongue = true;

/* [Jumper colours] */
wool = "#155746"; // color
stripe = "#dc5034"; // color
trim = "#fff1d8"; // color

/* [Hidden] */
gold="#d8aa74";
honey="#c08e5d";
cream="#f3d6a3";
wheat="#e6bc85";
beard="#b3835a";
smoke="#62616a";
slate="#494952";
charcoal="#242128";
iris="#78442b";
earpink="#9c5a48";
n=[16,28,40][detail];
steps=[2,3,5][detail];
sides=[7,10,14][detail];
function unit(a)=a/norm(a);
function cr(a,b,c,d,t)=b+0.5*t*((c-a)+t*((2*a-5*b+4*c-d)+t*(3*(b-c)+d-a)));
function samples(p,m) = [for(i=[0:len(p)-2],k=[0:m-1])
  cr(p[max(0,i-1)],p[i],p[i+1],p[min(len(p)-1,i+2)],k/m),p[len(p)-1]];
function bez(p,t)=p[0]*pow(1-t,3)+3*t*pow(1-t,2)*p[1]+3*t*t*(1-t)*p[2]+p[3]*t*t*t;
function tangent(p,t)=unit((p[1]-p[0])*pow(1-t,2)+2*t*(1-t)*(p[2]-p[1])+t*t*(p[3]-p[2]));

// Sew successive counterclockwise sections with triangles and planar end caps.
module shell(rings,fan=false) {
    h=len(rings); m=len(rings[0]);
    polyhedron(points=[for(row=rings) each row], faces=concat(
       fan ? [for(j=[1:m-2]) [0,j,j+1]] : [[for(j=[0:m-1]) j]],
       [for(i=[0:h-2], j=[0:m-1]) let(a=i*m+j,b=i*m+(j+1)%m)
          each [[a,a+m,b+m],[a,b+m,b]]],
       fan ? [for(j=[1:m-2]) let(a=(h-1)*m) [a,a+j+1,a+j]] : [[for(j=[m-1:-1:0]) (h-1)*m+j]]),convexity=6);
}
module oval(pos,r,c,rot=[0,0,0],res=n){
    color(c) translate(pos) rotate(rot) scale(r) sphere(1,$fn=res);
}
// Section rows are [height, x, y, x radius, y radius].
module loft(p,c,res=n,ribs=0,depth=0){
    color(c) shell([for(s=samples(p,steps)) [for(j=[0:res-1])
        let(a=360*j/res,r=depth*cos(ribs*a))
        [s[1]+(s[3]+r)*cos(a),s[2]+(s[4]+r)*sin(a),s[0]]]]);
}
// Horizontal sections from the chest towards the tail.
module coat(p,c,ribs=0,depth=0){
    rotate([-90,0,0]) loft([for(s=p) [s[0],0,-s[1],s[2],s[3]]],c,
        ribs>0 ? ribs*(detail+3) : n+8,ribs,depth);
}
// Tapered brush-shaped locks with a curved centreline and elliptical sections.
module lock(p,w,d,c,wide=[1,0,0]) {
    k=steps*2+2;
    color(c) shell([for(i=[0:k]) let(t=i/k,axis=tangent(p,t),
        v=unit(cross(axis,wide)),u=cross(v,axis),
        f=(0.09+0.91*pow(sin(32+147*t),0.73))*(1-0.32*t))
        [for(j=[0:sides-1]) let(a=360*j/sides)
           bez(p,t)+f*(w*u*cos(a)+d*v*sin(a))]],true);
}
module pair(){for(s=[-1,1]) scale([s,1,1]) children();}

module jumper(){
    coat([[-34,38,1,2],[-32,37,7.8,8],[-27,36,12.8,13.6],
        [-19,35,15.4,16.3],[-10,35.3,15.3,16.1],[0,36,14.4,14.9],
        [10,36.5,13.65,13.6],[16,36.7,13.25,13.1]],wool);
    coat([[-3,35.75,14.25,14.9],[-2.55,35.75,15.05,15.64],
        [0,36,14.85,15.4],[5.7,36.32,14.39,14.6],[6.25,36.35,13.8,13.95]],stripe);
    coat([[-5.2,35.58,14.65,15.3],[-4.9,35.6,15.28,15.99],
        [-3.25,35.72,15.1,15.75],[-2.9,35.75,14.6,15.1]],trim);
    coat([[11.8,36.6,13.1,13],[12.5,36.6,14.03,13.96],
       [16.9,36.7,13.87,13.72],[17.65,36.7,12.85,12.8]],wool,32,0.23);
    translate([0,-24,41]) rotate([37,0,0]){
        loft([[-11,0,0,10,10],[-7,0,0,13.7,13.4],
            [1,0,0,14.2,14.3],[7,0,0,12.5,12]],wool);
        loft([[-1,0,0,13,13],[-.3,0,0,15,15],[3.8,0,0,15.3,15.3],
           [4.6,0,0,14.4,14.5]],trim,24*(3+detail),24,.22);
        loft([[3.6,0,0,13.8,14],[4.5,0,0,15,15],[6.3,0,0,14.8,14.8],
           [7,0,0,13,13]],stripe);
        oval([0,0,7],[12.7,12.5,11.5],honey);
    }
}

module paw(x,y){
    translate([x,y,0]){
        loft([[0,0,-.5,5,5.9],[1.6,0,-.4,5.45,6.2],[3.8,0,0,5.05,5.5],
              [6.7,0,.9,4,4],[8.3,0,1.2,2.6,3]],gold);
        for(i=[-1:1]) translate([i*2.95,-4.5+abs(i)*.68,0])
           loft([[0,0,0,1.8,2.45],[1.3,0,-.15,2.24,2.85],
               [3.1,0,.15,2.07,2.45],[4.75,0,1,1.15,1.55],[5,0,1.4,.36,.52]],wheat,16);
    }
}
module leg(hind,s){
    y=hind? 22-2.1*s : -18-2.6*s;
    x=hind? 8.2:8.5;
    translate([x,y,0]){
        paw(0,hind?2:-2);
        if(hind) {
            loft([[3,0,3,4,4],[8,0,4.5,4.7,4.5],[13,0,5.3,4.7,4.9],
                [19,.3,2,5.45,6.7],[24,0,.1,6.4,8.8],[31,-.3,0,7.1,9.6],
                [37,-1,0,6.65,8],[41,-1.6,0,4.4,5.3]],gold);
            oval([-.8,0,32],[7.95,10.6,12.8],smoke,[12,0,0]);
        } else {
            loft([[3,0,-.9,4,4],[8,0,0,4.75,4.85],[14,.15,.15,5.1,5.3],
                 [21,0,.25,5.8,6.3],[29,-.4,0,6.2,6.7],[32,-.6,0,4,4]],wheat);
            loft([[19.2,0,0,5.6,6.25],[20.1,0,0,6.7,7.35],[23.2,0,0,6.8,7.5],
                 [24,0,0,6.3,7]],wool,16*(detail+3),16,.19);
            oval([-.5,0,29],[7.6,8.6,10],wool);
        }
        if(fur) for(i=[0:7]) rotate([0,0,i*45+8])
           let(a=hind?3:0,b=hind?4.6:0,h=6+abs(cos(i*65))*2.3)
           lock([[2,0,18],[5.75,0,14],[5.35,1,10],[4.85,2.25,h]]
                + [[a*sin(i*45+8),a*cos(i*45+8),0],[b*sin(i*45+8),b*cos(i*45+8),0],
                   [b*sin(i*45+8),b*cos(i*45+8),0],[b*sin(i*45+8),b*cos(i*45+8),0]],
                2.28,1.25,i%2?gold:wheat,[0,1,0]);
    }
}
module hindquarters(){
    coat([[8,36,10,10],[16,36,12.7,12.6],[23,35.3,14.05,13.2],
       [30,34.2,12.25,11.4],[35,33.2,8.1,7.8],[37.4,33,2,2]],slate);
    if(fur) pair() for(i=[0:4]) let(y=16+i*2.8)
        lock([[9,y,40],[15.4,y+.4,35],[16.7-i*.57,y+1,28],
              [14.1-i*.6,y+4.2,20+abs(2-i)*1.8]],3.05,2,i%2?smoke:slate,[0,1,0]);
    // Low, softly curled tail with a pale feathered tip.
    rotate([-90,0,0])
        loft([[30,0,-33,3,3],[35,-.3,-32,4.6,4.5],[40,-1.5,-27,4.2,5.5],
            [45,-3.6,-24,3.7,4.1],[50,-5,-24,3.05,3.35],[54,-6,-26,2.5,3.1],
            [57,-6.5,-29,1.7,2.6],[58,-6.7,-30,.7,1.2]],smoke);
    lock([[-5,49,24],[-6,54,24],[-7,57,28],[-7.8,58,33]],2.86,2.8,wheat);
    if(fur) for(i=[-1:1]) lock([[-2+1.5*i,40,27],[-4+3*i,45,18],
           [-5.5+3*i,51,19],[-6+2.1*i,54,23.2]],1.96,1.89,i==0?honey:gold);
}

// The ear is a folded leaf. Its front curves inward between the raised edges.
function ear_profile(s) = let(q=s==1?1:-1) [
   [7,9,1.1,6.9,4.5],[13,11.5,1.35,7.65,4.7],[19,13.6,1.65,6.5,3.9],
   [25-q,15.8+q*.65,2.3,4.6,2.84],[29-q,17.25+q,3,2.55,1.89],
   [30.65-q,17.9+q,3.4,1.31,1.11],[31-q,18+q,3.5,.52,.56]];
module ear(s){
    profile=ear_profile(s);
    for(inner=[false,true]) color(inner?earpink:honey)
       shell([for(v=samples(profile,steps)) [for(j=[0:n-1])
          let(a=j*360/n, f=inner?.705:1, u=f*cos(a),
              curl=0.59*min(1,v[4]/2.5)*pow(max(0,-sin(a)),4),
              y=inner ? -sqrt(1-u*u)+0.59*min(1,v[4]/2.5)*pow(1-u*u,2)
                     +.085+.19*sin(a) : sin(a)+curl)
             [v[1]+v[3]*u, v[2]+v[4]*y, inner? v[0]-.65:v[0]]]]);
    if(fur) {
        lock([[6,-2,10],[6.4,-4,14],[7.6,-2.2,16.8],[9.3,-1.2,19.7]],2.2,1.4,wheat);
        lock([[14,0,10],[19,-1.9,13],[18.7,-1.2,16.3],[19.9,.3,18.1]],1.8,1.2,gold);
    }
}
// Soft round eyes. Both catchlights face the same light source.
module eye(s){
    translate([7.72,-13.45,1.65]) rotate([0,0,20]) {
        oval([0,.35,0],[4.17,2.06,4.07],honey);
        oval([0,-.24,.02],[3.73,2.37,3.78],"#392623",[0,0,0],n+4);
        oval([-.2,-.76,-.08],[3.39,2.16,3.48],iris,[0,0,-6],n+4);
        oval([-.53,-1.74,.27],[2.84,1.49,2.91],"#241b1b",[0,0,-9],n+4);
        oval([-.66-s*1.01,-2.91+s*.16,1.55],[.76,.38,.76],"#fff3d6",[0,0,-12],18);
    }
}
module nose(){
    color("#211f23") difference(){
        loft([[-6.5,0,-22.4,.85,1.15],[-5.9,0,-22.85,2.33,1.98],
            [-4,0,-23.07,4.12,2.77],[-2.6,0,-22.95,4.36,2.69],
            [-1.24,0,-22.4,3.62,2.13],[-.89,0,-22.25,1.63,1.41]],charcoal);
        pair() oval([2.59,-25.05,-3.42],[1.04,1.29,.83],charcoal,[0,-24,21],18);
    }
}
// A curved mouth with raised corners that also reads in a single material.
module smile(){
    oval([0,-15.35,-11.1],[8.65,6.12,4.56],gold);
    color("#40201e") shell([for(i=[-16:16])
        let(t=i/16, r=sqrt(1-.993*t*t))
        [for(j=[0:n-1]) let(a=j*360/n)
            [7.45*t,-19.46+1.86*t*t+2.84*r*cos(a),-9.87+2.71*t*t+3.25*r*sin(a)]]]);
    if(show_tongue) {
        loft([[-14.16,0,-22.37,.55,.48],[-13.73,0,-22.36,1.85,1.01],
              [-12.55,0,-22.21,2.84,1.34],[-11.1,0,-21.84,3.02,1.43],
              [-10.47,0,-21.43,2.49,1.14],[-10.21,0,-21.23,1.3,.65]],"#e87f80");
    }
}
module moustache(){
    oval([3.33,-18.16,-5.73],[5.69,4.99,3.73],cream,[0,-13,0],n+4);
    if(fur) {
       lock([[3.3,-18.7,-4.8],[5.74,-21.5,-4.95],[8.84,-20.64,-6.2],[11.2,-16.2,-7.9]],1.91,1.34,wheat,[0,0,1]);
       lock([[5.4,-15.3,-2.83],[8.4,-19.25,-3.3],[10.8,-17.56,-4.48],[13.34,-13.56,-6.53]],2.09,1.71,gold,[0,0,1]);
    }
}
module fringe(){
    // High, rounded arches leave the inner corners of the eyes clear.
    lock([[.4,-10.31,11],[3.67,-16.96,9.75],[9.35,-15.8,10.8],[14.56,-10.5,5.4]],2.77,1.96,wheat,[0,0,1]);
    lock([[.27,-7.3,13.75],[4.15,-14.6,13.42],[10.67,-13.59,11.55],[15.42,-8.13,7.75]],2.48,1.67,cream,[0,0,1]);
    lock([[.27,-6.2,15],[5,-10.54,15.6],[12.6,-10.95,12.25],[16.3,-5.6,9.13]],2.31,1.69,wheat,[0,0,1]);
    lock([[11.5,-9.7,8],[15.7,-11.4,5],[17.8,-8.6,.7],[19.15,-5.55,-2.74]],3.14,1.91,gold);
    lock([[11,-11.7,2.4],[14.95,-12.3,1],[16.8,-9.4,-4.16],[17.48,-5.6,-7.32]],3.35,1.93,wheat);
    lock([[8.3,-12,-.74],[12,-15.38,-2],[15.5,-12,-7],[14.5,-8.9,-10.75]],2.8,1.83,gold);
    for(i=[0:4]) let(a=i*28-7) rotate([0,0,a])
        lock([[13,0,8],[18.1,.3,5],[19,.9,-3],[16.15,3,-8.4+cos(a*3)]],
               4.45,1.72,i%2?wheat:gold,[0,1,0]);
}
module head(){
    loft([[-14.7,0,-4,4,4],[-13,0,-4,9.2,8.8],[-9,0,-2,14,12.51],
       [-3,0,-.5,17.2,15.5],[3,0,0,17.61,15.65],[8,0,.3,16.5,14.8],
       [12,0,.55,13.6,12.6],[15,0,.7,9.25,8.86],[16.82,0,.5,3.98,4.4],[17.2,0,.5,.9,1]],wheat,n+10);
    for(s=[-1,1]) scale([s,1,1]) ear(s);
    oval([0,-13.41,-3],[6.34,7.93,6.21],gold,[17,0,0]);
    smile();
    for(s=[-1,1]) scale([s,1,1]){
        eye(s);
        if(fur) fringe();
        moustache();
    }
    if(fur) for(s=[-1,1]) scale([s,1,1]) {
        lock([[7.6,-12.65,-6.4],[10.9,-16,-7.9],[10.71,-15.35,-11.32],[9.36,-12.84,-13.64]],2.61,1.63,wheat);
        lock([[5.86,-13.46,-8.24],[7.51,-17.89,-10.44],[7.61,-17.08,-12.74],[5.47,-16.45,-15.15]],2.47,1.68,gold);
    }
    nose();
}
head_z=51;
function tip_z(s)=max([for(p=samples(ear_profile(s),steps))
    head_z+p[0]*cos(head_tilt)-s*p[1]*sin(head_tilt)+p[3]*abs(sin(head_tilt))]);
model_height=max(tip_z(1),tip_z(-1));
factor=height_mm/model_height;
scale([factor,factor,factor]) union(){
    jumper();
    // Blend the inside of the neckline into the skull.
    oval([0,-19,53],[7.7,4.4,3.75],wheat);
    hindquarters();
    for(s=[-1,1]) scale([s,1,1]) {
        leg(false,s);
        leg(true,s);
    }
    translate([0,-32,head_z]) rotate([0,0,head_turn]) rotate([0,head_tilt,0]) head();
}
