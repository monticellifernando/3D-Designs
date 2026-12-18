$fn=50;
// Este es la base del agarre tipo clip que va arriba de las maderas
// La idea es que agarre las maderas y cuando lo pongas haga "click" y no se salga solo, pero se pueda sacar
// Agarra bien desde atrás y hace "click" adelante
//


include<Medidas.scad>;
//include<SoporteLateral.scad>;

Ancho=20;
module AgarreSolido(){
        minkowski()
        {
            cube([1,Prof-D_Palo,2*Espesor+1],center=true);
            rotate([0,90,0]) cylinder(d=D_Palo,h=Ancho-1, center=true);
        }
}

module AgujeroPalos(){
    minkowski()
    {
        //    translate([0,-Espesor/4,-Espesor])
        cube([1,Prof-D_Palo-2*DistanciaAlBorde,1],center=true);
        rotate([0,90,0]) cylinder(d=D_Palo-Espesor+1,h=Ancho+1, center=true);
    }
}


module AgarreClip(){
    difference(){
        AgarreSolido();
        AgujeroPalos();
        // Un Cubo bajado y corrido
        translate([0,0,-D_Palo/1.2 ])
        cube([Ancho+1, Prof, D_Palo], center=true);
    }
}

AgarreClip();
//translate([5,0,-Espesor])

