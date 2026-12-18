// Soporte de intermitentes traseros para Fiido T2 – v2 (según croquis)
//
//   Vista lateral:               Vista desde el extremo:
//   ┌──────────────────────┐     ┌─────┬──────────────┐
//   │      barra 6 mm      │     │  6  │   9  ●   9   │  = 24 mm
//   ├────┐            ┌────┤     └─────┴──────────────┘
//   │blq │            │blq │  bloques de 12 mm, sobresalen 18 mm
//   └────┘            └────┘
//
// Ancho constante 28 mm. Largo total 140 mm.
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

/* [Medidas generales] */
total_len = 140;       // largo total
corner_r  = 2;         // redondeo de cantos verticales

/* [Nervios de refuerzo] */
ribs        = true;
nut_clear   = 21;      // hueco libre entre nervios para la tuerca M10 (19,6 mm entre vértices)
rib_t       = 3.5;     // grosor de cada nervio
rib_len     = 24;      // cuánto se alarga el nervio sobre la barra

/* [Puente pasacables central] */
cable_bridge = true;
bridge_len   = 20;     // largo del puente (en el eje de la pieza)
bridge_in_w  = 14;     // ancho libre para los cables
bridge_in_h  = 12;     // alto libre para los cables (desde la barra hasta lo alto del arco)
bridge_wall  = 4;      // grosor del arco
bridge_fillet = 3;     // redondeo de unión del arco con la barra

/* [Cabezas/tuercas M4] */
m4_recess       = false; // rebaje hexagonal en la cara de los bloques para la cabeza/tuerca M4
m4_recess_af    = 7.4;   // entre caras (admite tuerca M4 y cabeza Allen de 7 mm)
m4_recess_depth = 3.5;

$fn = 64;
eps = 0.01;

width   = nut_clear + 2 * rib_t;        // ancho constante de la base (28 mm)
total_h = bar_t + block_h;
stem_z  = total_h - stem_from_bottom;   // = 15 con los valores por defecto

module rounded_box(l, w, h, r) {
    hull() for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * (l / 2 - r), sy * (w / 2 - r), 0]) cylinder(r = r, h = h);
}

// nervio triangular: del canto superior interior del bloque a la barra
module rib(s, y0) {
    x_face = s * (total_len / 2 - block_len);      // cara interior del bloque
    hull() {
        translate([x_face - eps / 2, y0, 0]) cube([eps, rib_t, total_h]);
        translate([x_face - s * rib_len - eps / 2, y0, 0]) cube([eps, rib_t, bar_t]);
    }
}

// puente en arco; el hueco va a lo largo de la pieza (eje X),
// igual que los agujeros de los intermitentes
module bridge_profile() {        // perfil 2D en el plano (Y, Z)
    r_in  = bridge_in_w / 2;
    zc    = bar_t + bridge_in_h - r_in;   // centro del arco
    r_out = r_in + bridge_wall;
    difference() {
        // arco exterior unido a la barra con acuerdos redondeados
        offset(r = -bridge_fillet) offset(delta = bridge_fillet)
            union() {
                translate([-width / 2, 0]) square([width, bar_t]);
                hull() {
                    translate([-r_out, 0]) square([2 * r_out, eps]);
                    translate([0, zc]) circle(r = r_out);
                }
            }
        // hueco interior en arco
        hull() {
            translate([-r_in, bar_t - eps]) square([2 * r_in, eps]);
            translate([0, zc]) circle(r = r_in);
        }
        // nada por debajo de la barra ni fuera del ancho
        translate([-width, -10]) square([2 * width, 10]);
    }
}

module bridge() {
    intersection() {
        rotate([90, 0, 90]) linear_extrude(height = bridge_len, center = true) bridge_profile();
        translate([-bridge_len / 2, -width / 2, 0]) cube([bridge_len, width, total_h]);
    }
}

module bracket() {
    difference() {
        union() {
            rounded_box(total_len, width, bar_t, corner_r);
            if (cable_bridge) bridge();
            for (s = [-1, 1]) {
                // bloque extremo
                intersection() {
                    translate([s > 0 ? total_len / 2 - block_len : -total_len / 2, -width / 2, 0])
                        cube([block_len, width, total_h]);
                    rounded_box(total_len, width, total_h, corner_r);
                }
                if (ribs)
                    for (sy = [-1, 1])
                        rib(s, sy > 0 ? nut_clear / 2 : -nut_clear / 2 - rib_t);
            }
        }
        // agujeros M4 (+ rebaje para que la cabeza/tuerca no choque con la tuerca M10)
        for (s = [-1, 1]) {
            translate([s * screw_spacing / 2, 0, -1]) cylinder(d = screw_d, h = bar_t + 2);
            if (m4_recess)
                translate([s * screw_spacing / 2, 0, bar_t - m4_recess_depth])
                    cylinder(d = m4_recess_af / cos(30), h = m4_recess_depth + 1, $fn = 6);
        }
        // agujeros cilíndricos de los intermitentes (a lo largo, atraviesan cada bloque)
        for (s = [-1, 1])
            translate([s * (total_len / 2 - block_len / 2), 0, stem_z])
                rotate([0, 90, 0]) cylinder(d = stem_d, h = block_len + 2, center = true);
    }
}

bracket();
