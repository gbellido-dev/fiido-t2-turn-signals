// Mando de intermitentes para manillar (Fiido T2) - v2
// - Corte HORIZONTAL por el eje del manillar: pieza superior + pieza inferior.
// - 2 tornillos M3 verticales que roscan en insertos de latón (termofijados)
//   puestos en la pieza superior; las cabezas quedan escondidas por debajo.
// - Forma compacta y redondeada: el aro, la cápsula del interruptor y las
//   orejetas de los tornillos se funden en una sola silueta suave (hull).
// - Interruptor de palanca miniatura ON-OFF-ON detrás del manillar (lado del
//   ciclista), con la palanca inclinada 'tilt' grados hacia el ciclista.
//   version = "A": palanca hacia arriba.  version = "B": reflejo, palanca hacia abajo.
//
// Ejes (montado): X = a lo largo del manillar, Y = hacia delante (-Y = ciclista), Z = arriba.

/* [Qué generar] */
version = "A";         // "A" palanca arriba, "B" palanca abajo
part = "montado";      // "montado", "imprimir", "superior", "inferior"
show_switch = true;

/* [Manillar] */
bar_d     = 22.2;      // diámetro del manillar donde va el mando (mídelo)
ring_wall = 4;
ring_w    = 18;        // anchura del aro a lo largo del manillar
split_gap = 0.8;       // hueco entre piezas para que aprieten
round_r   = 4;         // redondeo general

/* [Interruptor] */
// Interruptor miniatura típico (MTS-103 y similares): cuerpo 13 x 8 x 10 mm,
// patillas ~5 mm, casquillo 1/4"-40 (6,35 mm) o M6 de ~9 mm de rosca.
bush_d    = 6.6;       // agujero del casquillo
panel_t   = 3;         // espesor del panel donde se atornilla
cav_x     = 15;        // hueco interior a lo largo del manillar (cuerpo 13 + 1 por lado)
cav_y     = 11;        // hueco interior en el otro sentido (cuerpo 8 + 1,5 por lado)
cav_depth = 16;        // profundidad de la cápsula bajo el panel (cuerpo + patillas)
cav_bot   = -7;        // fondo del hueco en la otra pieza (z; se refleja en la versión B)
wall      = 2.2;
tilt      = 15;        // inclinación de la palanca hacia el ciclista (grados); 15° = compacto y cómodo
pan_z     = 14;        // altura del centro del panel sobre el eje del manillar (mínima sin que la palanca roce)
pod_r     = 4;         // redondeo de la cápsula
bar_clear = 2;         // pared mínima entre el hueco y el manillar

/* [Cable] */
cable_d = 5;           // A: sale por abajo.  B: sale por el lateral (cable_side)
cable_side = 1;        // B: +1 / -1, lado del manillar por el que sale

/* [Tornillos M3 + insertos] */
screw_d   = 3.4;
head_d    = 6.0;       // cabeza Allen M3 = 5,5
head_z    = -6.0;      // apoyo de la cabeza: con M3x12 rosca ~5,5 mm en el inserto
insert_d  = 4.0;       // agujero para el inserto (mira el diámetro recomendado del tuyo)
insert_h  = 6.0;       // profundidad del agujero del inserto

$fn = 64;
big = 200;

f   = version == "B" ? -1 : 1;
R   = bar_d / 2;
Ro  = R + ring_wall;
s   = sin(tilt);
c   = cos(tilt);
h   = cav_y / 2;
pod_x = cav_x + 2 * wall;
pod_h = h + wall;
bot_z = cav_bot - wall;

// centro del panel: lo más cerca del manillar que permite bar_clear
pan_y = -(R + bar_clear + s * (pan_z + h * s)) / c - h * c;

// (versión A, sin reflejar) y de las caras trasera/delantera del hueco a la altura z
function y_rear(z)  = pan_y - h * c + (pan_z - h * s - z) / c * s;
function y_front(z) = pan_y + h * c + (pan_z + h * s - z) / c * s;

scr_y  = R + insert_d / 2 + 1.2;                  // tornillo delantero, pegado al aro
cl     = 1.2;
rear_y = f > 0
    ? min(y_rear(insert_h + split_gap / 2) - insert_d / 2 - cl, y_rear(head_z) - head_d / 2 - cl)
    : min(y_rear(-split_gap / 2) - insert_d / 2 - cl, pan_y - h * c + panel_t * s - head_d / 2 - cl);
cab_y  = pan_y + (pan_z - cav_bot) * tan(tilt);

// refleja en Z para la versión B
module flipz() { mirror([0, 0, f < 0 ? 1 : 0]) children(); }

// marco del interruptor: origen en el centro de la cara exterior del panel,
// eje +Z local = eje de la palanca
module sw_frame() { flipz() translate([0, pan_y, pan_z]) rotate([tilt, 0, 0]) children(); }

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

// orejeta de un tornillo: elipsoide alargado (sin aristas), desplazado 'yoff'
// hacia la cápsula/aro para que por fuera quede bien redondeado
module boss(y, ry, yoff) {
    zc = 0.5; rz = 11.5;
    hull() for (sx = [-1, 1])
        translate([sx * (ring_w / 2 - ry), y + yoff, zc]) scale([1, 1, rz / ry]) sphere(r = ry, $fn = 32);
}

module shell() {
    hull() {
        ring();
        // cápsula inclinada del interruptor
        sw_frame() rbox([-pod_x / 2, -pod_h, -(panel_t + cav_depth + wall)], [pod_x / 2, pod_h, 0], pod_r);
        // fondo de la caja, en la otra pieza
        flipz() rbox([-pod_x / 2, y_rear(0) - wall, bot_z], [pod_x / 2, y_front(cav_bot) + wall, 1], pod_r);
        boss(scr_y, 5.0, -1);
        boss(rear_y, 5.3, 1);
    }
}

module cavity() {
    intersection() {
        // prisma a lo largo del eje, abierto hacia el corte para meter el interruptor
        sw_frame() translate([-cav_x / 2, -cav_y / 2, -panel_t - 60]) cube([cav_x, cav_y, 60]);
        flipz() translate([-big / 2, -big / 2, cav_bot]) cube(big);
    }
}

module mando() {
    difference() {
        shell();
        rotate([0, 90, 0]) cylinder(d = bar_d, h = big, center = true);
        cavity();
        // casquillo
        sw_frame() translate([0, 0, -panel_t - 1]) cylinder(d = bush_d, h = panel_t + 2);
        // salida de cable
        if (f > 0) translate([0, cab_y, bot_z - 5]) cylinder(d = cable_d, h = 10);
        else translate([0, cab_y, -cav_bot - cable_d / 2 - 0.5]) rotate([0, cable_side * 90, 0]) cylinder(d = cable_d, h = big);
        // tornillos: pasante abajo + cabeza escondida, inserto arriba
        for (y = [scr_y, rear_y]) translate([0, y, 0]) {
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

if (part == "montado") {
    color("DimGray") half(1);
    color("SlateGray") half(-1);
    if (show_switch) switch_ref();
    %rotate([0, 90, 0]) cylinder(d = bar_d, h = 100, center = true);
} else if (part == "superior") {
    translate([0, 0, -split_gap / 2]) half(1);
} else if (part == "inferior") {
    rotate([180, 0, 0]) translate([0, 0, split_gap / 2]) half(-1);
} else if (part == "imprimir") {   // las dos apoyadas en la cara de corte
    translate([-20, 0, 0]) translate([0, 0, -split_gap / 2]) half(1);
    translate([ 20, 0, 0]) rotate([180, 0, 0]) translate([0, 0, split_gap / 2]) half(-1);
}
