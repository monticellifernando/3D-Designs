$fn=64;
x = 50;
y = 30;
z = 10;

ang = 100;

module Soporte(){

    cube([x, y, z], center=true);
    translate([-x/2, 0, -x/2])
        rotate([0,ang,0])
        cube([x, y, z], center=true);
}

module Agugeros(){

    cylinder(r=2, h=x, center=true);
    rotate([0,ang,0])
    cylinder(r=2, h=x, center=true);
}


Soporte();

Agugeros();
