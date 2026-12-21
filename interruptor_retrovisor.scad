// Mando de intermitentes que se monta sobre la abrazadera del retrovisor (Fiido T2)
//
// La abrazadera del retrovisor tiene una mitad visible (la que mira al ciclista) con dos
// agujeros pasantes, uno por encima y otro por debajo del manillar. Esta pieza es una
// tapa que cubre esa cara visible y se sujeta con esos mismos dos tornillos (más largos).
// A un lado, hacia la potencia, lleva la cápsula del interruptor ON-OFF-ON con la palanca
// inclinada hacia el ciclista. El interruptor entra por detrás y se cierra con un tapón
// con salida de cable.
//
// Ejes (montado en la bici):
//   X = a lo largo del manillar (+X = izquierda del ciclista)
//   Y = hacia el ciclista; Y = 0 es el plano donde apoyan las cabezas de los tornillos
//   Z = arriba; Z = 0 es la altura del eje del manillar
// Las medidas de la abrazadera salen de fotos: compruébalas con un calibre.

/* [Qué generar] */
part = "montado";      // "montado", "soporte", "tapon", "imprimir"
side = -1;             // -1: manillar izquierdo (cápsula hacia la potencia); +1: manillar derecho
show_ref = true;       // en "montado": abrazadera, manillar e interruptor de referencia

/* [Abrazadera del retrovisor (MEDIR)] */
scr_sp    = 36;        // distancia entre los dos tornillos
scr_d     = 5.5;       // agujero de paso (M5)
head_d    = 13;        // hueco para la cabeza con valona y la llave de vaso
cl_w      = 21;        // ancho de la abrazadera a lo largo del manillar
bar_d     = 22.2;      // manillar
bar_y     = -13.6;     // eje del manillar respecto al apoyo de las cabezas
ring_r    = 17;        // radio exterior del aro de la abrazadera
boss_d    = 16.5;      // cilindro donde rosca el brazo del espejo
boss_y    = -7.6;      // su eje respecto al apoyo de las cabezas
boss_z1   = 40;        // hasta dónde sube
boss_up   = true;      // el cilindro del espejo está arriba (tornillo de arriba pasa por su base)
ear_w     = 13;        // orejeta del tornillo de abajo
clear     = 1;         // holgura alrededor de la abrazadera

/* [Tapa] */
leg_d     = 9;         // patas que apoyan en los asientos de los tornillos
plate_y   = 4.5;       // cara interior de la tapa (deja pasar el abombado del aro)
plate_t   = 5;         // grosor de la tapa
head_sink = 3;         // la cabeza se hunde en la tapa
cover_m   = 2.5;       // margen de la tapa alrededor de la abrazadera
round_r   = 3;

/* [Interruptor] */
// Interruptor miniatura típico: cuerpo 13 x 8 x 10, casquillo 1/4"-40 o M6.
bush_d    = 6.6;
panel_t   = 3;
cav_x     = 15;
cav_y     = 11;
cav_len   = 18;        // del panel al tapón: cuerpo + patillas + soldaduras
wall      = 2.2;
tilt      = 0;         // inclinación de la palanca hacia arriba (0 = horizontal, hacia el ciclista)
pan_z     = 22;        // altura del centro del panel sobre el eje del manillar: la cápsula pasa por encima del manillar
flush     = 0;         // cuánto sobresale el panel respecto a la cara de la tapa (0 = a ras)
pod_gap   = 1.5;       // separación lateral entre la cápsula y la abrazadera
pod_r     = 3.5;

/* [Tapón] */
plug_len  = 4;         // lo que entra en la cápsula
plug_fl   = 2;         // valona
plug_tol  = 0.15;      // holgura por lado (ajústala a tu impresora)
cable_d   = 5;

$fn = 64;
big = 200;
eps = 0.01;

R      = bar_d / 2;
pod_x  = cav_x + 2 * wall;
pod_h  = cav_y / 2 + wall;
L      = panel_t + cav_len + plug_len;      // largo de la cápsula a lo largo del eje
pod_xc = cl_w / 2 + cover_m + pod_gap + pod_x / 2 - 2;   // centro de la cápsula en X (sin signo)
s_t = sin(tilt); c_t = cos(tilt);

// el panel se pone lo más cerca posible del manillar sin que la cápsula ni el tapón lo toquen
Rc = R + 2.5;
function need(dy, dz) = let(z = pan_z + dz) abs(z) >= Rc ? -big : bar_y + sqrt(Rc * Rc - z * z) - dy;
// puntos del contorno trasero e inferior de la cápsula (coordenadas locales -> desplazamiento)
function off(ly, lz) = [ly * s_t + lz * c_t, -ly * c_t + lz * s_t];   // [dY, dZ]
pts = concat(
    [for (ly = [-pod_h : 1 : pod_h]) off(ly, -L - plug_fl)],
    [for (lz = [-L - plug_fl : 1 : 0]) off(pod_h, lz)],
    [for (lz = [-L - plug_fl : 1 : 0]) off(-pod_h, lz)]);
pan_y = max(concat([plate_y + plate_t + flush], [for (p = pts) need(p[0], p[1])]));

zs = boss_up ? 1 : -1;      // refleja en Z si el cilindro del espejo está abajo

// marco del interruptor: origen en el centro exterior del panel, +z local = palanca
module sw_frame() { translate([side * pod_xc, pan_y, pan_z]) rotate([tilt - 90, 0, 0]) children(); }

module rbox(p0, p1, r) {
    hull() for (x = [p0[0] + r, p1[0] - r], y = [p0[1] + r, p1[1] - r], z = [p0[2] + r, p1[2] - r])
        translate([x, y, z]) sphere(r = r, $fn = 24);
}

// ---------- abrazadera del retrovisor (zona prohibida) ----------
module clamp_model(c = 0) {
    // aro
    translate([0, bar_y, 0]) rotate([0, 90, 0]) cylinder(r = ring_r + c, h = cl_w + 2 * c, center = true);
    // cuerpo entre el aro y los asientos de los tornillos
    translate([-cl_w / 2 - c, -30, -scr_sp / 2 - 4 - c]) cube([cl_w + 2 * c, 30 + c, scr_sp + 8 + 2 * c]);
    // cilindro del espejo
    mirror([0, 0, zs < 0 ? 1 : 0]) translate([0, boss_y, scr_sp / 2 - 8]) cylinder(d = boss_d + 2 * c, h = boss_z1 - scr_sp / 2 + 8 + c);
    // orejeta del otro tornillo
    mirror([0, 0, zs < 0 ? 1 : 0]) translate([-ear_w / 2 - c, -30, -scr_sp / 2 - 7 - c]) cube([ear_w + 2 * c, 30 + c, 14 + 2 * c]);
}
module bar_model(c = 0) { translate([0, bar_y, 0]) rotate([0, 90, 0]) cylinder(r = R + c, h = 300, center = true); }

// ---------- soporte ----------
cov_z = scr_sp / 2 + leg_d / 2 + cover_m + 2;
module cover() {
    rbox([-cl_w / 2 - cover_m, 0, -cov_z], [cl_w / 2 + cover_m, plate_y + plate_t, cov_z], round_r);
}
module pod() {
    sw_frame() rbox([-pod_x / 2, -pod_h, -L], [pod_x / 2, pod_h, 0], pod_r);
}

module soporte() {
    difference() {
        union() {
            difference() {
                union() {
                    cover();
                    // unión cápsula-tapa solo en la franja de la cápsula: la tapa sigue siendo un rectángulo limpio
                    hull() {
                        pod();
                        intersection() {
                            cover();
                            translate([-big / 2, -big / 2, pan_z - pod_h - 3]) cube(big);
                        }
                    }
                }
                clamp_model(clear);
                bar_model(2);
                // nada por detrás del plano de los asientos fuera de la cápsula
                difference() {
                    translate([-big / 2, -big, -big / 2]) cube(big);
                    hull() pod();
                }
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
            translate([0, 0, plate_y + plate_t - head_sink]) cylinder(d = head_d, h = big);
        }
        // hueco del interruptor (abierto por detrás) y casquillo
        sw_frame() {
            translate([-cav_x / 2, -cav_y / 2, -L - 1]) cube([cav_x, cav_y, L + 1 - panel_t]);
            translate([0, 0, -panel_t - 1]) cylinder(d = bush_d, h = panel_t + 2);
        }
    }
}

// ---------- tapón trasero con salida de cable ----------
module tapon() {
    difference() {
        union() {
            translate([-cav_x / 2 + plug_tol, -cav_y / 2 + plug_tol, 0])
                cube([cav_x - 2 * plug_tol, cav_y - 2 * plug_tol, plug_len]);
            translate([0, 0, -plug_fl]) rbox([-pod_x / 2 + 0.5, -pod_h + 0.5, 0], [pod_x / 2 - 0.5, pod_h - 0.5, plug_fl + 0.5], 1);
        }
        translate([0, 0, -big / 2]) cylinder(d = cable_d, h = big);
        // vaciado para que no choque con las patillas
        translate([-cav_x / 2 + 1.5, -cav_y / 2 + 1.5, 1.2]) cube([cav_x - 3, cav_y - 3, plug_len]);
    }
}

module switch_ref() {
    sw_frame() translate([0, 0, -panel_t]) {
        color("red") translate([-6.5, -4, -11.5]) cube([13, 8, 10]);
        color("silver") {
            translate([0, 0, -1.5]) cylinder(d = 6.35, h = 11.5);
            translate([0, 0, -1.5]) cylinder(d = 9.5, h = 1.5, $fn = 6);
            translate([0, 0, panel_t]) cylinder(d = 9.5, h = 2.5, $fn = 6);
            translate([0, 0, 10]) cylinder(d1 = 3, d2 = 4.5, h = 11);
            for (x = [-4.7, 0, 4.7]) translate([x - 0.6, -1, -16.5]) cube([1.2, 2, 5]);
        }
    }
}

echo(pan_y = pan_y, screw_extra = plate_y + plate_t - head_sink);

// se imprime boca abajo: la cara de la tapa y el panel del interruptor están en el mismo plano
// (Y = pan_y), así que todo apoya en la cama y el hueco del interruptor queda vertical, sin soportes.
// Único voladizo: el techo de los rebajes de las cabezas (puente corto, se imprime bien).
module print_soporte() {
    translate([0, 0, max(pan_y, plate_y + plate_t)]) rotate([-90, 0, 0]) soporte();
}

if (part == "montado") {
    color("SlateGray") soporte();
    sw_frame() translate([0, 0, -L]) color("DimGray") tapon();
    if (show_ref) {
        switch_ref();
        %clamp_model();
        %bar_model();
    }
} else if (part == "soporte") {
    print_soporte();
} else if (part == "tapon") {
    translate([0, 0, plug_fl]) tapon();
} else if (part == "imprimir") {
    print_soporte();
    translate([0, 50, plug_fl]) tapon();
}
