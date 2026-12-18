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
stem_d        = 10.3;  // espárrago del intermitente: 10 mm + holgura
stem_from_bottom = 9;  // centro del agujero medido desde la cara libre del bloque

/* [Medidas no acotadas en el croquis] */
total_len = 180;       // largo total (proporción del croquis). Ajusta al ancho de la luz
width     = 18;        // ancho de la barra
corner_r  = 2;         // redondeo de cantos verticales

$fn = 64;
eps = 0.01;

total_h = bar_t + block_h;
stem_z  = total_h - stem_from_bottom;   // = 15 con los valores por defecto

module rounded_box(l, w, h, r) {
    hull() for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * (l / 2 - r), sy * (w / 2 - r), 0]) cylinder(r = r, h = h);
}

module teardrop_x(d, len) {
    // agujero horizontal imprimible sin soportes (punta hacia +Z)
    rotate([0, 90, 0]) cylinder(d = d, h = len, center = true);
    rotate([45, 0, 0]) translate([-len / 2, 0, 0]) cube([len, d / 2, d / 2]);
}

module bracket() {
    difference() {
        union() {
            rounded_box(total_len, width, bar_t, corner_r);
            for (s = [-1, 1])
                translate([s * (total_len / 2 - block_len / 2), 0, 0])
                    intersection() {
                        translate([-block_len / 2, -width / 2, 0]) cube([block_len, width, total_h]);
                        translate([-s * (total_len / 2 - block_len / 2), 0, 0])
                            rounded_box(total_len, width, total_h, corner_r);
                    }
        }
        // agujeros M4
        for (s = [-1, 1])
            translate([s * screw_spacing / 2, 0, -1]) cylinder(d = screw_d, h = bar_t + 2);
        // agujeros de los intermitentes (a lo largo, atraviesan cada bloque)
        for (s = [-1, 1])
            translate([s * (total_len / 2 - block_len / 2), 0, stem_z])
                teardrop_x(stem_d, block_len + 2);
    }
}

bracket();
