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
Holg_Ranura    = 0.6;  // Juego total de la placa dentro de la ranura (en Z): 0.3 por lado para que el cajón deslice
Holg_Fondo     = 0.4;  // Juego entre el canto de la placa y el fondo de cada ranura (0.8 total en X)
Tope_Trasero   = 3;    // Las ranuras no llegan atrás: tope para que no se salga por detrás
Primera_Ranura = 4;    // Altura desde la mesa de la ranura más baja
Paso_Ranuras   = 16;   // Distancia entre ranuras
Ancho_Modulo   = 80;   // Luz libre entre dos laterales (X)
Ranuras_Caras  = 2;    // 2 = ranuras en las dos caras, 1 = sólo en la cara +X

// ---------- Traba del estante ----------
// Cada canto de la placa tiene una lengüeta elástica (cortada en la misma
// placa) con un diente que, al terminar de entrar, cae en una muesca del
// fondo de la ranura: "click" y el estante queda fijo. Se saca tirando fuerte.
// Las muescas de cada cara de la lateral están a distinta profundidad, así
// no se debilita la lateral donde coinciden dos ranuras.
// Los cajones NO llevan lengüeta: pasan sobre las muescas sin trabarse.
Traba_Largo   = 25;   // Largo de la lengüeta
Traba_Ancho   = 3;    // Ancho de la lengüeta (lo que flexiona)
Traba_Corte   = 1.2;  // Ancho del corte que la separa de la placa
Traba_Sale    = 1.0;  // Cuánto sobresale el diente del canto de la placa
Traba_Y_Izq   = 30;   // Desde el frente: diente del canto -X (muesca en la cara +X de la lateral)
Traba_Y_Der   = 50;   // Desde el frente: diente del canto +X (muesca en la cara -X de la lateral)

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
Traba_Muesca = Traba_Sale - Holg_Fondo + 0.3;   // profundidad de la muesca en el fondo de la ranura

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

// Perfil (en planta) del diente / la muesca: rampas a los dos lados
module PerfilDiente(sale, extra = 0){
    polygon([[0, -2.5 - extra], [sale, -0.5 - extra], [sale, 0.5 + extra], [0, 2.5 + extra]]);
}

// Ranura con boca abocinada adelante para que entre fácil.
// y_muesca: distancia desde el frente a la muesca de la traba (<0 = sin muesca)
module Ranura(y_muesca = -1){
    x0 = Lat_Esp/2 - Ranura_Prof;
    // canal recto
    translate([x0, -Lat_MedioY - 1, 0])
        cube([Ranura_Prof + 1, Largo_Ranura + 1, Ranura_Ancho]);
    // abocinado de entrada
    hull(){
        translate([x0, -Lat_MedioY + 2, 0]) cube([Ranura_Prof + 1, 0.01, Ranura_Ancho]);
        translate([x0 - 0.8, -Lat_MedioY - 0.01, -1]) cube([Ranura_Prof + 1.8, 0.01, Ranura_Ancho + 2]);
    }
    // muesca para la traba, metida en el fondo de la ranura
    if (y_muesca >= 0)
        translate([x0 + 0.01, -Lat_MedioY + y_muesca, 0]) mirror([1,0,0])
            linear_extrude(height = Ranura_Ancho) PerfilDiente(Traba_Muesca + 0.01, 0.3);
}

module EstanteLateral(caras = Ranuras_Caras){
    difference(){
        rotate([90,0,90]) linear_extrude(height = Lat_Esp, center = true) PerfilLateral();
        for (k=[0:N_Ranuras-1]) translate([0,0,Z_Ranura(k)]){
            Ranura(Traba_Y_Izq);                          // cara +X
            if (caras == 2) mirror([1,0,0]) Ranura(Traba_Y_Der);   // cara -X
        }
    }
}

// ---------- Estante ----------
Estante_Labio_Del = 6; // Alto del labio de adelante (0 = sin labio)
Estante_Labio_Tra = 6; // Alto del labio de atrás  (0 = sin labio)
Labio_Esp         = 2;

// Placa que corre en las ranuras (estante y cajón). Centrada en X,
// frente en Y = -Lat_MedioY, cara de abajo en Z = 0.
module PlacaCorredera(traba = true){
    y0 = -Lat_MedioY;
    // canto -X (lado = -1) con diente a Traba_Y_Izq, canto +X (lado = 1) a Traba_Y_Der
    module Lengueta(lado, yd){
        ext = Placa_X/2;                 // canto de la placa
        fin = yd + 3.5;                  // punta libre de la lengüeta
        ini = fin - Traba_Largo;         // raíz
        mirror([lado < 0 ? 1 : 0, 0, 0]) {
            // cortes: uno a lo largo y otro que libera la punta
            translate([ext - Traba_Ancho - Traba_Corte, y0 + ini, -1])
                cube([Traba_Corte, Traba_Largo + Traba_Corte, Estante_Esp + 2]);
            translate([ext - Traba_Ancho - Traba_Corte, y0 + fin, -1])
                cube([Traba_Ancho + Traba_Corte + 1, Traba_Corte, Estante_Esp + 2]);
        }
    }
    module Diente(lado, yd){
        mirror([lado < 0 ? 1 : 0, 0, 0])
            translate([Placa_X/2 - 0.5, y0 + yd, 0])
                linear_extrude(height = Estante_Esp) PerfilDiente(Traba_Sale + 0.5);
    }
    difference(){
        translate([-Placa_X/2, y0, 0]) cube([Placa_X, Placa_Y, Estante_Esp]);
        if (traba) { Lengueta(-1, Traba_Y_Izq); Lengueta(1, Traba_Y_Der); }
    }
    if (traba) { Diente(-1, Traba_Y_Izq); Diente(1, Traba_Y_Der); }
}

module Estante(traba = true){
    xl = Ancho_Modulo - 1;   // los labios no entran en la ranura
    PlacaCorredera(traba);
    if (Estante_Labio_Del > 0)
        translate([-xl/2, -Lat_MedioY, 0]) cube([xl, Labio_Esp, Estante_Esp + Estante_Labio_Del]);
    if (Estante_Labio_Tra > 0)
        translate([-xl/2, -Lat_MedioY + Placa_Y - Labio_Esp, 0]) cube([xl, Labio_Esp, Estante_Esp + Estante_Labio_Tra]);
}

// EstanteLateral();
// Estante();
