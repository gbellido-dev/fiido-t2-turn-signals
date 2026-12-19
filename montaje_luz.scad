// Montaje de comprobación: soporte (versión sin bisagra, 140 mm) + luz de freno
// El contorno de la luz está sacado de la foto trasera y escalado a 110 mm de ancho.
// Opción 1: la luz se atornilla contra la cara PLANA de la pieza; los bloques, los nervios y el
// puente miran hacia la bici (hacia la pestaña verde del portabultos).
include <soporte_intermitentes_v2.scad>
// versión sin bisagra de 140 mm (sobrescribe los valores del archivo incluido)
hinge = false;
total_len = 140;

light_depth = 30;   // fondo aproximado de la luz (foto lateral)

module light_outline() {
    polygon([[-55.0, 9.29], [-52.31, 11.89], [-34.98, 14.1], [-34.02, 16.5], [35.27, 16.99], [36.23, 15.35], [50.67, 13.43], [55.0, 10.92], [53.56, 5.92], [47.78, -5.15], [42.01, -12.85], [-26.32, -16.99], [-46.53, -11.4], [-53.27, -0.82]]);
}


// luz: ancho en X, alto en Y, fondo en Z (hacia abajo, desde la cara plana)
color([0.85, 0.05, 0.05, 0.75])
    translate([0, 0, -light_depth]) linear_extrude(height = light_depth) light_outline();
