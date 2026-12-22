// Mando de intermitentes que se monta sobre la abrazadera del retrovisor (Fiido T2)
//
// La abrazadera del retrovisor tiene una mitad visible (la que mira al ciclista) con dos
// agujeros pasantes, uno por encima y otro por debajo del manillar. Esta pieza abraza esa
// cara visible y se sujeta con esos mismos dos tornillos (más largos). Baja por la cara de
// la abrazadera y, por DEBAJO de ella, envuelve el interruptor ON-OFF-ON: el cuerpo queda
// escondido bajo la abrazadera y solo asoma la palanca, hacia el ciclista.
// El interruptor entra por detrás y se cierra con un tapón con salida de cable.
//
// Ejes (montado en la bici):
//   X = a lo largo del manillar
//   Y = hacia el ciclista; Y = 0 es el plano donde apoyan las cabezas de los tornillos
//   Z = arriba; Z = 0 es la altura del eje del manillar
// Las medidas de la abrazadera salen de fotos: compruébalas con un calibre.

/* [Qué generar] */
part = "montado";      // "montado", "explotada", "soporte", "tapon", "imprimir"
show_ref = true;       // en "montado": abrazadera, manillar e interruptor de referencia

/* [Abrazadera del retrovisor (MEDIR)] */
scr_sp    = 32;        // distancia entre los dos tornillos (medida: 32)
scr_d     = 6.5;       // agujero de paso (M5 con holgura de sobra)
head_d    = 13;        // hueco para la cabeza con valona y la llave de vaso
cl_w      = 17;        // ancho de la abrazadera a lo largo del manillar (probado: el hueco de 19+2 quedaba 2 mm ancho)
bar_d     = 22.2;      // manillar
bar_y     = -16;       // eje del manillar respecto al apoyo de las cabezas (foto: ~16)
ring_r    = 19.7;      // radio exterior del aro de la abrazadera (foto: ~19,7)
boss_d    = 13;        // cilindro de arriba donde rosca el brazo del espejo (foto: ~13)
boss_y    = -7.6;      // su eje respecto al apoyo de las cabezas
boss_z1   = 35.5;      // hasta dónde sube (foto: ~19,5 por encima del tornillo de arriba)
ear_w     = cl_w;      // orejeta del tornillo de abajo
ear_bot   = 5;         // del centro del tornillo de abajo al borde de abajo de la abrazadera (foto: ~5)
cl_depth  = 32;        // fondo de la abrazadera completa (las dos mitades) desde el apoyo de las cabezas
clear     = 1;         // holgura alrededor de la abrazadera

/* [Tapa] */
leg_d     = 9;         // patas que apoyan en los asientos de los tornillos
plate_y   = 4.5;       // cara interior de la tapa (deja pasar el abombado del aro)
plate_t   = 5;         // grosor de la tapa
head_sink = 3;         // la cabeza se hunde en la tapa
cover_m   = 2.5;       // margen de la tapa a cada lado de la abrazadera
cover_top = 25;        // hasta dónde sube la tapa (el cilindro del espejo queda libre)
round_r   = 3;

/* [Interruptor] */
// Interruptor miniatura típico: cuerpo 13 x 8 x 10, casquillo 1/4"-40 o M6.
bush_d    = 6.6;
panel_t   = 3;
cav_x     = 14;        // interruptor 13 + 0,5 de holgura por lado
cav_y     = 9;         // interruptor 8 + 0,5 de holgura por lado
cav_len   = 18;        // del panel al tapón: cuerpo + patillas + soldaduras
wall      = 3.2;       // pared arriba/abajo (la cápsula mantiene su tamaño exterior)
tilt      = -15;       // inclinación de la palanca: negativo = hacia abajo, como en el croquis
flush     = 0;         // cuánto sobresale el panel respecto a la cara de la tapa
pod_gap   = 1;         // separación extra entre la cápsula y la parte de abajo de la abrazadera
pod_r     = 3.5;

/* [Tapón] */
// El tapón es el final redondeado de la propia cápsula, cortado con un plano: por fuera sigue la
// forma de la pieza y solo se ve una línea de unión. Por dentro lleva un labio que entra en el hueco.
plug_len  = 4;         // largo del tapón (el corte queda a esta distancia del final de la cápsula)
plug_end  = 1.6;       // grosor del fondo del tapón
lip_len   = 3;         // labio que entra en el hueco de la cápsula
lip_w     = 1.2;       // pared del labio
plug_tol  = 0.15;      // holgura por lado del labio (ajústala a tu impresora)
cable_d   = 5;

$fn = 64;
big = 200;
eps = 0.01;

R      = bar_d / 2;
pod_w  = max(cav_x + 2 * wall, cl_w + 2 * cover_m);   // mismo ancho que la tapa: perfil continuo
pod_h  = cav_y / 2 + wall;
L      = panel_t + cav_len + plug_len;      // largo de la cápsula a lo largo del eje
face_y = plate_y + plate_t;                 // cara exterior de la tapa
cl_bot = -(scr_sp / 2 + ear_bot);           // parte de abajo de la abrazadera
s_t = sin(tilt); c_t = cos(tilt);

// el borde más adelantado del panel queda a ras de la tapa
pan_y = face_y + flush - pod_h * abs(s_t);
// la parte más alta de la cápsula (con el tapón) queda justo por debajo de la abrazadera
top_off = max(pod_h * c_t, -L * s_t + pod_h * c_t);
pan_z = cl_bot - clear - pod_gap - top_off;

// marco del interruptor: origen en el centro exterior del panel, +z local = palanca
module sw_frame() { translate([0, pan_y, pan_z]) rotate([tilt - 90, 0, 0]) children(); }

module rbox(p0, p1, r) {
    hull() for (x = [p0[0] + r, p1[0] - r], y = [p0[1] + r, p1[1] - r], z = [p0[2] + r, p1[2] - r])
        translate([x, y, z]) sphere(r = r, $fn = 24);
}

// ---------- abrazadera del retrovisor (zona prohibida) ----------
module clamp_model(c = 0) {
    // aro
    translate([0, bar_y, 0]) rotate([0, 90, 0]) cylinder(r = ring_r + c, h = cl_w + 2 * c, center = true);
    // cuerpo entre el aro y los asientos de los tornillos (las dos mitades). Por arriba sigue hasta
    // el final de la abrazadera, donde se curva hacia el cilindro del espejo: el hueco de la pieza
    // queda abierto por ese extremo y no hay ningún borde que tropiece con esa curva
    translate([-cl_w / 2 - c, -cl_depth - c, -scr_sp / 2 - 4 - c]) cube([cl_w + 2 * c, cl_depth + 2 * c, boss_z1 + scr_sp / 2 + 4 + 2 * c]);
    // cilindro del espejo
    translate([0, boss_y, scr_sp / 2 - 8]) cylinder(d = boss_d + 2 * c, h = boss_z1 - scr_sp / 2 + 8 + c);
    // orejeta del tornillo de abajo
    translate([-ear_w / 2 - c, -cl_depth - c, cl_bot - c]) cube([ear_w + 2 * c, cl_depth + 2 * c, ear_bot + 7 + 2 * c]);
}
module bar_model(c = 0) { translate([0, bar_y, 0]) rotate([0, 90, 0]) cylinder(r = R + c, h = 300, center = true); }

// ---------- soporte ----------
module cover() {
    rbox([-pod_w / 2, 0, cl_bot - clear - pod_gap - pod_h], [pod_w / 2, face_y, cover_top], round_r);
}
module pod() {
    sw_frame() rbox([-pod_w / 2, -pod_h, -L], [pod_w / 2, pod_h, 0], pod_r);
}

// forma exterior completa (tapa + cápsula), antes de vaciarla
module body_outer() {
    cover();
    // la tapa baja por la cara de la abrazadera y envuelve la cápsula por debajo
    hull() {
        pod();
        intersection() {
            cover();
            translate([-big / 2, -big / 2, -big + cl_bot]) cube(big);
        }
    }
}
// zona del tapón: los últimos plug_len mm de la cápsula, cortados con un plano perpendicular al eje
module plug_zone() {
    sw_frame() translate([-big / 2, -pod_h - 4, -L - 2]) cube([big, 2 * pod_h + 8, plug_len + 2]);
}

module soporte() {
    difference() {
        union() {
            difference() {
                body_outer();
                plug_zone();
                clamp_model(clear);
                bar_model(2);
            }
            // patas sobre los asientos de los tornillos
            difference() {
                for (z = [-scr_sp / 2, scr_sp / 2])
                    translate([0, 0, z]) rotate([-90, 0, 0]) cylinder(d = leg_d, h = plate_y + eps);
                clamp_model(0);   // se adaptan a lo que sobresalga del asiento
            }
        }
        // tornillos y hueco para las cabezas
        for (z = [-scr_sp / 2, scr_sp / 2]) translate([0, 0, z]) rotate([-90, 0, 0]) {
            translate([0, 0, -1]) cylinder(d = scr_d, h = big);
            translate([0, 0, face_y - head_sink]) cylinder(d = head_d, h = big);
        }
        // hueco del interruptor (abierto por detrás) y casquillo
        sw_frame() {
            translate([-cav_x / 2, -cav_y / 2, -L - 1]) cube([cav_x, cav_y, L + 1 - panel_t]);
            translate([0, 0, -panel_t - 1]) cylinder(d = bush_d, h = panel_t + 2);
        }
    }
}

// ---------- tapón: el final redondeado de la cápsula ----------
// en coordenadas de la bici (ya colocado)
module tapon_montado() {
    difference() {
        union() {
            intersection() { body_outer(); plug_zone(); }
            // labio que entra en el hueco
            sw_frame() translate([0, 0, -L + plug_len - eps]) difference() {
                translate([-cav_x / 2 + plug_tol, -cav_y / 2 + plug_tol, 0])
                    cube([cav_x - 2 * plug_tol, cav_y - 2 * plug_tol, lip_len + eps]);
                translate([-cav_x / 2 + plug_tol + lip_w, -cav_y / 2 + plug_tol + lip_w, -1])
                    cube([cav_x - 2 * (plug_tol + lip_w), cav_y - 2 * (plug_tol + lip_w), lip_len + 2]);
            }
        }
        clamp_model(clear);
        bar_model(2);
        sw_frame() {
            // por dentro sigue el hueco del interruptor: más sitio para las soldaduras
            translate([-cav_x / 2 + plug_tol + lip_w, -cav_y / 2 + plug_tol + lip_w, -L + plug_end])
                cube([cav_x - 2 * (plug_tol + lip_w), cav_y - 2 * (plug_tol + lip_w), plug_len]);
            // salida del cable, con los bordes achaflanados
            translate([0, 0, -L - 1]) cylinder(d = cable_d, h = plug_end + 2);
            translate([0, 0, -L - eps]) cylinder(d1 = cable_d + 1.6, d2 = cable_d, h = 0.8);
        }
    }
}
// para imprimir: de pie sobre el final redondeado, con el labio hacia arriba
module tapon() {
    translate([0, 0, L]) rotate([90 - tilt, 0, 0]) translate([0, -pan_y, -pan_z]) tapon_montado();
}

module switch_ref() {
    sw_frame() translate([0, 0, -panel_t]) {
        // sin la tuerca interior: el cuerpo apoya directamente en el panel y aprieta la exterior
        color("red") translate([-6.5, -4, -10]) cube([13, 8, 10]);
        color("silver") {
            cylinder(d = 6.35, h = 10);
            translate([0, 0, panel_t]) cylinder(d = 9.5, h = 2.5, $fn = 6);
            translate([0, 0, 10]) cylinder(d1 = 3, d2 = 4.5, h = 11);
            for (x = [-4.7, 0, 4.7]) translate([x - 0.6, -1, -15]) cube([1.2, 2, 5]);
        }
    }
}

echo(pan_y = pan_y, pan_z = pan_z, screw_extra = face_y - head_sink);

// se imprime de lado: el perfil (como en el croquis) apoya en la cama. Las capas siguen la
// forma de gancho, que es como más resiste, y el hueco del interruptor solo necesita un puente corto.
module print_soporte() {
    translate([0, 0, pod_w / 2]) rotate([0, -90, 0]) soporte();
}

// ---------- vista explotada ----------
ex_sop = 72;      // la pieza se separa de la abrazadera hacia el ciclista
ex_scr = 22;      // los tornillos, más allá de la pieza
ex_sw  = 24;      // el interruptor sale por detrás de la cápsula
ex_nut = 16;      // la tuerca, por delante del panel
ex_cap = 44;      // el tapón, detrás del interruptor
scr_len = 30;     // tornillo de dibujo (M5)

module screw_m5() {   // cabeza hacia +Y, caña hacia -Y
    color("Gainsboro") {
        rotate([-90, 0, 0]) difference() {
            cylinder(d = 8.5, h = 5);
            translate([0, 0, 2]) cylinder(d = 4.6, h = 4, $fn = 6);
        }
        rotate([90, 0, 0]) cylinder(d = 5, h = scr_len);
    }
}
module switch_body() {
    sw_frame() translate([0, 0, -panel_t]) {
        color("red") translate([-6.5, -4, -10]) cube([13, 8, 10]);
        color("silver") {
            cylinder(d = 6.35, h = 10);
            translate([0, 0, 10]) cylinder(d1 = 3, d2 = 4.5, h = 11);
            for (x = [-4.7, 0, 4.7]) translate([x - 0.6, -1, -15]) cube([1.2, 2, 5]);
        }
    }
}
module switch_nut() { sw_frame() color("silver") cylinder(d = 9.5, h = 2.5, $fn = 6); }
module guide(p0, p1) {   // línea de montaje
    color("DarkGray") hull() { translate(p0) sphere(d = 0.5, $fn = 8); translate(p1) sphere(d = 0.5, $fn = 8); }
}
// desplaza a lo largo del eje de la palanca (+ = hacia la palanca)
module along(d) { translate([0, c_t * d, s_t * d]) children(); }

module explotada() {
    color("#2b2b2b") clamp_model();
    translate([0, ex_sop, 0]) {
        color("SlateGray") soporte();
        along(-ex_sw) switch_body();
        along(ex_nut) switch_nut();
        along(-ex_cap) color("DimGray") tapon_montado();
        // eje del interruptor
        guide([0, pan_y + c_t * (ex_nut + 4), pan_z + s_t * (ex_nut + 4)],
              [0, pan_y - c_t * (L + ex_cap + 4), pan_z - s_t * (L + ex_cap + 4)]);
    }
    for (z = [-scr_sp / 2, scr_sp / 2]) {
        translate([0, ex_sop + face_y - head_sink + ex_scr, z]) screw_m5();
        guide([0, -2, z], [0, ex_sop + face_y + ex_scr, z]);
    }
}

if (part == "explotada") {
    explotada();
} else if (part == "montado") {
    color("SlateGray") soporte();
    color("DimGray") tapon_montado();
    if (show_ref) {
        switch_ref();
        %clamp_model();
        %bar_model();
    }
} else if (part == "soporte") {
    print_soporte();
} else if (part == "tapon") {
    tapon();
} else if (part == "imprimir") {
    print_soporte();
    translate([0, 70, 0]) tapon();
}
