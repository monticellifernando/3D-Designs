for p in base guia punzon; do openscad -o $p.stl -D "parte=\"$p\"" sacabocados_flippy.scad; done
