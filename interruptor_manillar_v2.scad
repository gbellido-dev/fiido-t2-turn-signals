// Mando de intermitentes para manillar (Fiido T2) - v2
// - Corte HORIZONTAL por el eje del manillar: pieza superior + pieza inferior.
// - 2 tornillos M3 verticales que roscan en insertos de latón (termofijados)
//   puestos en la pieza superior; las cabezas quedan escondidas por debajo.
// - Forma redondeada: el aro y la cápsula del interruptor se funden en una
//   sola silueta suave (hull), sin aristas vivas.
// - Interruptor de palanca miniatura ON-OFF-ON, palanca hacia arriba, justo
//   detrás del manillar (lado del ciclista), a la altura del pulgar.
//
// Ejes (montado): X = a lo largo del manillar, Y = hacia delante (-Y = ciclista), Z = arriba.

/* [Qué generar] */
part = "montado";      // "montado", "imprimir", "superior", "inferior"
show_switch = true;

/* [Manillar] */
bar_d     = 22.2;      // diámetro del manillar donde va el mando (mídelo)
ring_wall = 4;
ring_w    = 18;        // anchura del aro a lo largo del manillar
split_gap = 0.8;       // hueco entre piezas para que aprieten
round_r   = 4;         // redondeo general

/* [Interruptor] */
bush_d  = 6.6;         // casquillo 1/4"-40 (6,35) o M6
panel_t = 3;           // espesor del techo donde se atornilla el interruptor
cav_x   = 17;          // hueco interior (cuerpo ~13 mm a lo largo del manillar)
cav_y   = 15;          // hueco interior (cuerpo ~8 mm)
cav_bot = -8;          // fondo del hueco (z), para patillas y soldaduras
wall    = 2.5;

/* [Cable] */
cable_d = 5;           // salida por abajo, escondida

/* [Tornillos M3 + insertos] */
screw_d   = 3.4;
head_d    = 6.2;
head_z    = -6.5;      // apoyo de la cabeza: con M3x12 rosca ~5 mm en el inserto
insert_d  = 4.0;       // agujero para el inserto (mira el diámetro recomendado del tuyo)
insert_h  = 6.0;       // profundidad del agujero del inserto

$fn = 64;
big = 200;

R      = bar_d / 2;
Ro     = R + ring_wall;
scr_y  = R + insert_d / 2 + 1.7;            // tornillos delante y detrás del manillar
cav_y1 = -scr_y - head_d / 2 - 1.2;          // cara del hueco hacia el manillar
cav_y0 = cav_y1 - cav_y;
sw_y   = (cav_y0 + cav_y1) / 2;             // eje del interruptor
top_z  = Ro;                                // techo de la cápsula a ras del aro
pan_z  = top_z - panel_t;                   // cara interior del techo
pod_y0 = cav_y0 - wall - 1;
pod_x  = cav_x + 2 * wall;
bot_z  = cav_bot - wall;

module rbox(p0, p1, r) {
    hull() for (x = [p0[0] + r, p1[0] - r], y = [p0[1] + r, p1[1] - r], z = [p0[2] + r, p1[2] - r])
        translate([x, y, z]) sphere(r = r, $fn = 32);
}

// cilindro del aro con los cantos redondeados
module ring() {
    hull() for (sx = [-1, 1])
        translate([sx * (ring_w / 2 - round_r), 0, 0]) rotate([0, 90, 0])
            rotate_extrude($fn = 96) translate([Ro - round_r, 0]) circle(r = round_r, $fn = 32);
}

module shell() {
    hull() {
        ring();
        // cápsula del interruptor (detrás del manillar)
        rbox([-pod_x / 2, pod_y0, bot_z], [pod_x / 2, cav_y1, top_z], round_r + 1);
        // orejeta del tornillo delantero
        rbox([-ring_w / 2 + 1, scr_y - 4.5, head_z - 3], [ring_w / 2 - 1, scr_y + 4.5, insert_h + 3], round_r);
    }
}

module mando() {
    difference() {
        shell();
        rotate([0, 90, 0]) cylinder(d = bar_d, h = big, center = true);
        // hueco del interruptor
        translate([-cav_x / 2, cav_y0, cav_bot]) cube([cav_x, cav_y, pan_z - cav_bot]);
        // casquillo
        translate([0, sw_y, pan_z - 1]) cylinder(d = bush_d, h = panel_t + 2);
        // cable por abajo
        translate([0, sw_y, bot_z - 5]) cylinder(d = cable_d, h = 10);
        // tornillos: pasante abajo + cabeza escondida, inserto arriba
        for (y = [scr_y, -scr_y]) translate([0, y, 0]) {
            translate([0, 0, -big / 2]) cylinder(d = screw_d, h = big / 2);
            translate([0, 0, -big / 2 + head_z]) cylinder(d = head_d, h = big / 2);
            cylinder(d = insert_d, h = insert_h + split_gap / 2);
        }
    }
}

module half(side) {   // +1 superior, -1 inferior
    intersection() {
        mando();
        translate([-big / 2, -big / 2, side > 0 ? split_gap / 2 : -big - split_gap / 2]) cube(big);
    }
}

module switch_ref() {
    translate([0, sw_y, pan_z]) {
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

if (part == "montado") {
    color("DimGray") half(1);
    color("SlateGray") half(-1);
    if (show_switch) switch_ref();
    %rotate([0, 90, 0]) cylinder(d = bar_d, h = 100, center = true);
} else if (part == "superior") {
    translate([0, 0, -split_gap / 2]) half(1);
} else if (part == "inferior") {
    rotate([180, 0, 0]) translate([0, 0, split_gap / 2]) half(-1);
} else {   // las dos apoyadas en la cara de corte
    translate([-20, 0, 0]) translate([0, 0, -split_gap / 2]) half(1);
    translate([ 20, 0, 0]) rotate([180, 0, 0]) translate([0, 0, split_gap / 2]) half(-1);
}
