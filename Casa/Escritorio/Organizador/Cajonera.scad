$fn=50;
// Este es la cajonera
// Va debajo de las maderas
// Tiene una mueca como para que pasen todas las maderas
// Puede ir además agarrado algo arriba
//

// ---- Lo de abajo todavía es la copia del Soporte Lateral

// // Es una forma que un cilindro del diámetro del palo + 2*espesor movido todo el espesor
// //
// 
// include<Medidas.scad>;
// 
// module SoporteSolido(){
// 
//     union(){
//         minkowski()
//         {
//             cube([1,Prof-D_Palo,1],center=true);
//             rotate([0,90,0]) cylinder(d=D_Palo,h=Ancho-1, center=true);
//         }
// 
//         translate([0,0,-Alto/2])
//             cube([Ancho,Prof,Alto],center=true);
//     }
// }
// 
// 
// module Soporte(){
// 
//     difference(){
//         SoporteSolido();
//      
//         for ( i = [0 : N_Palos -1] ){
//             translate([Espesor, -Prof/2+DistanciaAlBorde + (D_Palo + EntrePalos)*( i+1/2 ), -Espesor])
//             rotate([0,90,0]) cylinder(d=D_Palo,Ancho, center=true);
//         }
// 
//         // Un Cubo tal que haga un sacabocado de modo que quede el fondo, la base y los laterales del espesor
//         X_cube = Ancho ; // Porque le vamos a sacar la tapa, así que que sobresalga
// 
//         Y_cube = Prof - 2*Espesor;
//         Z_cube = Alto - 3*Espesor - D_Palo/2; // 3 espesores porqu euno es de arriba, el otro de abajo y el otro de la distancia al agujero del palo
// 
//         translate([Espesor,0,-Alto+Espesor+Z_cube/2]) cube([X_cube, Y_cube, Z_cube], center=true);
// 
// 
//     }
// 
// 
// }
// Soporte();
// 
// //cube([Ancho/2, Prof, Alto/5], center=true);
