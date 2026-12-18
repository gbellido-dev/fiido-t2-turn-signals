// Soporte de intermitentes traseros para Fiido T2 – v2 (según croquis)
//
//   Vista lateral:               Vista desde el extremo:
//   ┌──────────────────────┐     ┌─────┬──────────────┐
//   │      barra 6 mm      │     │  6  │   9  ●   9   │  = 24 mm
//   ├────┐            ┌────┤     └─────┴──────────────┘
//   │blq │            │blq │  bloques de 12 mm, sobresalen 18 mm
//   └────┘            └────┘
//
// Orientación = orientación de impresión: barra plana sobre la cama (Z=0),
// bloques hacia arriba (+Z). X = largo de la pieza (lateral de la bici).

/* [Medidas del croquis] */
screw_spacing = 80;    // entre agujeros M4
screw_d       = 4.4;   // agujero M4 (4 mm nominal + holgura)
bar_t         = 6;     // grosor de la barra
block_len     = 12;    // largo de cada bloque extremo
block_h       = 18;    // cuánto sobresale el bloque de la barra (total 6+18 = 24)
stem_d        = 10;    // agujero cilíndrico del espárrago (diámetro)
stem_from_bottom = 9;  // centro del agujero medido desde la cara libre del bloque

/* [Medidas no acotadas en el croquis] */
total_len = 180;       // largo total (proporción del croquis). Ajusta al ancho de la luz
width     = 18;        // ancho de la barra (zona central)
corner_r  = 2;         // redondeo de cantos verticales

/* [Nervios de refuerzo] */
ribs        = true;
nut_clear   = 21;      // hueco libre entre nervios para la tuerca M10 (19,6 mm entre vértices)
rib_t       = 3.5;     // grosor de cada nervio
rib_len     = 24;      // cuánto se alarga el nervio sobre la barra
taper_len   = 10;      // transición de ancho extremo -> ancho central

$fn = 64;
eps = 0.01;

total_h = bar_t + block_h;
stem_z  = total_h - stem_from_bottom;   // = 15 con los valores por defecto

module rounded_box(l, w, h, r) {
    hull() for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * (l / 2 - r), sy * (w / 2 - r), 0]) cylinder(r = r, h = h);
}

end_w = ribs ? nut_clear + 2 * rib_t : width;   // ancho en los extremos

// nervio triangular: del canto superior interior del bloque a la barra
module rib(s, y0) {
    x_face = s * (total_len / 2 - block_len);      // cara interior del bloque
    hull() {
        translate([x_face - (s > 0 ? 0 : -eps) - eps, y0, 0]) cube([eps, rib_t, total_h]);
        translate([x_face - s * rib_len - eps / 2, y0, 0]) cube([eps, rib_t, bar_t]);
    }
}

// ensanche de la barra bajo los nervios, con transición suave
module end_plate(s) {
    x_face = s * (total_len / 2 - block_len);
    hull() {
        translate([s * (total_len / 2 - corner_r), 0, 0]) cylinder(r = corner_r, h = bar_t);
        for (sy = [-1, 1]) {
            translate([s * (total_len / 2 - corner_r), sy * (end_w / 2 - corner_r), 0])
                cylinder(r = corner_r, h = bar_t);
            translate([x_face - s * rib_len, sy * (end_w / 2 - corner_r), 0])
                cylinder(r = corner_r, h = bar_t);
        }
        translate([x_face - s * (rib_len + taper_len), -width / 2, 0])
            translate([s > 0 ? -eps : 0, 0, 0]) cube([eps, width, bar_t]);
    }
}

module bracket() {
    difference() {
        union() {
            rounded_box(total_len, width, bar_t, corner_r);
            for (s = [-1, 1]) {
                // bloque extremo (ancho = end_w)
                translate([s * (total_len / 2 - block_len / 2), 0, 0])
                    intersection() {
                        translate([-block_len / 2, -end_w / 2, 0]) cube([block_len, end_w, total_h]);
                        translate([-s * (total_len / 2 - block_len / 2), 0, 0])
                            rounded_box(total_len, end_w, total_h, corner_r);
                    }
                if (ribs) {
                    end_plate(s);
                    for (sy = [-1, 1])
                        rib(s, sy > 0 ? nut_clear / 2 : -nut_clear / 2 - rib_t);
                }
            }
        }
        // agujeros M4
        for (s = [-1, 1])
            translate([s * screw_spacing / 2, 0, -1]) cylinder(d = screw_d, h = bar_t + 2);
        // agujeros cilíndricos de los intermitentes (a lo largo, atraviesan cada bloque)
        for (s = [-1, 1])
            translate([s * (total_len / 2 - block_len / 2), 0, stem_z])
                rotate([0, 90, 0]) cylinder(d = stem_d, h = block_len + 2, center = true);
    }
}

bracket();
