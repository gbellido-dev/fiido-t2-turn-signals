// Mando de intermitentes para manillar (Fiido T2)
// Caja + abrazadera partida en 2 piezas, unidas con 2 tornillos M3,
// para un interruptor de palanca miniatura ON-OFF-ON (rosca 1/4"-40 o M6).
//
// Ejes (montado en la bici):
//   X = a lo largo del manillar
//   Y = hacia delante (+Y se aleja del ciclista; la palanca mira a -Y, al ciclista)
//   Z = hacia arriba
// La pieza se parte por el plano Y=0: pieza trasera (con el panel del interruptor)
// y pieza delantera. Cada una se imprime apoyada en la cara de corte, sin soportes.

/* [Qué generar] */
part = "montado";      // "montado", "imprimir", "trasera", "delantera"
show_switch = true;    // dibuja el interruptor (solo de referencia, en "montado")

/* [Manillar y abrazadera] */
bar_d     = 22.2;      // diámetro del manillar en la zona de montaje (mídelo)
ring_wall = 4;         // espesor del aro
ring_w    = 18;        // anchura del aro a lo largo del manillar
split_gap = 0.8;       // hueco entre las dos piezas para que aprieten

/* [Interruptor] */
bush_d  = 6.6;         // agujero del casquillo roscado (1/4"-40 = 6,35 / M6)
panel_t = 3;           // espesor del panel (el casquillo tiene ~9 mm de rosca)
cav_x   = 17;          // hueco interior a lo largo del manillar (cuerpo ~13 mm)
cav_z   = 14;          // hueco interior en altura (cuerpo ~8 mm)
cav_y   = 26;          // profundidad interior (cuerpo + patillas + soldaduras)
wall    = 3;           // paredes de la caja
box_r   = 2.5;         // redondeo de la caja

/* [Cable] */
cable_d = 5;           // agujero de salida del cable (cara delantera)

/* [Tornillos M3] */
screw_d = 3.4;
head_d  = 6.2;         // avellanado para cabeza Allen M3
head_h  = 3;
nut_af  = 5.7;         // tuerca M3 (5,5 entre caras + holgura)
nut_h   = 2.6;

$fn = 64;
eps = 0.01;
big = 200;

R      = bar_d / 2;
Ro     = R + ring_wall;
box_x  = cav_x + 2 * wall;
box_y  = panel_t + cav_y + wall;
up_z   = R + screw_d / 2 + 2.9;        // tornillo superior, entre manillar y caja
cav_z0 = up_z + screw_d / 2 + 2;       // suelo del hueco interior
box_z0 = R + 1;
box_z1 = cav_z0 + cav_z + wall;
sw_z   = cav_z0 + cav_z / 2;           // altura del eje del interruptor
lo_z   = -(Ro + 2.5);                  // tornillo inferior, bajo el manillar

module rbox(p0, p1, r) {
    hull() for (x = [p0[0] + r, p1[0] - r], y = [p0[1] + r, p1[1] - r], z = [p0[2] + r, p1[2] - r])
        translate([x, y, z]) sphere(r = r, $fn = 24);
}

module ring() {
    rotate([0, 90, 0]) cylinder(r = Ro, h = ring_w, center = true);
}

module body() {
    hull() {
        ring();
        rbox([-box_x / 2, -box_y / 2, box_z0], [box_x / 2, box_y / 2, box_z1], box_r);
    }
    hull() {
        intersection() { ring(); translate([-big / 2, -big / 2, -big]) cube(big); }
        rbox([-ring_w / 2, -box_y / 2, lo_z - screw_d / 2 - 2.5], [ring_w / 2, box_y / 2, -R], box_r);
    }
}

// tornillo pasante en Y, cabeza detrás (lado ciclista) y tuerca delante
module screw_y(z) {
    translate([0, 0, z]) rotate([90, 0, 0]) {
        cylinder(d = screw_d, h = big, center = true);
        translate([0, 0, box_y / 2 - head_h]) cylinder(d = head_d, h = head_h + 1);              // cabeza (y<0)
        translate([0, 0, -box_y / 2 - 1]) rotate([0, 0, 30])
            cylinder(d = nut_af / cos(30), h = nut_h + 1, $fn = 6);                              // tuerca (y>0)
    }
}

module mando() {
    difference() {
        body();
        // manillar
        rotate([0, 90, 0]) cylinder(d = bar_d, h = big, center = true);
        // hueco del interruptor
        translate([-cav_x / 2, -box_y / 2 + panel_t, cav_z0]) cube([cav_x, cav_y, cav_z]);
        // casquillo del interruptor (panel trasero, mirando al ciclista)
        translate([0, -box_y / 2 - 1, sw_z]) rotate([-90, 0, 0]) cylinder(d = bush_d, h = panel_t + 2);
        // salida de cable (cara delantera)
        translate([0, box_y / 2 - wall - 1, sw_z]) rotate([-90, 0, 0]) cylinder(d = cable_d, h = wall + 2);
        // tornillos
        screw_y(up_z);
        screw_y(lo_z);
    }
}

module half(side) {   // side = -1 trasera, +1 delantera
    intersection() {
        mando();
        translate([-big / 2, side > 0 ? split_gap / 2 : -big - split_gap / 2, -big / 2]) cube(big);
    }
}

// interruptor de referencia: cuerpo 13 x 8 x 10, casquillo, tuercas, palanca
module switch_ref() {
    translate([0, -box_y / 2, sw_z]) {
        color("red") translate([-6.5, panel_t + 1.5, -4]) cube([13, 10, 8]);
        color("silver") {
            translate([0, -10, 0]) rotate([-90, 0, 0]) cylinder(d = 6.35, h = 10 + panel_t + 1.5);
            translate([0, -2.5, 0]) rotate([-90, 0, 0]) cylinder(d = 9.5, h = 2.5, $fn = 6);
            translate([0, panel_t, 0]) rotate([-90, 0, 0]) cylinder(d = 9.5, h = 1.5, $fn = 6);
            translate([0, -10, 0]) rotate([90, 0, 0]) cylinder(d1 = 3, d2 = 4.5, h = 11);
            for (x = [-4.7, 0, 4.7]) translate([x - 0.6, panel_t + 11.5, -1]) cube([1.2, 5, 2]);
        }
    }
}

if (part == "montado") {
    color("DimGray") half(-1);
    color("SlateGray") half(1);
    if (show_switch) switch_ref();
    %rotate([0, 90, 0]) cylinder(d = bar_d, h = 90, center = true);
} else if (part == "trasera") {
    rotate([-90, 0, 0]) translate([0, split_gap / 2, 0]) half(-1);
} else if (part == "delantera") {
    rotate([90, 0, 0]) translate([0, -split_gap / 2, 0]) half(1);
} else {
    translate([-20, 0, 0]) rotate([-90, 0, 0]) translate([0, split_gap / 2, 0]) half(-1);
    translate([ 20, 0, 0]) rotate([90, 0, 0]) translate([0, -split_gap / 2, 0]) half(1);
}
