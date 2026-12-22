$fn=60;
// Cajones que usan como laterales las mismas EstanteLateral().
//
// El cajón es una caja parada sobre una placa igual a la del estante:
// la placa sobresale a los costados y corre dentro de las ranuras.
// Así un cajón entra en cualquier ranura donde entra un estante, y se
// imprime de una sola pieza, boca arriba y sin soportes.
//
// Mismo sistema de coordenadas que Estante(): centrado en X,
// frente en Y = -Lat_MedioY, cara de abajo en Z = 0.

include<Estantes.scad>;

// ---------- Parámetros del cajón ----------
Cajon_Ranuras  = 2;    // Cuántos pasos de ranura ocupa en altura
Cajon_Alto     = Cajon_Ranuras*Paso_Ranuras - 2; // Alto total (desde abajo de la placa); 2 mm de luz con lo de arriba
Cajon_Holg_Lat = 0.6;  // Luz entre la pared del cajón y la cara de la lateral
Cajon_Pared    = 1.6;
Cajon_Frente   = 2.4;  // Espesor del frente
Tirador_Ancho  = 40;
Tirador_Sale   = 10;   // Cuánto sobresale hacia adelante
Tirador_Esp    = 2.5;
Cajon_Traba    = false; // true = traba suave al cerrar (misma lengüeta del estante)
Cajon_Divisiones = 0;  // Separadores internos a lo ancho (0 = ninguno)

Cajon_X = Ancho_Modulo - 2*Cajon_Holg_Lat;

echo(str("Cajón: ", Cajon_X, " x ", Placa_Y, " x ", Cajon_Alto,
         " mm   interior útil: ", Cajon_X - 2*Cajon_Pared, " x ",
         Placa_Y - Cajon_Frente - Cajon_Pared, " x ", Cajon_Alto - Estante_Esp));

module Cajon(){
    y0 = -Lat_MedioY;
    // Placa-corredera (misma que el estante). Con Cajon_Traba = true queda
    // un "click" suave en la posición cerrada.
    PlacaCorredera(Cajon_Traba);
    // Caja
    difference(){
        translate([-Cajon_X/2, y0, 0]) cube([Cajon_X, Placa_Y, Cajon_Alto]);
        translate([-Cajon_X/2 + Cajon_Pared, y0 + Cajon_Frente, Estante_Esp])
            cube([Cajon_X - 2*Cajon_Pared, Placa_Y - Cajon_Frente - Cajon_Pared, Cajon_Alto]);
    }
    // Separadores
    if (Cajon_Divisiones > 0)
        for (j=[1:Cajon_Divisiones])
            translate([-Cajon_X/2, y0 + Cajon_Frente + j*(Placa_Y - Cajon_Frente - Cajon_Pared)/(Cajon_Divisiones+1) - 0.6, 0])
                cube([Cajon_X, 1.2, Cajon_Alto*0.8]);
    // Tirador: pestaña arriba del frente, con la parte de abajo a 45° (se imprime sin soporte)
    translate([Tirador_Ancho/2, y0, 0]) rotate([90,0,-90])
        linear_extrude(height = Tirador_Ancho)
            polygon([[0, Cajon_Alto], [Tirador_Sale, Cajon_Alto],
                     [Tirador_Sale, Cajon_Alto - Tirador_Esp],
                     [0, Cajon_Alto - Tirador_Esp - Tirador_Sale]]);
}

// Cajon();
