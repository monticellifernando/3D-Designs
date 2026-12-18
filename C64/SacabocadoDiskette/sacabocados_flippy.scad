// =====================================================================
//  Sacabocados para muesca de escritura en diskettes 5.25" ("flippy")
//  Para usar la cara B en una 1541 / 1571 del Commodore 64.
//
//  El diskette (dado vuelta) hace tope en la esquina superior derecha
//  contra dos paredes. La posición de la muesca se ajusta con parámetros.
//
//  3 piezas, todas imprimibles SIN soportes ni voladizos:
//    "base"   placa con tope en L, matriz y pernos de centrado
//    "guia"   bloque guía del punzón, se apoya sobre el tope en L
//    "punzon" el punzón (imprimir parado, cabeza abajo)
//  Elegir con:  openscad -D 'parte="base"' ...
// =====================================================================

parte = "todo";        // "base", "guia", "punzon", "todo" (vista armada)

// ---------- MEDIR CON CALIBRE EN LA MUESCA ORIGINAL ----------
dist_top = 27.0;       // borde superior del diskette -> borde superior de la muesca
notch_w  = 6.3;        // alto de la muesca (a lo largo del borde)
notch_d  = 3.8;        // profundidad de la muesca (desde el borde hacia adentro)
disk_t   = 1.3;        // espesor del diskette

// ---------- Tolerancias ----------
punch_clr = 0.12;      // juego punzón/matriz por lado (poco = mejor corte)
guide_clr = 0.20;      // juego punzón/guía por lado
pin_clr   = 0.25;      // juego perno/agujero (radio)
slot_gap  = disk_t + 0.6;  // ranura donde entra el disco (= alto del tope en L)

// ---------- Geometría ----------
base_t   = 5;          // espesor de la base (la matriz)
wall_t   = 8;          // ancho del tope en L
margin   = 16;         // material alrededor de la muesca
guide_h  = 22;         // alto del bloque guía
overhang = 1.0;        // la matriz se extiende más allá del borde del disco
pin_d    = 4;          // pernos de centrado
pin_h    = 5;
shear    = 1.5;        // bisel de corte del punzón
head     = [16, 16, 6];

$fn = 48;

// Origen = esquina superior derecha del diskette.
// El disco ocupa x<0 (izquierda) e y<0 (hacia abajo).
die_x0 = -notch_d;                  die_x = notch_d + overhang;
die_y0 = -(dist_top + notch_w);     die_y = notch_w;

x_min = die_x0 - margin;            x_max = wall_t;
y_min = die_y0 - margin;            y_max = wall_t;

pins = [[wall_t/2, y_min + wall_t/2 + 2],        // sobre la pared derecha
        [x_min + wall_t/2 + 2, wall_t/2],        // sobre la pared superior
        [wall_t/2, wall_t/2]];                   // en la esquina

module footprint(h) {
    translate([x_min, y_min, 0]) cube([x_max - x_min, y_max - y_min, h]);
}

module die_hole(clr = 0, h = 100) {
    translate([die_x0 - clr, die_y0 - clr, -1])
        cube([die_x + 2*clr, die_y + 2*clr, h]);
}

module base() {
    difference() {
        union() {
            footprint(base_t);
            // tope en L (pared derecha y pared superior)
            translate([0, y_min, 0])     cube([wall_t, y_max - y_min, base_t + slot_gap]);
            translate([x_min, 0, 0])     cube([x_max - x_min, wall_t, base_t + slot_gap]);
            // pernos de centrado para la guía
            for (p = pins) translate([p[0], p[1], base_t + slot_gap - 0.01])
                cylinder(d = pin_d, h = pin_h);
        }
        die_hole(0);
        // alivio debajo de la matriz para que caiga el recorte
        translate([die_x0 - 0.8, die_y0 - 0.8, -0.01])
            cube([die_x + 1.6, die_y + 1.6, base_t - 2]);
    }
}

module guia() {   // se imprime tal cual: cara de abajo sobre la cama
    difference() {
        footprint(guide_h);
        die_hole(guide_clr);
        for (p = pins) translate([p[0], p[1], -1])
            cylinder(r = pin_d/2 + pin_clr, h = guide_h + 2);
        // flecha grabada marcando la esquina del disco
        translate([x_min + 6, y_min + 6, guide_h - 0.8])
            linear_extrude(1) text("B", size = 9, font = "Liberation Sans:style=Bold");
    }
}

// Punzón: con la cabeza apoyada sobre la guía, el lado corto del bisel
// atraviesa el disco y entra 0.8 mm en la matriz.
punch_len = slot_gap + guide_h + shear + 0.8;
module punzon() {
    px = die_x - 2*punch_clr;
    py = die_y - 2*punch_clr;
    translate([-head[0]/2, -head[1]/2, 0]) cube(head);
    translate([-px/2, -py/2, head[2] - 0.01])
        hull() {
            cube([px, py, punch_len - shear]);
            translate([px - 0.01, 0, 0]) cube([0.01, py, punch_len]);   // lado del borde del disco
        }
}

if (parte == "base") base();
else if (parte == "guia") guia();
else if (parte == "punzon") punzon();
else {
    base();
    color("steelblue") translate([0, 0, base_t + slot_gap]) guia();
    color("orange")
        translate([die_x0 + die_x/2, die_y0 + die_y/2, base_t + slot_gap + guide_h + head[2] + 8])
            mirror([0, 0, 1]) punzon();
    %translate([-133.35, -133.35, base_t]) cube([133.35, 133.35, disk_t]);
}
