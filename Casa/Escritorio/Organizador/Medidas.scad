// Este arrchivo define las medidas que los demás importan
//
D_Palo = 24; // El diámetro del palo de madera

Alto = 100; // El alto del organizador (Z)
            
Prof = 160; // Ancho ( o más biuen Profundidad) del organizador (Y)

Ancho = 30 ; // El grosor del soporte (X)

Espesor = 2 ; // El espesor mínimo entre los palos y el exterior

// Lo que sigue se calcula con lo de arriba
//
// Cuantos Palos entran

N_Palos = ceil ((Prof ) / D_Palo) -1; 

// Distancia entre palos:
// Está dado por:

EntrePalos = (Prof - N_Palos*D_Palo ) / (N_Palos);

DistanciaAlBorde = (Prof - N_Palos*D_Palo - (N_Palos-1)*EntrePalos )/2;
echo(DistanciaAlBorde);

