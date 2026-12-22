// =====================================================================
//  Riel para macetas con palo de escoba
//  Inspirado en "The Rail v2" de LoftedGoods (Thangs)
//  Sistema: soportes de pared + abrazaderas atornilladas que se ponen y
//  sacan con el palo ya instalado + accesorios que se enganchan con una
//  cola de milano cónica (se traban solos por peso).
//
//  Ejes del modelo armado:  X = a lo largo del palo,  Y = hacia afuera de
//  la pared (pared en Y=0),  Z = arriba.  Todas las medidas en mm.
// =====================================================================

/* [Qué pieza generar] */
// "armado" muestra el conjunto; el resto sale orientado para imprimir
pieza = "armado"; // [armado, soporte, abrazadera_frente, abrazadera_trasera, aro, gancho, todas]

/* [Palo] */
// Medilo con calibre: los palos de escoba varían entre 21 y 24 mm
diametro_palo = 22;
// Juego en el encastre del soporte (el palo entra y sale a mano)
holgura_soporte = 0.6;
// Juego en la abrazadera (chico: los tornillos la aprietan)
holgura_abrazadera = 0.2;
// Distancia de la pared al centro del palo
separacion_pared = 35;

/* [Soporte de pared] */
ancho_soporte = 30;        // a lo largo del palo
profundidad_encastre = 24; // cuánto entra el palo en el soporte
pared_soporte = 5;         // material alrededor del palo
alto_placa = 80;
espesor_placa = 6;
// Tornillo para tarugo de 6 mm (4 o 4,5 mm de caña, cabeza fresada)
diametro_tornillo = 4.6;
diametro_cabeza = 9;
// Agujero de abajo para un tornillito que evita que el palo gire (0 = sin agujero)
diametro_tornillo_traba = 2.8;

/* [Abrazadera] */
ancho_abrazadera = 40;
pared_abrazadera = 4;
// Pernos M3 x 20 con tuerca
diametro_perno = 3.4;
diametro_cabeza_perno = 6.2;
tuerca_entre_caras = 5.6;
espesor_tuerca = 2.6;
// Luz entre las dos mitades para que apriete
luz_mitades = 1.0;
// Patita que apoya en la pared y evita que la abrazadera gire con el peso
con_pata = true;

/* [Cola de milano] */
ancho_riel = 14;       // ancho exterior arriba
profundidad_riel = 5;
angulo_riel = 60;      // ángulo de los flancos respecto de la cara
conicidad = 1.5;       // cuánto se angosta hacia arriba (facilita la entrada)
juego_riel = 0.3;      // juego por lado, perpendicular a cada cara (boquilla 0,4)
// Escalón que se quita en la primera capa para compensar la "pata de elefante"
pie_elefante = 0.4;
alto_pie_elefante = 0.4;
pared_bloque = 5;      // material del bloque del accesorio a los costados

/* [Aro portamaceta] */
// Diámetro interior arriba (un poco menos que la boca de la maceta)
diametro_aro = 120;
alto_aro = 10;
pared_aro = 4;
// Conicidad de la maceta (grados); 0 para macetas rectas
angulo_maceta = 8;
// Pestaña interior abajo para macetas rectas (0 = sin pestaña)
pestana = 0;

/* [Gancho] */
radio_gancho = 9;       // radio interior del gancho
grosor_gancho = 7;
ancho_gancho = 12;

/* [Oculto] */
$fn = 96;
e = 0.01;

// ------------------------------------------------- medidas derivadas
S   = separacion_pared;
Rs  = (diametro_palo + holgura_soporte) / 2;
Ra  = (diametro_palo + holgura_abrazadera) / 2;
Ro  = Rs + pared_soporte;

bz  = Ra + diametro_perno/2 + 1.6;      // altura de los pernos
Hc  = 2 * (bz + 4);                     // alto de la abrazadera
Dc  = Ra + pared_abrazadera;            // profundidad de cada mitad
bx  = ancho_abrazadera/2 - 4;           // posición X de los pernos
avance_flanco = profundidad_riel * tan(90 - angulo_riel);
frente_abr = S + Dc;                    // cara frontal de la abrazadera

ancho_bloque = ancho_riel + 2*pared_bloque;
prof_bloque  = profundidad_riel + 4;
techo = 2.5;                            // techo de la ranura sobre el riel
y_bloque     = frente_abr + juego_riel;  // cara trasera del bloque
frente_bloque = y_bloque + prof_bloque;

// =====================================================================
//  Utilidades
// =====================================================================

// Agujero horizontal con forma de gota (imprime sin soportes).
// Eje del agujero = Y. La punta apunta hacia +X del modelo
// (que es "arriba" cuando el soporte se imprime parado).
module gota_y(d, largo) {
    rotate([-90, 0, 0])
    linear_extrude(largo)
    hull() {
        circle(d = d);
        translate([d/2 * sqrt(2), 0]) square(e, center = true);
    }
}

// Perfil de la cola de milano (corte en XY), base en y=0
module trapecio_riel(ancho_ext, extra = 0) {
    a_base = ancho_ext - 2*avance_flanco;
    offset(delta = extra)
        polygon([[-a_base/2, -e], [a_base/2, -e],
                 [ancho_ext/2, profundidad_riel], [-ancho_ext/2, profundidad_riel]]);
}
function ancho_riel_en(z, alto) = ancho_riel - conicidad * (z + alto/2) / alto;

// Riel cónico en Z (más angosto arriba), base en y=0, centrado en z=0.
// Con extra > 0 da la ranura hembra (juego "extra" perpendicular a cada cara).
module riel(alto, extra = 0, sobra_abajo = 0, sobra_arriba = 0) {
    z0 = -alto/2 - sobra_abajo;
    z1 =  alto/2 + sobra_arriba;
    hull() {
        translate([0, 0, z0]) linear_extrude(e) trapecio_riel(ancho_riel_en(z0, alto), extra);
        translate([0, 0, z1 - e]) linear_extrude(e) trapecio_riel(ancho_riel_en(z1, alto), extra);
    }
}

// =====================================================================
//  Soporte de pared (imprimir 2 iguales; sirve para izquierda y derecha)
//  En posición: cara cerrada en x=0, el palo entra desde +X
// =====================================================================
module perfil_soporte() {
    // corte en el plano YZ
    union() {
        translate([0, -alto_placa/2])
            offset(r = 2) offset(delta = -2)
            square([espesor_placa, alto_placa]);
        hull() {
            translate([0, -Ro]) square([espesor_placa, 2*Ro]);
            translate([S, 0]) circle(r = Ro);
        }
        // refuerzos curvos entre placa y brazo
        difference() {
            translate([0, -Ro - 10]) square([espesor_placa + 10, 2*Ro + 20]);
            for (s = [-1, 1])
                translate([espesor_placa + 10, s*(Ro + 10)]) circle(r = 10);
        }
    }
}

module soporte() {
    yt = alto_placa/2 - 9;   // altura de los agujeros de los tornillos
    difference() {
        // perfil YZ extruido en X
        rotate([90, 0, 90]) linear_extrude(ancho_soporte) perfil_soporte();

        // encastre ciego del palo
        translate([ancho_soporte - profundidad_encastre, S, 0])
            rotate([0, 90, 0]) cylinder(r = Rs, h = profundidad_encastre + 1);
        // chaflán de entrada
        translate([ancho_soporte - 1.5, S, 0])
            rotate([0, 90, 0]) cylinder(r1 = Rs, r2 = Rs + 2, h = 1.5 + e);

        // agujeros para tornillos a la pared, con avellanado
        for (z = [-yt, yt]) translate([ancho_soporte/2, 0, z]) {
            translate([0, -1, 0]) gota_y(diametro_tornillo, espesor_placa + 2);
            translate([0, espesor_placa - (diametro_cabeza - diametro_tornillo)/2, 0])
                rotate([-90, 0, 0])
                cylinder(d1 = diametro_tornillo, d2 = diametro_cabeza + 0.4,
                         h = (diametro_cabeza - diametro_tornillo)/2 + e);
            // espacio libre delante de la cabeza para el destornillador
            translate([0, espesor_placa, 0]) rotate([-90, 0, 0])
                cylinder(d = diametro_cabeza + 1, h = 40);
        }

        // agujero de traba desde abajo (tornillito al palo)
        if (diametro_tornillo_traba > 0)
            translate([ancho_soporte - profundidad_encastre/2, S, -Ro - 1])
                cylinder(d = diametro_tornillo_traba, h = Ro);
    }
}

// =====================================================================
//  Abrazadera en dos mitades (se monta con el palo ya colgado)
// =====================================================================
module perno_pos() {
    // dos pernos en diagonal, fuera del ancho del accesorio
    translate([ bx, 0,  bz]) children();
    translate([-bx, 0, -bz]) children();
}

module abrazadera_frente() {
    difference() {
        union() {
            translate([-ancho_abrazadera/2, S + luz_mitades/2, -Hc/2])
                cube([ancho_abrazadera, Dc - luz_mitades/2, Hc]);
            // riel cola de milano
            translate([0, frente_abr - e, 0]) riel(Hc);
        }
        translate([-ancho_abrazadera, S, 0]) rotate([0, 90, 0])
            cylinder(r = Ra, h = 2*ancho_abrazadera);
        perno_pos() {
            translate([0, S - 1, 0]) rotate([-90, 0, 0]) cylinder(d = diametro_perno, h = Dc + 2);
            // alojamiento de la cabeza (8 mm de profundidad -> perno M3x20)
            translate([0, frente_abr - 8, 0]) rotate([-90, 0, 0])
                cylinder(d = diametro_cabeza_perno + 0.4, h = 20);
        }
        // biselado de cantos
        for (sx = [-1, 1], sz = [-1, 1])
            translate([sx*ancho_abrazadera/2, frente_abr, sz*Hc/2])
                rotate([90, 0, 0]) rotate(45) cube([2, 2, 3*Dc], center = true);
    }
}

module abrazadera_trasera() {
    nut_d = tuerca_entre_caras / cos(30) + 0.4;
    atras = S - Dc;
    difference() {
        union() {
            translate([-ancho_abrazadera/2, atras, -Hc/2])
                cube([ancho_abrazadera, Dc - luz_mitades/2, Hc]);
            // pata contra la pared (abajo, centrada, lejos de las tuercas)
            if (con_pata)
                hull() {
                    translate([-9, 0.8, -Hc/2]) cube([18, e, 7]);
                    translate([-9, atras, -Hc/2]) cube([18, e, 14]);
                }
        }
        translate([-ancho_abrazadera, S, 0]) rotate([0, 90, 0])
            cylinder(r = Ra, h = 2*ancho_abrazadera);
        perno_pos() {
            translate([0, atras - 1, 0]) rotate([-90, 0, 0]) cylinder(d = diametro_perno, h = Dc + 2);
            // alojamiento hexagonal de la tuerca, desde atrás
            translate([0, atras - 1, 0]) rotate([-90, 0, 0]) rotate(30)
                cylinder(d = nut_d, h = 1 + 6, $fn = 6);
        }
    }
}

// =====================================================================
//  Bloque hembra común a los accesorios
//  (cae desde arriba sobre el riel y se traba por la conicidad)
// =====================================================================
module bloque_hembra() {
    // baja desde arriba sobre el riel y apoya el techo de la ranura en la punta del riel
    difference() {
        translate([-ancho_bloque/2, y_bloque, -Hc/2])
            cube([ancho_bloque, prof_bloque, Hc + techo]);
        translate([0, frente_abr, 0])
            riel(Hc, extra = juego_riel, sobra_abajo = 2, sobra_arriba = juego_riel);
        // boca abocinada abajo
        translate([0, frente_abr, 0]) hull() {
            translate([0, 0, -Hc/2 - e]) linear_extrude(e) trapecio_riel(ancho_riel, juego_riel + 0.8);
            translate([0, 0, -Hc/2 + 1.2]) linear_extrude(e) trapecio_riel(ancho_riel, juego_riel);
        }
    }
}

// =====================================================================
//  Aro portamaceta
// =====================================================================
module aro() {
    r_sup = diametro_aro/2;
    r_inf = r_sup - alto_aro * tan(angulo_maceta);
    r_ext = r_sup + pared_aro;
    yc = frente_bloque + r_sup + pared_aro - 2;   // centro del aro
    z0 = Hc/2 + techo - alto_aro;                   // base del aro (al ras del bloque)
    union() {
        bloque_hembra();
        difference() {
            union() {
                translate([0, yc, z0]) cylinder(r = r_ext, h = alto_aro, $fn = 180);
                // unión ancha entre bloque y aro
                hull() {
                    translate([-ancho_bloque/2, frente_bloque - 1, z0])
                        cube([ancho_bloque, 1, alto_aro]);
                    translate([-ancho_bloque/2 - 6, yc - r_sup + 2, z0])
                        cube([ancho_bloque + 12, 1, alto_aro]);
                }
            }
            translate([0, yc, z0 - e])
                cylinder(r1 = r_inf, r2 = r_sup, h = alto_aro + 2*e, $fn = 180);
        }
        if (pestana > 0)
            translate([0, yc, z0]) difference() {
                cylinder(r = r_inf + e, h = 2, $fn = 180);
                translate([0, 0, -1]) cylinder(r = r_inf - pestana, h = 4, $fn = 180);
            }
    }
}

// =====================================================================
//  Gancho (para macetas colgantes, macramé, cadenitas)
// =====================================================================
module perfil_gancho() {
    // en el plano (Y, Z) con el origen en la cara frontal del bloque, abajo
    t  = grosor_gancho;
    rm = radio_gancho + t/2;     // radio medio del arco
    zc = rm + t/2;               // el punto más bajo apoya en la cama
    yc = rm + 12;                // brazo a ~45° o más
    // brazo desde el bloque hasta el arco
    hull() {
        translate([-2, Hc - t/2 - 2]) square([e, t], center = true);
        translate([-2, Hc - t - 6]) square([e, t], center = true);
        translate([yc - rm, zc]) circle(d = t);
    }
    // arco de 180° a 390° (abajo y sube del lado de afuera)
    translate([yc, zc]) difference() {
        circle(r = rm + t/2);
        circle(r = rm - t/2);
        polygon([[0, 0], [-60, 0], [-60, 60], [60, 60], [60, 60*tan(30)]]);
    }
    // punta redondeada
    translate([yc + rm*cos(30), zc + rm*sin(30)]) circle(d = t);
}

module gancho() {
    union() {
        bloque_hembra();
        translate([-ancho_gancho/2, frente_bloque, -Hc/2])
            rotate([90, 0, 90]) linear_extrude(ancho_gancho) perfil_gancho();
    }
}

// =====================================================================
//  Disposición para imprimir
// =====================================================================
module pie(alto = alto_pie_elefante) {
    if (pie_elefante <= 0) children();
    else difference() {
        children();
        translate([0, 0, -1]) linear_extrude(alto + 1) difference() {
            square(2000, center = true);
            offset(delta = -pie_elefante) projection(cut = true) translate([0, 0, -alto - 0.05]) children();
        }
    }
}
module imp_soporte()            pie() rotate([0, -90, 0]) soporte();               // cara cerrada abajo
module imp_abrazadera_frente()  pie() rotate([90, 0, 0]) translate([0, -(S + luz_mitades/2), 0]) abrazadera_frente();
module imp_abrazadera_trasera() pie() rotate([-90, 0, 0]) translate([0, -(S - luz_mitades/2), 0]) abrazadera_trasera();
module imp_aro()                pie() translate([0, 0, Hc/2]) aro();
module imp_gancho()             pie() translate([0, 0, Hc/2]) gancho();

module palo(largo) {
    color("BurlyWood") translate([0, S, 0]) rotate([0, 90, 0]) cylinder(d = diametro_palo, h = largo);
}

if (pieza == "armado") {
    L = 500;
    color("Gainsboro") translate([0, 0, 0]) mirror([1, 0, 0]) translate([-ancho_soporte, 0, 0]) soporte();
    // (el soporte izquierdo es el mismo girado; acá se muestra espejado)
    color("Gainsboro") translate([L - ancho_soporte, 0, 0]) soporte();
    palo(L);
    for (x = [140, 360]) translate([x, 0, 0]) {
        color("LightSteelBlue") abrazadera_frente();
        color("SteelBlue") abrazadera_trasera();
    }
    color("OliveDrab") translate([140, 0, 0]) aro();
    color("Peru") translate([360, 0, 0]) gancho();
    color("LightGray", 0.25) translate([-50, -2, -120]) cube([L + 100, 2, 240]);
}
else if (pieza == "soporte")            imp_soporte();
else if (pieza == "abrazadera_frente")  imp_abrazadera_frente();
else if (pieza == "abrazadera_trasera") imp_abrazadera_trasera();
else if (pieza == "aro")                imp_aro();
else if (pieza == "gancho")             imp_gancho();
else if (pieza == "todas") {
    translate([-60, 0, 0])  imp_soporte();
    translate([0, -60, 0])  imp_abrazadera_frente();
    translate([0, 60, 0])   imp_abrazadera_trasera();
    translate([60, -40, 0]) imp_gancho();
    translate([200, 0, 0])  imp_aro();
}
