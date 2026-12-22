// =====================================================================
//  Riel VERTICAL para macetas impresas (palo de escoba)
//  Inspirado en "The Rail v2" de LoftedGoods (Thangs)
//
//  Piezas:
//   - soporte   : arriba y abajo del palo (la misma pieza, girada)
//   - montura   : abraza el palo desde el costado (se agrega con el palo
//                 ya instalado) y tiene el riel cola de milano adelante
//   - cuna      : se mete desde abajo en la montura y la traba al palo;
//                 con el peso de la maceta aprieta todavía más
//   - maceta    : con el zócalo (ranura cola de milano) en la espalda
//   - bandeja   : base desmontable escondida; sale hacia adelante para
//                 tirar el agua
//
//  Ejes del modelo armado: X = a lo ancho de la pared, Y = hacia afuera
//  de la pared (pared en Y=0), Z = arriba (eje del palo). Medidas en mm.
// =====================================================================

/* [Qué pieza generar] */
pieza = "armado"; // [armado, soporte, montura, cuna, maceta, bandeja, todas]
// Tamaño de maceta (y su bandeja)
tamano = "grande"; // [chica, grande, personalizada]

/* [Palo] */
// Medilo con calibre: los palos de escoba varían entre 21 y 24 mm
diametro_palo = 22;
holgura_soporte = 0.6;
holgura_montura = 0.4;
// Distancia de la pared al centro del palo
separacion_pared = 30;

/* [Soporte de pared] */
ancho_soporte = 30;        // a lo largo del palo
profundidad_encastre = 24;
pared_soporte = 5;
largo_placa = 80;          // queda horizontal, con un tornillo a cada lado
espesor_placa = 6;
diametro_tornillo = 4.6;   // tornillo 4–4,5 mm para tarugo de 6
diametro_cabeza = 9;
diametro_tornillo_traba = 2.8;

/* [Montura y cuña] */
alto_montura = 40;
pared_montura = 4.5;
lado_abertura = 1;         // [1:derecha, -1:izquierda] por dónde entra el palo
angulo_cuna = 3;           // inclinación de las guías de la cuña
apriete_cuna = 0.3;        // interferencia al quedar la cuña al ras
juego_cuna = 0.2;

/* [Cola de milano] */
ancho_riel = 14;           // ancho exterior abajo (el riel se angosta hacia arriba)
profundidad_riel = 5;
angulo_riel = 60;
conicidad = 1.5;           // cuánto se angosta en el alto de la montura
juego_riel = 0.25;

/* [Maceta personalizada] */
ancho_maceta = 140;
fondo_maceta = 110;
alto_maceta = 130;
radio_frente = 28;
radio_atras = 4;
pared_maceta = 2.4;
piso_maceta = 2.4;
diametro_drenaje = 5;

/* [Bandeja] */
alto_banda = 14;           // franja inferior de la maceta que tapa la bandeja
pared_bandeja = 2.0;
juego_bandeja = 0.3;
prof_agua = 12;            // profundidad útil de la bandeja
piso_bandeja = 1.6;

/* [Oculto] */
$fn = 96;
e = 0.01;

// ------------------------------------------------- tamaños
W  = tamano == "chica" ? 100 : tamano == "grande" ? 140 : ancho_maceta;
Dp = tamano == "chica" ?  80 : tamano == "grande" ? 110 : fondo_maceta;
Hp = tamano == "chica" ?  95 : tamano == "grande" ? 130 : alto_maceta;
rf = tamano == "chica" ?  22 : tamano == "grande" ?  28 : radio_frente;
rb = radio_atras;

// ------------------------------------------------- derivadas
S   = separacion_pared;
Rs  = (diametro_palo + holgura_soporte) / 2;
Ro  = Rs + pared_soporte;
R   = (diametro_palo + holgura_montura) / 2;   // agujero de la montura
Rm  = R + pared_montura;                         // exterior de la montura
Hm  = alto_montura;
ancho_bloque = ancho_riel + 12;
frente_m = S + Rm + 1.5;                         // cara frontal de la montura
avance = profundidad_riel * tan(90 - angulo_riel);
g   = 1.2;                                       // profundidad de las guías de la cuña
xg0 = 6;                                         // posición media de las guías
tb  = pared_bandeja;
cb  = juego_bandeja;
zg  = alto_banda - 5;                            // altura de la guía de la bandeja
y_lab = 10;                                      // la bandeja no sube atrás de esto

// =====================================================================
//  Utilidades
// =====================================================================
module gota_y(d, largo) {          // agujero horizontal sin soportes
    rotate([-90, 0, 0]) linear_extrude(largo)
        hull() { circle(d = d); translate([d/2*sqrt(2), 0]) square(e, center = true); }
}

module trapecio(ancho_ext, extra = 0, prof_extra = 0) {
    a_base = ancho_ext - 2*avance + 2*extra;
    p = profundidad_riel + prof_extra;
    a_ext  = a_base + 2*p*tan(90 - angulo_riel);   // mismo ángulo de flanco
    polygon([[-a_base/2, -e], [a_base/2, -e], [a_ext/2, p], [-a_ext/2, p]]);
}

// Riel cola de milano en Z, base en y=0, de z0 a z1, ancho ext. w0 abajo y w1 arriba
module cola(z0, z1, w0, w1, extra = 0, prof_extra = 0) {
    hull() {
        translate([0, 0, z0]) linear_extrude(e) trapecio(w0, extra, prof_extra);
        translate([0, 0, z1 - e]) linear_extrude(e) trapecio(w1, extra, prof_extra);
    }
}
function ancho_riel_en(z) = ancho_riel - conicidad * (z + Hm/2) / Hm; // z relativo a la montura

// =====================================================================
//  Soporte de pared (arriba y abajo: misma pieza)
//  Modelado con el palo a lo largo de X; se gira para armar
// =====================================================================
module perfil_soporte() {
    union() {
        translate([0, -largo_placa/2])
            offset(r = 2) offset(delta = -2) square([espesor_placa, largo_placa]);
        hull() {
            translate([0, -Ro]) square([espesor_placa, 2*Ro]);
            translate([S, 0]) circle(r = Ro);
        }
        difference() {
            translate([0, -Ro - 10]) square([espesor_placa + 10, 2*Ro + 20]);
            for (s = [-1, 1]) translate([espesor_placa + 10, s*(Ro + 10)]) circle(r = 10);
        }
    }
}

module soporte_x() {
    yt = largo_placa/2 - 9;
    difference() {
        rotate([90, 0, 90]) linear_extrude(ancho_soporte) perfil_soporte();
        translate([ancho_soporte - profundidad_encastre, S, 0])
            rotate([0, 90, 0]) cylinder(r = Rs, h = profundidad_encastre + 1);
        translate([ancho_soporte - 1.5, S, 0])
            rotate([0, 90, 0]) cylinder(r1 = Rs, r2 = Rs + 2, h = 1.5 + e);
        for (z = [-yt, yt]) translate([ancho_soporte/2, 0, z]) {
            translate([0, -1, 0]) gota_y(diametro_tornillo, espesor_placa + 2);
            translate([0, espesor_placa - (diametro_cabeza - diametro_tornillo)/2, 0])
                rotate([-90, 0, 0])
                cylinder(d1 = diametro_tornillo, d2 = diametro_cabeza + 0.4,
                         h = (diametro_cabeza - diametro_tornillo)/2 + e);
            translate([0, espesor_placa, 0]) rotate([-90, 0, 0])
                cylinder(d = diametro_cabeza + 1, h = 40);
        }
        if (diametro_tornillo_traba > 0)
            translate([ancho_soporte - profundidad_encastre/2, S, Ro + 1])
                rotate([180, 0, 0]) cylinder(d = diametro_tornillo_traba, h = Ro);
    }
}
// soporte con el palo vertical, encastre abierto hacia arriba (el de abajo)
module soporte_vertical() rotate([0, -90, 0]) soporte_x();

// =====================================================================
//  Montura (centrada en z=0, palo vertical en (0,S))
// =====================================================================
function xg(z) = xg0 - tan(angulo_cuna) * z;   // las guías van hacia el palo al subir

module guia(lado_y, z0, z1, h, dx = 0) {
    // prisma triangular inclinado sobre el plano y = S + lado_y*R
    hull() for (z = [z0, z1])
        translate([xg(z) + dx, S + lado_y*R, z])
            linear_extrude(e)
            polygon([[-h, -lado_y*0.6], [h, -lado_y*0.6], [0, lado_y*h]]);
}

module montura_base() {   // abertura hacia +X
    difference() {
        union() {
            translate([0, S, -Hm/2]) cylinder(r = Rm, h = Hm);
            translate([-ancho_bloque/2, S, -Hm/2]) cube([ancho_bloque, frente_m - S, Hm]);
            translate([0, frente_m - e, 0])
                cola(-Hm/2, Hm/2, ancho_riel, ancho_riel - conicidad);
        }
        translate([0, S, -Hm]) cylinder(r = R, h = 2*Hm);
        // abertura lateral: el palo entra de costado
        translate([0, S - R, -Hm]) cube([2*Rm, 2*R, 2*Hm]);
        // guías de la cuña en los dos flancos
        for (s = [-1, 1]) guia(s, -Hm/2 - 1, Hm/2 + 1, g);
        // chaflanes de entrada del palo
        for (s = [-1, 1]) translate([0, S + s*R, 0]) rotate(45) cube([2, 2, 2*Hm], center = true);
    }
}
module montura() { if (lado_abertura > 0) montura_base(); else mirror([1, 0, 0]) montura_base(); }

// Cuña: en posición de trabada (al ras arriba); sale 3 mm abajo para empujarla
module cuna_base() {
    hc = g - 0.3;
    difference() {
        union() {
            intersection() {
                translate([0, S - R + juego_cuna, -Hm/2 - 3])
                    cube([Rm, 2*(R - juego_cuna), Hm + 3]);
                // no pasa del contorno de la montura más que lo necesario
                translate([-1, S - Rm, -Hm]) cube([Rm + 1, 2*Rm, 2*Hm]);
            }
            for (s = [-1, 1]) guia(s, -Hm/2 - 3, Hm/2, hc, 0);
        }
        // cara cóncava que aprieta el palo
        translate([-(R - diametro_palo/2) - apriete_cuna, S, -Hm])
            cylinder(r = diametro_palo/2, h = 2*Hm);
        // achaflanar la punta superior para que entre fácil
        translate([0, S, Hm/2]) rotate([0, 90, 0]) cylinder(r = 0.1, h = 1);
    }
}
module cuna() { if (lado_abertura > 0) cuna_base(); else mirror([1, 0, 0]) cuna_base(); }

// =====================================================================
//  Maceta (origen: centro de la espalda, abajo; espalda en y=0)
// =====================================================================
module huella() {
    hull() {
        for (s = [-1, 1]) {
            translate([s*(W/2 - rb), rb]) circle(r = rb);
            translate([s*(W/2 - rf), Dp - rf]) circle(r = rf);
        }
    }
}
// contorno de la franja de abajo (metida para que la bandeja quede al ras)
module banda() {
    hull() {
        offset(delta = -(tb + cb)) huella();
        translate([-(W/2 - rb), 0]) square([W - 2*rb, e]);
    }
}
module cuerpo(o) {   // sólido de la maceta, achicado o hacia adentro
    t = tb + cb;
    union() {
        linear_extrude(alto_banda) offset(delta = -o) banda();
        hull() {
            translate([0, 0, alto_banda - e]) linear_extrude(e) offset(delta = -o) banda();
            translate([0, 0, alto_banda + t]) linear_extrude(e) offset(delta = -o) huella();
        }
        translate([0, 0, alto_banda + t]) linear_extrude(Hp - alto_banda - t) offset(delta = -o) huella();
    }
}

espesor_zocalo = profundidad_riel + 0.4 + 2.6;
ancho_zocalo = ancho_riel + 12;

module maceta() {
    zr = Hp - 4;                 // tope del riel (la ranura es ciega 1 mm más arriba)
    difference() {
        cuerpo(0);
        // interior
        difference() {
            translate([0, 0, piso_maceta]) scale([1, 1, 1]) cuerpo(pared_maceta);
            translate([-ancho_zocalo/2, -1, 0]) cube([ancho_zocalo, espesor_zocalo + 1, Hp]);
        }
        translate([0, 0, Hp - e]) linear_extrude(5) offset(delta = -pared_maceta) huella();
        // zócalo: cola de milano hembra, abierta abajo, ciega arriba
        translate([0, -e, 0]) {
            cola(zr - Hm, zr + 1,
                 ancho_riel, ancho_riel - conicidad * (Hm + 1) / Hm, juego_riel, 0.4);
            cola(-1, zr - Hm + e, ancho_riel, ancho_riel, juego_riel, 0.4);
            // chaflán de entrada abajo
            translate([0, 0, -e]) linear_extrude(1.2, scale = 0.9)
                trapecio(ancho_riel + 1.5, juego_riel, 0.4);
        }
        // agujeros de drenaje
        for (x = [-W/2 : 15 : W/2], y = [espesor_zocalo + 8 : 15 : Dp])
            if (x*x < pow(W/2 - tb - cb - pared_maceta - 6, 2) && y < Dp - 10 - (abs(x) > W/2 - rf ? rf/2 : 0))
                translate([x, y, -1]) cylinder(d = diametro_drenaje, h = piso_maceta + 2, $fn = 24);
        // ranuras laterales donde corre la bandeja
        for (s = [-1, 1])
            translate([s*(W/2 - tb - cb), -1, zg]) rotate([-90, 0, 0])
                linear_extrude(Dp + 2)
                polygon([[s*e, -g], [s*e, g], [-s*g, 0]]);
    }
}

// =====================================================================
//  Bandeja (mismo origen que la maceta; arriba en z = 0 = piso de maceta)
// =====================================================================
module bandeja() {
    h = g - 0.3 + cb;   // cuánto entra la pestaña
    union() {
        // recipiente
        difference() {
            translate([0, 0, -prof_agua - piso_bandeja]) linear_extrude(prof_agua + piso_bandeja) huella();
            translate([0, 0, -prof_agua]) linear_extrude(prof_agua + 1) offset(delta = -tb) huella();
        }
        // pollera que tapa la banda (no sube en la parte de atrás)
        intersection() {
            linear_extrude(alto_banda) difference() { huella(); offset(delta = cb) banda(); }
            translate([-W, y_lab, -1]) cube([2*W, Dp, alto_banda + 2]);
        }
        // pestañas que corren en las ranuras de la maceta
        for (s = [-1, 1])
            translate([s*(W/2 - tb), y_lab, zg]) rotate([-90, 0, 0])
                linear_extrude(Dp - rf - y_lab)
                polygon([[s*0.5, -g], [s*0.5, g], [-s*h, 0]]);
    }
}

// =====================================================================
//  Disposición
// =====================================================================
z_maceta_rel = Hm/2 - (Hp - 4);   // z de la maceta respecto del centro de la montura
module conjunto_maceta(zc) {
    translate([0, 0, zc]) {
        color("SteelBlue") montura();
        color("Gold") cuna();
        translate([0, frente_m + 0.2, z_maceta_rel]) {
            color("Ivory") maceta();
            color("Tan") bandeja();
        }
    }
}

if (pieza == "armado") {
    L = 720;
    // los soportes: el de abajo abre hacia arriba, el de arriba hacia abajo
    fondo = ancho_soporte - profundidad_encastre;
    color("Gainsboro") translate([0, 0, -fondo]) soporte_vertical();
    color("Gainsboro") translate([0, 0, L + fondo]) mirror([0, 0, 1]) soporte_vertical();
    color("BurlyWood") translate([0, S, 0]) cylinder(d = diametro_palo, h = L);
    conjunto_maceta(150);
    conjunto_maceta(390);
    conjunto_maceta(630);
    color("LightGray", 0.3) translate([-200, -2, -60]) cube([400, 2, L + 120]);
}
module imp_soporte() rotate([0, -90, 0]) soporte_x();
module imp_montura() translate([0, -S, Hm/2]) montura();
module imp_cuna()    translate([0, 0, Rm]) rotate([0, 90, 0]) translate([0, -S, 0]) cuna();
module imp_maceta()  maceta();
module imp_bandeja() translate([0, 0, prof_agua + piso_bandeja]) bandeja();

if (pieza == "soporte") imp_soporte();
if (pieza == "montura") imp_montura();
if (pieza == "cuna")    imp_cuna();
if (pieza == "maceta")  imp_maceta();
if (pieza == "bandeja") imp_bandeja();
if (pieza == "todas") {
    translate([-W/2 - 70, 0, 0]) imp_soporte();
    translate([-W/2 - 50, 70, 0]) imp_montura();
    translate([-W/2 - 50, 120, 0]) imp_cuna();
    imp_maceta();
    translate([W + 20, 0, 0]) imp_bandeja();
}
