$fn=90;
// Elegí la pieza y exportá el STL (F6 + F7). Cada una ya está orientada
// para imprimir sin soportes.

include<Cajones.scad>;
include<Accesorios.scad>;
use<AgarrePalos.scad>;

Pieza = "joystick_diag"; // [lateral, lateral_1cara, estante, cajon, clip, celular, joystick, clip_riel, portalapices, joystick_diag, agarre]

if (Pieza == "lateral")       rotate([0,-90,0]) translate([Lat_Esp/2,0,0]) EstanteLateral(2);
if (Pieza == "lateral_1cara") rotate([0,-90,0]) translate([Lat_Esp/2,0,0]) EstanteLateral(1);
if (Pieza == "estante")       Estante();
if (Pieza == "cajon")         Cajon();
// Los de clip van acostados (perfil apoyado en la cama)
if (Pieza == "clip")          rotate([0,-90,0]) translate([10,0,0]) Clip(20);
if (Pieza == "celular")       rotate([0,-90,0]) translate([Cel_Ancho/2,0,0]) PortaCelular();
if (Pieza == "joystick")      rotate([0,-90,0]) translate([Joy_Ancho/2,0,0]) SoporteJoystick();
if (Pieza == "clip_riel")     rotate([0,-90,0]) translate([(Lap_D - Lap_Tope - 0.5)/2,0,0]) ClipRiel();
if (Pieza == "portalapices")  Portalapices();
if (Pieza == "joystick_diag") rotate([0,-90,0]) translate([Joy2_Ancho/2,0,0]) SoporteJoystickDiagonal();
// Agarre suelto: para cambiar palos/ancho/plataforma usá AgarrePalos.scad directamente
if (Pieza == "agarre")        rotate([0,-90,0]) translate([10,0,0]) AgarrePalos(n = 2, ancho = 20);
