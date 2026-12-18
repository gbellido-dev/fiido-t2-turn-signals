# Soporte de intermitentes traseros – Fiido T2

Pieza impresa en 3D que se fija con los **dos tornillos M4 (80 mm entre centros)** de la
luz de freno y sostiene un intermitente a cada lado.

![vista](img/vista.png)

- `soporte_intermitentes.scad` – modelo paramétrico (OpenSCAD, usa el Customizer).
- `soporte_intermitentes.stl` – listo para imprimir con los valores por defecto.

## Montaje
1. Quita los dos tornillos M4 de la luz de freno.
2. Coloca la placa entre la pestaña verde y la luz (o detrás de la pestaña) con las orejas
   hacia atrás. Necesitarás tornillos M4 **~6 mm más largos** (`plate_t`).
3. Pasa el espárrago de cada intermitente por su oreja (cuerpo hacia fuera) y aprieta la
   tuerca por dentro. Los cables salen por el propio espárrago.

## Parámetros a comprobar antes de imprimir
| Parámetro | Defecto | Qué es |
|---|---|---|
| `screw_spacing` | 80 | distancia entre tornillos de la luz |
| `stem_d` | 8.4 | espárrago del intermitente (M8 → 8.4, M10 → 10.5) |
| `signal_x` | 85 | distancia del centro a cada oreja; los brazos deben pasar por detrás de los tubos del portabultos |
| `arm_drop` | 0 | baja/sube los brazos si chocan con algo |
| `plate_t` | 6 | grosor de la placa |

## Impresión
PETG o ASA (exterior, sol y vibración), placa plana sobre la cama, sin soportes,
4 perímetros, 40 % de relleno.
