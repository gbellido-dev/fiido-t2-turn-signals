// Soporte de intermitentes traseros para Fiido T2
// Se fija con los dos tornillos M4 (80 mm entre centros) de la luz de freno
// y sostiene un intermitente a cada lado.
//
// Orientación del modelo = orientación de impresión:
//   X = lateral de la bici (izquierda/derecha)
//   Y = vertical de la bici (arriba/abajo)
//   Z = grosor, eje adelante/atrás de la bici (la cara Z=0 va sobre la cama)
// Las orejas de los intermitentes salen hacia +Z.
//
// Todas las medidas en mm. Mide tu bici y ajusta los parámetros.

/* [Tornillos de la luz de freno] */
screw_spacing = 80;     // distancia entre centros de los tornillos M4
screw_d       = 4.4;    // agujero pasante M4 (holgura)
nut_trap      = false;  // alojamiento hexagonal para tuerca M4 en la cara trasera
nut_af        = 7.2;    // M4: 7 mm entre caras + holgura
nut_depth     = 3.2;

/* [Placa central] */
plate_t     = 6;        // grosor de la placa (lo que añades a la longitud de tornillo)
plate_h     = 24;       // alto de la placa central
plate_w     = screw_spacing + 18;
cable_slot  = true;     // ventana central para el cable de la luz
cable_slot_w = 34;
cable_slot_h = 10;

/* [Brazos] */
signal_x  = 85;         // distancia del centro de la bici a cada oreja (cara exterior)
arm_h     = 16;         // alto del brazo
arm_drop  = 0;          // desplaza los brazos hacia abajo (+) o arriba (-) respecto a la placa
rib_h     = 10;         // nervio de refuerzo a lo largo del borde superior del brazo (0 = sin nervio)
rib_t     = 4;

/* [Orejas de los intermitentes] */
stem_d    = 8.4;        // espárrago del intermitente: M8 -> 8.4, M10 -> 10.5
ear_t     = 5;          // grosor de la oreja (lo que aprieta la tuerca)
ear_size  = 26;         // alto (Y) y salida (Z) de la oreja
nut_clear = 16;         // diámetro libre para la tuerca/arandela del intermitente (M8: 13 mm e/c)

$fn = 64;
eps = 0.01;

module teardrop_x(d, len) {
    // agujero en X imprimible sin soportes (punta hacia +Z, lado del techo)
    rotate([0, 90, 0]) cylinder(d = d, h = len, center = true);
    rotate([45, 0, 0]) translate([-len / 2, 0, 0]) cube([len, d / 2, d / 2]);
}

module ear(side) {
    // side = -1 izquierda, +1 derecha
    x_out = side * signal_x;
    x_in  = x_out - side * ear_t;
    yc    = -arm_drop;
    hole_z = plate_t + (ear_size - plate_t) / 2 + 1;
    difference() {
        union() {
            // pared de la oreja
            translate([min(x_out, x_in), yc - ear_size / 2, 0])
                cube([ear_t, ear_size, plate_t + ear_size - plate_t]);
            // escuadras de refuerzo (arriba y abajo, hacia dentro)
            for (s = [-1, 1])
                hull() {
                    translate([min(x_out, x_in), yc + s * (ear_size / 2 - 2) - 2, 0])
                        cube([ear_t, 4, ear_size]);
                    translate([x_in - side * 14 - (side > 0 ? 0 : -eps), yc + s * (ear_size / 2 - 2) - 2, 0])
                        cube([eps, 4, plate_t]);
                }
        }
        // agujero del espárrago (en X)
        translate([x_out - side * ear_t / 2, yc, hole_z])
            teardrop_x(stem_d, ear_t + 2);
    }
}

module arm(side) {
    x0 = side * (plate_w / 2 - 6);
    x1 = side * signal_x;
    yc = -arm_drop;
    hull() {
        translate([min(x0, x1), yc - arm_h / 2, 0]) cube([abs(x1 - x0), arm_h, plate_t]);
    }
    // nervio superior, se detiene antes de la tuerca del intermitente
    if (rib_h > 0) {
        xr1 = side * (signal_x - ear_t - nut_clear / 2 - 4);
        xr0 = side * (plate_w / 2 - 12);
        translate([min(xr0, xr1), yc + arm_h / 2 - rib_t, 0])
            cube([abs(xr1 - xr0), rib_t, plate_t + rib_h]);
    }
    // transición suave placa -> brazo
    hull() {
        translate([side > 0 ? plate_w / 2 - 14 : -plate_w / 2, -plate_h / 2, 0]) cube([14, plate_h, plate_t]);
        translate([side > 0 ? plate_w / 2 + 10 : -plate_w / 2 - 10 - eps, yc - arm_h / 2, 0]) cube([eps, arm_h, plate_t]);
    }
}

module bracket() {
    difference() {
        union() {
            // placa central con esquinas redondeadas
            hull() for (sx = [-1, 1], sy = [-1, 1])
                translate([sx * (plate_w / 2 - 4), sy * (plate_h / 2 - 4), 0])
                    cylinder(r = 4, h = plate_t);
            for (s = [-1, 1]) { arm(s); ear(s); }
        }
        // agujeros M4
        for (s = [-1, 1]) {
            translate([s * screw_spacing / 2, 0, -1]) cylinder(d = screw_d, h = plate_t + 2);
            if (nut_trap)
                translate([s * screw_spacing / 2, 0, -eps])
                    cylinder(d = nut_af / cos(30), h = nut_depth, $fn = 6);
        }
        // ventana para cable
        if (cable_slot)
            hull() for (s = [-1, 1])
                translate([s * (cable_slot_w - cable_slot_h) / 2, 0, -1])
                    cylinder(d = cable_slot_h, h = plate_t + 2);
    }
}

bracket();
