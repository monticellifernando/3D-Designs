$fn=40;
// Vista de todo armado (no es para imprimir; para eso está Imprimir.scad)
// Nota: no incluye AgarreClip.scad porque ese archivo redefine Ancho = 20
// y pisa el Ancho = 30 de Medidas.scad. Clip(ancho) de Accesorios.scad
// es la misma pieza con el ancho como parámetro.

include<SoporteLateral.scad>;
include<Cajones.scad>;
include<Accesorios.scad>;

Largo_Palos = 600;   // Distancia entre los centros de los dos soportes
Ver_Palos   = true;

// X de cada lateral (pueden ser las que quieras)
X_Lat1 = 70;
X_Lat2 = X_Lat1 + Ancho_Modulo + Lat_Esp;
X_Lat3 = X_Lat2 + Ancho_Modulo + Lat_Esp;

module Palos(){
    color("BurlyWood") for (i=[0:N_Palos-1])
        translate([-Ancho/2 + Espesor, Y_Palo(i), Z_Palo]) rotate([0,90,0])
            cylinder(d = D_Palo, h = Largo_Palos + Ancho - 2*Espesor);
}

color("DimGray") { Soporte(); translate([Largo_Palos,0,0]) mirror([1,0,0]) Soporte(); }
if (Ver_Palos) Palos();

// Estantes y cajones debajo de los palos
color("SteelBlue") for (x=[X_Lat1, X_Lat2, X_Lat3]) translate([x,0,0]) EstanteLateral();
// Módulo 1: cajón abajo + estante arriba
color("Orange") translate([(X_Lat1+X_Lat2)/2, 0, Z_Ranura(0)]) Cajon();
color("Gold")   translate([(X_Lat1+X_Lat2)/2, 0, Z_Ranura(2)]) Estante();
// Módulo 2: dos cajones
color("Orange") translate([(X_Lat2+X_Lat3)/2, 0, Z_Ranura(0)]) Cajon();
color("Coral")  translate([(X_Lat2+X_Lat3)/2, 0, Z_Ranura(2)]) Cajon();

// Accesorios arriba de los palos
translate([0,0,Z_Palo]) {
    color("Teal")       translate([360,0,0]) PortaCelular();
    color("Crimson")    translate([440,0,0]) SoporteJoystickDiagonal();
    color("SlateGray")  translate([510,0,0]) ClipRiel();
    color("MediumSeaGreen") translate([510 + Lap_Tope/2,0,Clip_Tope]) Portalapices();
    color("Black")      translate([300,0,0]) Clip(20);
}
