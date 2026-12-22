$fn=60;
// Accesorios que van ARRIBA de los palos, montados sobre el clip.
//
// El clip es el mismo de AgarreClip.scad, pero hecho como perfil 2D
// extruido (da la misma forma) y con el ancho como parámetro, así cada
// accesorio puede tener su propio ancho.
//
// Todos (menos el vaso del portalápices) son un perfil en el plano YZ
// extruido en X: se imprimen ACOSTADOS, sobre una cara lateral, sin
// soportes y con las capas a favor del "click".
//
// Coordenadas: como AgarreClip.scad: palos centrados en Z = 0,
// adelante = -Y. Para ponerlo en el ensamble bajar Espesor en Z.

include<Medidas.scad>;

// ---------- Clip ----------
Clip_Tope  = D_Palo/2 + Espesor + 0.5;   // Z de la cara de arriba del clip (14.5)
Clip_Corte = D_Palo/2 - D_Palo/1.2;      // Z donde termina el clip abajo (-8)
Clip_Plano = (Prof - D_Palo)/2;          // Medio ancho de la parte plana de arriba

module PerfilClip(){
    difference(){
        offset(r = D_Palo/2) square([Prof - D_Palo, 2*Espesor + 1], center = true);
        offset(r = (D_Palo - Espesor + 1)/2)
            square([Prof - D_Palo - 2*DistanciaAlBorde + 1, 1], center = true);
        translate([-Prof, Clip_Corte - 2*Prof]) square([2*Prof, 2*Prof]);
    }
}

// Une un perfil al clip con acuerdos redondeados en las esquinas internas
module SobreClip(r = 4){
    union(){
        PerfilClip();
        offset(r = -r) offset(delta = r) union(){
            translate([-Clip_Plano, Clip_Tope - 2]) square([2*Clip_Plano, 2]);
            children();
        }
    }
}

module Extruir(ancho){
    rotate([90,0,90]) linear_extrude(height = ancho, center = true) children();
}

module Clip(ancho = 20){ Extruir(ancho) PerfilClip(); }

// ---------- Porta celular ----------
Cel_Ancho     = 70;   // Ancho de la pieza (X)
Cel_Espesor   = 13;   // Espesor del celular CON funda + juego
Cel_Angulo    = 70;   // Inclinación del respaldo respecto de la horizontal
Cel_Respaldo  = 75;   // Largo del respaldo
Cel_Labio     = 10;   // Alto del labio de adelante
Cel_Pared     = 4;
Cel_Elevacion = 18;   // Altura del asiento sobre el clip (lugar para el conector)
Cel_PosY      = 5;    // Posición en Y del respaldo
Cel_Cable     = 14;   // Ancho de la ranura para el cable (0 = sin ranura)

module CelLocal(){   // Perfil en coordenadas del celular (Y' adelante<0, Z' a lo largo del respaldo)
    P = Cel_Pared; T = Cel_Espesor;
    offset(r = 1) offset(delta = -1) union(){
        translate([0, -P]) square([P, Cel_Respaldo + P]);
        translate([-(T + P), -P]) square([T + 2*P, P]);
        translate([-(T + P), -P]) square([P, Cel_Labio + P]);
    }
}
module CelUbicar(){
    translate([Cel_PosY, Clip_Tope + Cel_Elevacion]) rotate(-(90 - Cel_Angulo)) children();
}
module PerfilCelular(){
    SobreClip(){
        CelUbicar() CelLocal();
        hull(){
            CelUbicar() translate([-(Cel_Espesor + Cel_Pared), -Cel_Pared])
                square([Cel_Espesor + 2*Cel_Pared, Cel_Pared]);
            translate([Cel_PosY - Cel_Espesor - Cel_Pared - 12, Clip_Tope - 1])
                square([Cel_Espesor + 2*Cel_Pared + 30, 1]);
        }
    }
}
module PortaCelular(){
    difference(){
        Extruir(Cel_Ancho) PerfilCelular();
        if (Cel_Cable > 0)   // Ranura para el conector: atraviesa asiento y labio
            Extruir(Cel_Cable) CelUbicar()
                translate([-(Cel_Espesor + Cel_Pared + 1), -Cel_Pared - Cel_Elevacion + 5])
                    square([Cel_Espesor + Cel_Pared, Cel_Labio + Cel_Pared + Cel_Elevacion]);
    }
}

// ---------- Soporte para joystick (mando de consola) ----------
// Un poste angosto que entra entre las dos empuñaduras;
// el mando queda apoyado arriba, en una cuna con bordes.
Joy_Ancho  = 24;   // Ancho del poste (X): tiene que entrar entre las empuñaduras
Joy_Alto   = 80;   // Alto del poste sobre el clip (más largo que las empuñaduras)
Joy_Poste  = 16;   // Espesor del poste (Y)
Joy_Apoyo  = 60;   // Largo de la cuna de arriba (Y)
Joy_Borde  = 6;    // Alto de los bordes de la cuna
Joy_PosY   = 0;

module PerfilJoystick(){
    SobreClip(r = 6){
        translate([Joy_PosY - Joy_Poste/2, Clip_Tope - 1]) square([Joy_Poste, Joy_Alto]);
        // Cuna: placa con bordes redondeados en las puntas
        translate([Joy_PosY, Clip_Tope + Joy_Alto]) {
            translate([-Joy_Apoyo/2, -4]) square([Joy_Apoyo, 4]);
            for (s=[-1,1]) translate([s*(Joy_Apoyo/2 - 2.5), 0]) hull(){
                translate([0, -4]) circle(r = 2.5);
                translate([0, Joy_Borde - 2.5]) circle(r = 2.5);
            }
        }
        // Refuerzo en la base del poste
        translate([Joy_PosY, Clip_Tope])
            polygon([[-Joy_Poste/2 - 14, 0], [Joy_Poste/2 + 14, 0], [Joy_Poste/2, 18], [-Joy_Poste/2, 18]]);
    }
}
module SoporteJoystick(){ Extruir(Joy_Ancho) PerfilJoystick(); }

// ---------- Portalápices (2 piezas: clip con riel + vaso) ----------
// El vaso no se puede imprimir junto con el clip sin soportes, así que
// el clip lleva un riel cola de milano y el vaso se desliza sobre él.
// Este mismo clip con riel sirve de base para cualquier otro accesorio.
Riel_Cuello = 14;   // Ancho del riel pegado al clip
Riel_Cabeza = 20;   // Ancho del riel arriba
Riel_Alto   = 5;
Riel_Holg   = 0.3;  // Juego (por lado)

Lap_D         = 70;   // Diámetro del vaso
Lap_Alto      = 95;
Lap_Pared     = 2;
Lap_Tope      = 4;    // La ranura no atraviesa: hace de tope
Lap_Divisiones = 0;   // 0 = vaso entero, 2 = cruz, 3 = estrella de 6

Lap_Fondo = Riel_Alto + Riel_Holg + 2.5;

module PerfilRiel(h = 0){   // h = juego
    polygon([[-Riel_Cuello/2 - h, -0.01], [Riel_Cuello/2 + h, -0.01],
             [Riel_Cabeza/2 + h, Riel_Alto + h], [-Riel_Cabeza/2 - h, Riel_Alto + h]]);
}
module ClipRiel(ancho = Lap_D - Lap_Tope - 0.5){
    Extruir(ancho) union(){
        PerfilClip();
        translate([0, Clip_Tope]) PerfilRiel();
    }
}
// Vaso parado sobre Z = 0, centrado. La ranura entra por -X.
module Portalapices(){
    difference(){
        cylinder(d = Lap_D, h = Lap_Alto);
        translate([0, 0, Lap_Fondo]) cylinder(d = Lap_D - 2*Lap_Pared, h = Lap_Alto);
        // Ranura cola de milano
        translate([-Lap_D/2 - 1, 0, 0]) rotate([90,0,90])
            linear_extrude(height = Lap_D + 1 - Lap_Tope) PerfilRiel(Riel_Holg);
        // Chaflán de la boca de entrada
        hull(){
            translate([-Lap_D/2 - 1, 0, 0]) rotate([90,0,90])
                linear_extrude(height = 0.01) PerfilRiel(Riel_Holg + 1.5);
            translate([-Lap_D/2 + 3, 0, 0]) rotate([90,0,90])
                linear_extrude(height = 0.01) PerfilRiel(Riel_Holg);
        }
    }
    if (Lap_Divisiones > 0)
        for (i=[0:Lap_Divisiones-1]) rotate(i*180/Lap_Divisiones)
            translate([0, 0, Lap_Fondo + Lap_Alto*0.35]) cube([Lap_D - Lap_Pared, 1.6, Lap_Alto*0.7], center = true);
}

// Clip(20);
// PortaCelular();
// SoporteJoystick();
// ClipRiel();
// translate([0,0,Clip_Tope]) Portalapices();

// ---------- Soporte diagonal para joystick (agarra 2 palos) ----------
// Una cuña inclinada que entra entre las empuñaduras: el mando apoya la
// panza en la rampa y la "U" entre las empuñaduras queda trabada contra
// la cuña, así no se resbala. Las empuñaduras apoyan en los palos.
// El clip abraza sólo Joy2_Palos palos (de Joy2_Primero en adelante) y
// hace "click" por debajo del centro de los palos.
Joy2_Palos      = 2;     // Cuántos palos abraza
Joy2_Primero    = 2;     // Índice del primer palo (0 = el de adelante)
Joy2_Pared      = 1.6;   // Pared del clip: tiene que entrar en la luz entre palos (EntrePalos)
Joy2_Holg       = 0.3;   // Juego radial alrededor del palo
Joy2_Corte      = D_Palo/2 - D_Palo/1.2; // Z donde termina el clip (-8, como AgarreClip): pasa los 180° y cierra para el click
Joy2_Ancho      = 30;    // Ancho (X): tiene que entrar entre las empuñaduras
Joy2_Angulo     = 30;    // Inclinación de la rampa respecto de la horizontal
Joy2_Rampa      = 45;    // Largo de la rampa
Joy2_Alto       = 30;    // Alto de la parte baja (adelante) sobre los palos
Joy2_Placa      = 4;     // Espesor de la rampa
Joy2_Col_Base   = 18;    // Ancho (Y) de la columna abajo
Joy2_Col_Arriba = 10;    // Ancho (Y) de la columna arriba
Joy2_Acuerdo    = 6;     // Radio de los acuerdos columna-base y columna-rampa
Joy2_Labio_R    = 12;    // Radio interior de la lengüeta de adelante (cuarto de círculo)
Joy2_Labio_Esp  = 3;     // Espesor de la lengüeta
// La rampa útil va desde la lengüeta hasta la punta de atrás (Joy2_Rampa).

function Joy2_Y(i) = -Prof/2 + (D_Palo + EntrePalos)*(i + 1/2);
Joy2_Yc  = (Joy2_Y(Joy2_Primero) + Joy2_Y(Joy2_Primero + Joy2_Palos - 1))/2;
Joy2_Ri  = D_Palo/2 + Joy2_Holg;
Joy2_Top = Joy2_Ri + Joy2_Pared;   // Z de la cara de arriba del clip

module PerfilClipPalos(){
    difference(){
        hull() for (i=[Joy2_Primero : Joy2_Primero + Joy2_Palos - 1])
            translate([Joy2_Y(i), 0]) circle(r = Joy2_Ri + Joy2_Pared);
        hull() for (i=[Joy2_Primero : Joy2_Primero + Joy2_Palos - 1])
            translate([Joy2_Y(i), 0]) circle(r = Joy2_Ri);
        translate([-Prof, Joy2_Corte - 2*Prof]) square([2*Prof, 2*Prof]);
    }
}

// Lengüeta en cuarto de círculo (coordenadas de la rampa: u a lo largo, v hacia arriba)
module LabioCurvo(){
    R = Joy2_Labio_R; t = Joy2_Labio_Esp;
    translate([R, R]) intersection(){
        difference(){ circle(r = R + t); circle(r = R); }
        translate([-(R + t), -(R + t) - 0.01]) square(R + t + 0.01);
    }
    translate([-t/2, R]) circle(d = t);          // punta redondeada
}

module PerfilJoystickDiagonal(){
    run  = Joy2_Rampa*cos(Joy2_Angulo);
    rise = Joy2_Rampa*sin(Joy2_Angulo);
    y0 = Joy2_Yc - run/2;
    zf = Joy2_Top + Joy2_Alto;          // borde de adelante de la rampa
    zc = zf + rise/2;                   // rampa en el eje de la columna
    union(){
        PerfilClipPalos();
        difference(){
            offset(r = -Joy2_Acuerdo) offset(delta = Joy2_Acuerdo)   // acuerdos en las uniones
            union(){
                // tapa del clip
                translate([Joy2_Y(Joy2_Primero), Joy2_Top - 3])
                    square([Joy2_Y(Joy2_Primero + Joy2_Palos - 1) - Joy2_Y(Joy2_Primero), 3]);
                // columna (un poco más ancha abajo)
                polygon([[Joy2_Yc - Joy2_Col_Base/2, Joy2_Top - 3], [Joy2_Yc + Joy2_Col_Base/2, Joy2_Top - 3],
                         [Joy2_Yc + Joy2_Col_Arriba/2, zc - 1], [Joy2_Yc - Joy2_Col_Arriba/2, zc - 1]]);
                // rampa
                translate([y0, zf]) rotate(Joy2_Angulo)
                    offset(r = 1) offset(delta = -1)
                        translate([Joy2_Labio_R - 1, -Joy2_Placa]) square([Joy2_Rampa - Joy2_Labio_R + 1, Joy2_Placa]);
            }
            // Todo lo que asome sobre la cara de apoyo se recorta: la rampa queda plana
            translate([y0, zf]) rotate(Joy2_Angulo) translate([-50, 0]) square([Joy2_Rampa + 100, 100]);
            // Nada puede meterse en el hueco de los palos
            hull() for (i=[Joy2_Primero : Joy2_Primero + Joy2_Palos - 1])
                translate([Joy2_Y(i), 0]) circle(r = Joy2_Ri);
            translate([-Prof, -2*Prof]) square([2*Prof, 2*Prof]);
        }
        // Lengüeta de adelante, curva
        translate([y0, zf]) rotate(Joy2_Angulo) LabioCurvo();
    }
}
module SoporteJoystickDiagonal(){ Extruir(Joy2_Ancho) PerfilJoystickDiagonal(); }
// SoporteJoystickDiagonal();
