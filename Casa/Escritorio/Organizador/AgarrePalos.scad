$fn=80;
// Agarre a los palos, reutilizable.
//
// Clip que abraza N palos vecinos, pasa los 180° y cierra por debajo
// del centro para hacer "click" (como AgarreClip.scad, pero para
// cualquier cantidad de palos).
//
// USO DIRECTO: abrí este archivo, ajustá los parámetros y exportá el STL.
//
// USO COMO BASE de otros soportes:  use<AgarrePalos.scad>;
//   (con "use" no se dibuja el clip suelto de abajo de todo)
//   - AgarrePalos(n, ancho, ...)        clip 3D, extruido en X
//   - AgarrePalosPerfil(n, ...)         perfil 2D (plano YZ)
//   - SobreAgarre(n, ...) { perfil2D }  pega tu perfil arriba del clip con
//       acuerdos redondeados y recorta todo lo que se meta en el hueco
//       de los palos. Después extruílo con AgarreExtruir(ancho).
//   - AP_Tope(n, holg, pared)  Z de la cara de arriba del clip
//   - AP_Y(i, n)               Y del palo i (0..n-1)
//   - AP_Centro(primero, n)    Y del centro del clip en el sistema de los soportes
//
// Coordenadas del perfil: Y = 0 en el medio de los palos que abraza,
// Z = 0 en el centro de los palos, adelante = -Y.
// Se imprime ACOSTADO (perfil apoyado en la cama): sin soportes y con las
// capas a favor del click.

include<Medidas.scad>;

// ---------- Parámetros (para el STL suelto) ----------
AP_Palos      = 2;     // Cuántos palos abraza (1 .. N_Palos)
AP_Ancho      = 20;    // Ancho del clip (X)
AP_Pared      = 1.6;   // Pared. Si NO abraza todos los palos, las paredes de los costados
                       // tienen que entrar en la luz entre palos (EntrePalos = 2.67 mm)
AP_Holg       = 0.3;   // Juego radial alrededor del palo
AP_Corte      = D_Palo/2 - D_Palo/1.2;  // Z donde termina (-8): más negativo = click más fuerte
AP_Plataforma = 0;     // >0: agrega arriba una plataforma plana de este espesor (para pegar o atornillar cosas)

// ---------- Funciones ----------
AP_Paso = D_Palo + EntrePalos;
function AP_Y(i, n = AP_Palos)        = (i - (n - 1)/2)*AP_Paso;
function AP_Ri(holg = AP_Holg)        = D_Palo/2 + holg;
function AP_Tope(n = AP_Palos, holg = AP_Holg, pared = AP_Pared) = AP_Ri(holg) + pared;
function AP_Centro(primero, n = AP_Palos) = -Prof/2 + AP_Paso*(primero + n/2);

// ---------- Módulos ----------
module AgarrePalosHueco(n = AP_Palos, holg = AP_Holg){
    hull() for (i=[0:n-1]) translate([AP_Y(i, n), 0]) circle(r = AP_Ri(holg));
}

module AgarrePalosPerfil(n = AP_Palos, pared = AP_Pared, holg = AP_Holg, corte = AP_Corte){
    difference(){
        hull() for (i=[0:n-1]) translate([AP_Y(i, n), 0]) circle(r = AP_Ri(holg) + pared);
        AgarrePalosHueco(n, holg);
        translate([-Prof, corte - 2*Prof]) square([2*Prof, 2*Prof]);
    }
}

module AgarreExtruir(ancho = AP_Ancho){
    rotate([90,0,90]) linear_extrude(height = ancho, center = true) children();
}

// Pega un perfil 2D (children) sobre el clip.
module SobreAgarre(n = AP_Palos, pared = AP_Pared, holg = AP_Holg, corte = AP_Corte, acuerdo = 4){
    top = AP_Tope(n, holg, pared);
    union(){
        AgarrePalosPerfil(n, pared, holg, corte);
        difference(){
            offset(r = -acuerdo) offset(delta = acuerdo) union(){
                // banda sobre los palos para que la unión agarre bien
                translate([AP_Y(0, n), top - 3]) square([AP_Y(n-1, n) - AP_Y(0, n) + 0.01, 3]);
                children();
            }
            AgarrePalosHueco(n, holg);
            translate([-Prof, -2*Prof]) square([2*Prof, 2*Prof]);
        }
    }
}

module AgarrePalos(n = AP_Palos, ancho = AP_Ancho, pared = AP_Pared, holg = AP_Holg,
                   corte = AP_Corte, plataforma = AP_Plataforma){
    AgarreExtruir(ancho)
        if (plataforma > 0) {
            ancho_y = (n - 1)*AP_Paso + 2*(AP_Ri(holg) + pared);
            SobreAgarre(n, pared, holg, corte, acuerdo = 3)
                translate([-ancho_y/2, AP_Tope(n, holg, pared) - 1])
                    offset(r = 1) offset(delta = -1) square([ancho_y, plataforma + 1]);
        } else AgarrePalosPerfil(n, pared, holg, corte);
}

// Pieza suelta, ya acostada para imprimir
rotate([0,-90,0]) translate([AP_Ancho/2, 0, 0]) AgarrePalos();
