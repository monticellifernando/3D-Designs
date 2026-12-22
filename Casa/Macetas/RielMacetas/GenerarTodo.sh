P="-D diametro_palo=24 -D tolerancia=0.4"
for p in soporte montura cuna probeta; do
  openscad -o STL/$p.stl -D "pieza=\"$p\"" $P riel_vertical_macetas.scad
done
for t in chica grande; do
  openscad -o STL/maceta_$t.stl  -D 'pieza="maceta"'  -D "tamano=\"$t\"" $P riel_vertical_macetas.scad
  openscad -o STL/bandeja_$t.stl -D 'pieza="bandeja"' -D "tamano=\"$t\"" $P riel_vertical_macetas.scad
done
