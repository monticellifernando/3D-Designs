$fn=60;
// Sistema de estantes que va DEBAJO de los palos.
//
// - EstanteLateral(): placa con agujeros pasantes para los palos y ranuras
//   horizontales en las caras. Va apoyada en la mesa (igual que los soportes).
//   Las ranuras están en las dos caras, así una lateral del medio sirve
//   para dos módulos (estante a la izquierda y otro a la derecha).
// - Estante(): placa que entra deslizando desde adelante en las ranuras
//   de dos laterales enfrentadas.
//
// Sistema de coordenadas = el de SoporteLateral.scad:
//   Y = profundidad (adelante = -Y), Z = 0 cerca de la parte de arriba,
//   palos a Z = -Espesor, mesa a Z = -Alto.
//   La lateral es una placa de espesor Lat_Esp en X, centrada en X = 0.

include<Medidas.scad>;

// ---------- Parámetros del sistema de estantes ----------
Holgura_Palo   = 0.6;  // Juego en el diámetro del agujero para el palo
Lat_Esp        = 8;    // Espesor de la placa lateral (X)
Ranura_Prof    = 2.5;  // Profundidad de cada ranura (en cada cara)
Estante_Esp    = 3;    // Espesor de la placa del estante
Holg_Ranura    = 0.4;  // Juego de la placa dentro de la ranura (en Z)
Holg_Fondo     = 0.4;  // Juego entre el canto del estante y el fondo de la ranura
Tope_Trasero   = 3;    // Las ranuras no llegan atrás: tope para que no se salga por detrás
Primera_Ranura = 4;    // Altura desde la mesa de la ranura más baja
Paso_Ranuras   = 16;   // Distancia entre ranuras
Ancho_Modulo   = 80;   // Luz libre entre dos laterales (X)
Ranuras_Caras  = 2;    // 2 = ranuras en las dos caras, 1 = sólo en la cara +X

// ---------- Derivados ----------
Ranura_Ancho = Estante_Esp + Holg_Ranura;
D_Agujero    = D_Palo + Holgura_Palo;
Paso_Palos   = D_Palo + EntrePalos;
function Y_Palo(i) = -Prof/2 + Paso_Palos*(i + 1/2);
Z_Palo       = -Espesor;

Lat_MedioY   = Y_Palo(N_Palos-1) + D_Agujero/2 + Espesor; // media profundidad de la lateral
Lat_Prof     = 2*Lat_MedioY;

// La ranura más alta tiene que quedar 3 mm por debajo de los agujeros
Z_Max_Ranura = (Z_Palo - D_Agujero/2 - 3) + Alto;       // medido desde la mesa
N_Ranuras    = floor((Z_Max_Ranura - Primera_Ranura - Ranura_Ancho)/Paso_Ranuras) + 1;
function Z_Ranura(k) = -Alto + Primera_Ranura + k*Paso_Ranuras; // Z absoluta del piso de la ranura k

Largo_Ranura = Lat_Prof - Tope_Trasero;
// Placa que entra en las ranuras (la usan el estante y el cajón)
Placa_X      = Ancho_Modulo + 2*(Ranura_Prof - Holg_Fondo);
Placa_Y      = Largo_Ranura - 0.5;

echo(str("Lateral: ", Lat_Prof, " x ", Alto + Z_Palo + D_Agujero/2 + Espesor, " x ", Lat_Esp,
         " mm   Ranuras: ", N_Ranuras, " (desde la mesa: ",
         [for (k=[0:N_Ranuras-1]) Primera_Ranura + k*Paso_Ranuras], ")"));

// ---------- Lateral ----------
module PerfilLateral(){
    difference(){
        union(){
            // Parte de arriba redondeada que abraza los palos
            hull() for (i=[0:N_Palos-1])
                translate([Y_Palo(i), Z_Palo]) circle(d = D_Agujero + 2*Espesor);
            // Cuerpo hasta la mesa
            translate([-Lat_MedioY, -Alto]) square([Lat_Prof, Alto + Z_Palo]);
        }
        for (i=[0:N_Palos-1]) translate([Y_Palo(i), Z_Palo]) circle(d = D_Agujero);
    }
}

// Ranura con boca abocinada adelante para que entre fácil
module Ranura(){
    x0 = Lat_Esp/2 - Ranura_Prof;
    // canal recto
    translate([x0, -Lat_MedioY - 1, 0])
        cube([Ranura_Prof + 1, Largo_Ranura + 1, Ranura_Ancho]);
    // abocinado de entrada
    hull(){
        translate([x0, -Lat_MedioY + 2, 0]) cube([Ranura_Prof + 1, 0.01, Ranura_Ancho]);
        translate([x0 - 0.8, -Lat_MedioY - 0.01, -1]) cube([Ranura_Prof + 1.8, 0.01, Ranura_Ancho + 2]);
    }
}

module EstanteLateral(caras = Ranuras_Caras){
    difference(){
        rotate([90,0,90]) linear_extrude(height = Lat_Esp, center = true) PerfilLateral();
        for (k=[0:N_Ranuras-1]) translate([0,0,Z_Ranura(k)]){
            Ranura();
            if (caras == 2) mirror([1,0,0]) Ranura();
        }
    }
}

// ---------- Estante ----------
Estante_Labio_Del = 6; // Alto del labio de adelante (0 = sin labio)
Estante_Labio_Tra = 6; // Alto del labio de atrás  (0 = sin labio)
Labio_Esp         = 2;

// Centrado en X entre las dos laterales, frente en Y = -Lat_MedioY,
// cara de abajo en Z = 0 (se baja a Z_Ranura(k) para ubicarlo)
module Estante(){
    xl = Ancho_Modulo - 1;   // los labios no entran en la ranura
    translate([-Placa_X/2, -Lat_MedioY, 0]) cube([Placa_X, Placa_Y, Estante_Esp]);
    if (Estante_Labio_Del > 0)
        translate([-xl/2, -Lat_MedioY, 0]) cube([xl, Labio_Esp, Estante_Esp + Estante_Labio_Del]);
    if (Estante_Labio_Tra > 0)
        translate([-xl/2, -Lat_MedioY + Placa_Y - Labio_Esp, 0]) cube([xl, Labio_Esp, Estante_Esp + Estante_Labio_Tra]);
}

// EstanteLateral();
// Estante();
