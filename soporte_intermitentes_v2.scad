// Soporte de intermitentes traseros para Fiido T2 – v2 (según croquis)
//
//   Vista lateral:               Vista desde el extremo:
//   ┌──────────────────────┐     ┌─────┬──────────────┐
//   │      barra 6 mm      │     │  6  │   9  ●   9   │  = 24 mm
//   ├────┐            ┌────┤     └─────┴──────────────┘
//   │blq │            │blq │  bloques de 12 mm, sobresalen 18 mm
//   └────┘            └────┘
//
// Ancho constante 28 mm. Largo total 160 mm.
//
// Orientación = orientación de impresión: barra plana sobre la cama (Z=0),
// bloques hacia arriba (+Z). X = largo de la pieza (lateral de la bici).

/* [Medidas del croquis] */
screw_spacing = 80;    // entre agujeros M4
screw_d       = 5.2;   // agujero para los tornillos de la luz (80 mm entre ejes)
bar_t         = 6;     // grosor de la barra
block_len     = 12;    // largo de cada bloque extremo
block_h       = 18;    // cuánto sobresale el bloque de la barra (total 6+18 = 24)
stem_d        = 10;    // agujero cilíndrico del espárrago (diámetro)
stem_from_bottom = 9;  // centro del agujero medido desde la cara libre del bloque

/* [Medidas generales] */
total_len = 160;       // largo total
corner_r  = 2;         // redondeo de cantos verticales (sin soft_edges)
soft_edges = true;     // redondea todo el contorno exterior (aristas de los extremos, bloques y barra)
soft_r     = 4;        // radio de ese redondeo

/* [Nervios de refuerzo] */
ribs        = true;
nut_clear   = 21;      // hueco libre entre nervios para la tuerca M10 (19,6 mm entre vértices)
rib_t       = 3.5;     // grosor de cada nervio
rib_len     = 23.5;    // largo del nervio si no hay bisagra (con bisagra llega hasta su eje)

/* [Puente pasacables central] */
cable_bridge = true;
bridge_len   = 20;     // largo del puente (en el eje de la pieza)
bridge_in_w  = 14;     // ancho libre para los cables
bridge_in_h  = 12;     // alto libre para los cables (desde la barra hasta lo alto del arco)
bridge_wall  = 4;      // grosor del arco
bridge_fillet = 3;     // redondeo de unión del arco con la barra

/* [Muesca para cable] */
cable_notch   = true;
notch_x       = -15;   // posición en X del centro de la muesca (25 mm del agujero M4 de x = -40, junto al cable de la luz)
notch_side    = 1;     // borde donde se abre: 1 = +Y, -1 = -Y
notch_w       = 6;     // ancho
notch_depth   = 5;     // profundidad desde el borde
notch_round   = 1.5;   // redondeo de las aristas de la muesca (para no dañar el cable)

/* [Bisagra abatible impresa (print-in-place)] */
hinge         = true;
pin_mode      = "printed"; // "printed" = pasador impreso; "screw" = agujero pasante para tornillo M3
screw_pin_d   = 3.2;       // agujero pasante en modo "screw" (3.2 = tornillo M3, 2.2 = varilla de 2 mm)
hinge_x       = 50.5;  // distancia del centro de la pieza al eje de cada bisagra
hinge_r       = 5;     // radio de los nudillos (el eje queda a esta altura de la cama)
pin_d         = 4.5;   // pasador impreso
pin_gap       = 0.35;  // holgura radial pasador-agujero
knuckle_gap   = 0.4;   // holgura entre nudillos
outer_knuckle = 5;     // ancho de cada nudillo exterior (parte móvil, unido al nervio)
detent_r      = 1.0;   // radio del resalte de enclavamiento
detent_pos    = 3.7;   // distancia del resalte al eje
detent_interf = 0.45;  // cuánto tiene que flexar el muelle para que salte
detent_gap    = 0.25;  // holgura de impresión alrededor del resalte

/* [Cabezas/tuercas M4] */
m4_spot         = true;  // rebaje redondo alrededor de los M4 para acortar el apriete
m4_spot_d       = 10;    // diámetro del fondo plano del rebaje
m4_spot_angle   = 45;    // inclinación de la pared del rebaje (90 = pared recta)
m4_spot_t       = 2.6;   // grosor que queda en el rebaje
m4_spot_side    = "bloques"; // "bloques" = cara de los bloques (lado del chasis), "luz" = cara plana
m4_recess       = false; // rebaje hexagonal en la cara de los bloques para la cabeza/tuerca M4
m4_recess_af    = 7.4;   // entre caras (admite tuerca M4 y cabeza Allen de 7 mm)
m4_recess_depth = 3.5;

$fn = 64;
eps = 0.01;
big = 200;

width   = nut_clear + 2 * rib_t;        // ancho constante de la base (28 mm)
total_h = bar_t + block_h;
// con bisagra, el nervio baja desde lo alto del bloque hasta el eje de la bisagra
rib_len_eff = hinge ? total_len / 2 - block_len - hinge_x : rib_len;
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
        translate([x_face - s * rib_len_eff - eps / 2, y0, 0]) cube([eps, rib_t, bar_t]);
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

// perfil en planta de la muesca: U abierta hacia el borde, con las esquinas
// de la entrada redondeadas
module notch_2d() {
    offset(r = -notch_round) offset(delta = notch_round)
        translate([notch_x, notch_side * width / 2]) mirror([0, notch_side < 0 ? 1 : 0]) {
            hull() {
                translate([0, -(notch_depth - notch_w / 2)]) circle(d = notch_w);
                translate([-notch_w / 2, 0]) square([notch_w, eps]);
            }
            // exterior de la barra (para redondear la entrada)
            translate([-notch_w / 2 - 3 * notch_round, 0]) square([notch_w + 6 * notch_round, 10]);
        }
}

// la muesca recortada al interior de la barra (para redondear solo sus aristas)
module notch_2d_inner() {
    intersection() {
        notch_2d();
        translate([-big / 2, -width / 2]) square([big, width]);
    }
}

module notch_cut() {
    n = 10;
    // corte pasante
    translate([0, 0, -1]) linear_extrude(height = bar_t + 2) notch_2d();
    // redondeo de los cantos superior e inferior (escalones de 0,15 mm)
    for (k = [1 : n]) {
        t  = notch_round * k / n;                                   // distancia al inicio del redondeo
        o  = notch_round - sqrt(notch_round * notch_round - t * t); // ensanche a esa altura
        h  = notch_round / n;
        for (z0 = [bar_t - notch_round + t - h, notch_round - t])   // arriba y abajo
            translate([0, 0, z0 - (z0 < bar_t / 2 ? eps : 0)])
                linear_extrude(height = h + eps) offset(r = o) notch_2d_inner();
    }
    // lo que sobresale por encima/debajo
    translate([0, 0, bar_t]) linear_extrude(height = 1) offset(r = notch_round) notch_2d_inner();
    translate([0, 0, -1])    linear_extrude(height = 1) offset(r = notch_round) notch_2d_inner();
}

// envolvente redondeada: caja total_len x width x total_h con todas las aristas a soft_r
module soft_envelope(h) {
    hull() for (sx = [-1, 1], sy = [-1, 1], sz = [0, 1])
        translate([sx * (total_len / 2 - soft_r), sy * (width / 2 - soft_r),
                   sz == 0 ? soft_r : h - soft_r])
            sphere(r = soft_r, $fn = 48);
}

module bracket_solid() {
    difference() {
        intersection() {
        union() {
            if (soft_edges)
                // barra con cantos inferiores redondeados y superiores suavizados
                intersection() {
                    hull() for (sx = [-1, 1], sy = [-1, 1])
                        translate([sx * (total_len / 2 - soft_r), sy * (width / 2 - soft_r), soft_r])
                            sphere(r = soft_r, $fn = 48);
                    translate([-total_len, -width, 0]) cube([2 * total_len, 2 * width, bar_t]);
                }
            else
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
        if (soft_edges) soft_envelope(total_h);
        else translate([-big, -big, -1]) cube([2 * big, 2 * big, big]);
        }
        // agujeros M4 (+ rebaje para que la cabeza/tuerca no choque con la tuerca M10)
        for (s = [-1, 1]) {
            translate([s * screw_spacing / 2, 0, -1]) cylinder(d = screw_d, h = bar_t + 2);
            if (m4_spot) {
                dep = bar_t - m4_spot_t;                          // profundidad del rebaje
                d2  = m4_spot_d + 2 * dep / tan(m4_spot_angle);    // diámetro en la superficie
                // recortado para que la cuesta no se coma la base del bloque
                intersection() {
                    translate([s * screw_spacing / 2, 0, 0])
                        if (m4_spot_side == "luz")
                            translate([0, 0, -eps]) cylinder(d1 = d2, d2 = m4_spot_d, h = dep + eps);
                        else
                            translate([0, 0, m4_spot_t]) cylinder(d1 = m4_spot_d, d2 = d2, h = dep + eps);
                    translate([-(total_len / 2 - block_len), -big / 2, -1])
                        cube([total_len - 2 * block_len, big, big]);
                }
            }
            if (m4_recess)
                translate([s * screw_spacing / 2, 0, bar_t - m4_recess_depth])
                    cylinder(d = m4_recess_af / cos(30), h = m4_recess_depth + 1, $fn = 6);
        }
        // agujeros cilíndricos de los intermitentes (a lo largo, atraviesan cada bloque)
        for (s = [-1, 1])
            translate([s * (total_len / 2 - block_len / 2), 0, stem_z])
                rotate([0, 90, 0]) cylinder(d = stem_d, h = block_len + 2, center = true);
        // muesca en U para el cable, con todas las aristas redondeadas
        if (cable_notch) notch_cut();
    }
}

// ---------------- bisagra ----------------
// Nudillo central  -> parte fija (base), con agujero para el pasador y resaltes.
// Nudillos de los bordes + pasador -> parte móvil, unidos a los nervios del bloque.
// Los brazos laterales móviles (nudillo + nervio) están separados del centro por
// una ranura y flexan hacia fuera para que el resalte salte de su muesca.
hz = hinge_r;                                        // altura del eje
cw = width - 2 * outer_knuckle - 2 * knuckle_gap;    // ancho del nudillo central (fijo)
x_block = total_len / 2 - block_len;                 // cara interior del bloque
bump_c  = cw / 2 + knuckle_gap + detent_interf - detent_r;         // centro de la esfera del resalte (en Y)

module axis_cyl(r, w) {          // cilindro en el eje de la bisagra derecha, a lo largo de Y
    translate([hinge_x, 0, hz]) rotate([90, 0, 0]) cylinder(r = r, h = w, center = true);
}

// resalte/muesca: al lado del eje, hacia el centro de la pieza
module detent_at(y, r) {
    translate([hinge_x - detent_pos, y, hz]) sphere(r = r, $fn = 32);
}

// parte móvil derecha: bloque + nervios + nudillos de los bordes + pasador
module moving_right() {
    difference() {
        union() {
            intersection() {
                bracket_solid();
                translate([hinge_x, -big / 2, -1]) cube([big, big, big]);
            }
            for (sy = [-1, 1])
                translate([0, sy * (width / 2 - outer_knuckle / 2), 0])
                    axis_cyl(hinge_r, outer_knuckle);       // nudillos de los bordes
            if (pin_mode == "printed")
                axis_cyl(pin_d / 2, width - 2 * eps);        // pasador impreso
        }
        if (pin_mode == "screw")
            axis_cyl(screw_pin_d / 2, width + 2);            // agujero pasante para el M3
        // hueco para el nudillo central fijo (sin cortar el pasador)
        difference() {
            axis_cyl(hinge_r + knuckle_gap, cw + 2 * knuckle_gap);
            if (pin_mode == "printed") axis_cyl(pin_d / 2, width);
        }
        // ranuras que liberan los brazos laterales para que hagan de muelle
        difference() {
            for (sy = [-1, 1])
                translate([hinge_x - 1, sy > 0 ? cw / 2 : -cw / 2 - knuckle_gap, -1])
                    cube([x_block - hinge_x + 1, knuckle_gap, big]);
            axis_cyl(pin_d / 2, width);
        }
        // muescas para los resaltes
        for (sy = [-1, 1]) detent_at(sy * bump_c, detent_r + detent_gap);
    }
}

module fixed_part() {
    // resaltes de enclavamiento (después de los cortes para que no se los coman)
    for (m = [0, 1]) mirror([m, 0, 0])
        for (sy = [-1, 1])
            intersection() {
                detent_at(sy * bump_c, detent_r);
                translate([0, sy > 0 ? cw / 2 - 1 : -big, 0]) cube([big, big - cw / 2 + 1, big]);
            }
    difference() {
        union() {
            intersection() {
                bracket_solid();
                translate([-hinge_x, -big / 2, -1]) cube([2 * hinge_x, big, big]);
            }
            for (m = [0, 1]) mirror([m, 0, 0]) {
                axis_cyl(hinge_r, cw);                                   // nudillo central
            }
        }
        for (m = [0, 1]) mirror([m, 0, 0]) {
            // hueco para los nudillos móviles de los bordes (|y| > cw/2)
            difference() {
                axis_cyl(hinge_r + knuckle_gap, width + 2);
                axis_cyl(hinge_r + 1, cw);
            }
            axis_cyl(pin_mode == "screw" ? screw_pin_d / 2 : pin_d / 2 + pin_gap, width + 2);
        }
    }
}

module hinged_bracket() {
    fixed_part();
    moving_right();
    mirror([1, 0, 0]) moving_right();
}

// para comprobar el giro: ángulo de abatimiento de la parte móvil derecha
test_angle = 0;
module moving_right_rotated(a) {
    translate([hinge_x, 0, hz]) rotate([0, a, 0]) translate([-hinge_x, 0, -hz]) moving_right();
}

if (hinge) hinged_bracket(); else bracket_solid();
