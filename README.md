# Soporte de intermitentes traseros – Fiido T2

Pieza impresa en 3D que se fija con los **dos tornillos M4 (80 mm entre centros)** de la
luz de freno y sostiene un intermitente a cada lado.

![vista](img/vista.png)

## v2 – según croquis (recomendada)

![vista v2](img/vista_v2.png)

- `soporte_intermitentes_v2.scad` (modelo)
- `soporte_intermitentes_v2.stl` – bisagras con **pasador impreso** (sin montaje)
- `soporte_intermitentes_v2_M3.stl` – bisagras con **agujero pasante de 3,2 mm** para un
  tornillo M3 como eje (tornillo M3 × 30 mm + tuerca autoblocante). Se genera con
  `pin_mode = "screw"`.
- `soporte_intermitentes_v2_varilla2.stl` – bisagras con **agujero pasante de 2,2 mm** para
  una varilla metálica de 2 mm como eje (`pin_mode = "screw"`, `screw_pin_d = 2.2`).
- `soporte_intermitentes_v2_sin_bisagra.stl` – **sin bisagra**, una sola pieza rígida, con los
  nervios de 23,5 mm, que pasan junto a los agujeros de los tornillos. Más corta: **130 mm** (agujeros a 25 mm del borde), 106 mm libres
  entre bloques. Se genera con `-D hinge=false -D total_len=130`.

  ![sin bisagra](img/vista_sin_bisagra.png)
- Barra de 6 mm con 2 agujeros M4 a 80 mm; bloques de 12 mm en cada extremo que
  sobresalen 18 mm (alto total 24 mm); agujero cilíndrico de Ø10 mm a lo largo de cada
  bloque, centrado a 9 mm de la cara libre del bloque.
- Nervios diagonales (3,5 mm) a ambos lados de cada bloque que bajan hasta la bisagra, dejando 21 mm libres en el
  centro para la tuerca M10 del intermitente.
- Largo total 160 mm, ancho constante 28 mm.
- Puente pasacables en arco en el centro (hueco 14 mm de ancho × 12 mm de alto, 20 mm de
  largo, arco de 4 mm con acuerdos redondeados de 3 mm a la barra), orientado en
  el mismo eje que los agujeros de los intermitentes para recoger sus cables.
- **Bisagra abatible impresa** (print-in-place, todo plástico, sin montaje) entre la base y
  cada bloque, a 50,5 mm del centro. Eje en el ancho de la barra: en la bici el intermitente
  se abate hacia delante/atrás ante un golpe en vez de partirse.
  - Nudillo central: parte fija. Nudillos de los bordes + pasador de 4,5 mm: parte móvil,
    unidos directamente a los nervios del bloque.
  - Un resalte en cada cara del nudillo central encaja en una muesca de los nudillos de los
    bordes. Los brazos laterales (nudillo + nervio) están separados del centro por una
    ranura y flexan 0,45 mm para que el resalte salte con un golpe.
  - Giro libre comprobado: ~110° hacia el lado de los bloques y ~45° hacia la cara plana.
  - Después de imprimir, mueve cada bisagra con la mano hasta que gire suave.

  ![bisagra](img/detalle_bisagra.png) ![abatido](img/abatido.png)
- Muesca en U para cable (6 mm de ancho, 5 mm de fondo, aristas redondeadas R1,5 para no
  dañar el cable) en el borde de la barra, a 25 mm del agujero M4 hacia el puente, justo
  donde sale el cable de la luz (`notch_x`, `notch_side`, `notch_depth`).
- Agujeros de 5,2 mm para los tornillos de la luz, con un rebaje en la cara de los bloques
  (lado del chasis). El fondo es plano, de Ø10 mm, y deja 2,6 mm de grosor; la pared sube en
  cuesta a 45° hasta la superficie, sin escalón a 90° (`m4_spot_d`, `m4_spot_t`,
  `m4_spot_angle`, `m4_spot_side`).

  ![rebaje](img/detalle_rebaje_M4.png)

  ![muesca](img/detalle_muesca.png) ![bisagra M3](img/detalle_bisagra_M3.png)
- Contorno suavizado (`soft_edges = true`, `soft_r = 4`): todas las aristas exteriores de la
  barra, los extremos y los bloques llevan redondeo R4, para que lo que sobresale de la luz
  de freno no quede tan cuadrado. La cara de apoyo del intermitente y la cara plana siguen planas.
- Agujeros M4 pasantes simples (rebaje hexagonal opcional con `m4_recess = true`).
- Imprimir con la barra plana sobre la cama y los bloques hacia arriba. El agujero de Ø10 es horizontal:
  imprime bien como puente; si se descuelga un poco, repásalo con una broca de 10.

## v1 – primer diseño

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

## Montaje de comprobación con la luz de freno

`montaje_luz.scad`: la versión sin bisagra (130 mm) con la luz de freno atornillada contra la
**cara plana** (opción elegida); bloques, nervios y puente miran hacia la bici. Sin choques
con la luz. El contorno de la luz está sacado de la foto trasera y escalado a 110 mm de ancho
(sale ~34 mm de alto); el fondo (~30 mm) es aproximado.

![planta](img/montaje_luz_planta.png)
![3D](img/montaje_luz_3d.png)

## Mando de intermitentes para el manillar (`interruptor_manillar.scad`)

Caja con abrazadera al manillar para un interruptor de palanca miniatura **ON-OFF-ON**
(3 patillas, casquillo roscado 1/4"-40 o M6). La palanca mira hacia el ciclista y se
mueve a lo largo del manillar: izquierda, centro (apagado) y derecha.

![lado ciclista](img/interruptor_ciclista.png) ![lado delantero](img/interruptor_delante.png)

- Dos piezas partidas por un plano vertical que pasa por el eje del manillar:
  - `interruptor_trasera.stl`: lleva el panel con el agujero de 6,6 mm del interruptor.
  - `interruptor_delantera.stl`: lleva la salida del cable (Ø5 mm, `cable_d`).
- Se unen con **2 tornillos M3 × 30 mm**, uno por encima del manillar (bajo la caja) y
  otro por debajo. La cabeza va avellanada en la pieza trasera y la tuerca encastrada en la
  delantera. Hay 0,8 mm de hueco entre las piezas para que aprieten el manillar.
- Hueco interior de 17 × 14 × 26 mm para el cuerpo (~13 × 8 × 10 mm), las patillas y las soldaduras.
- Manillar de 22,2 mm por defecto (`bar_d`). **Mídelo** en el sitio donde lo vayas a poner.
- Cada pieza se imprime apoyada en su cara de corte, sin soportes.

![para imprimir](img/interruptor_imprimir.png)

Montaje: suelda los 3 cables, pasa el cable por el agujero delantero y mete el interruptor
desde dentro por el panel trasero. Pon la tuerca interior y la exterior y gíralo para que la
palanca se mueva a lo largo del manillar. Por último, cierra las dos piezas sobre el manillar
con los tornillos. Si la arandela tiene una pestaña, dóblala o córtala.

### Mando v2: corte horizontal, insertos de latón y forma redondeada (`interruptor_manillar_v2.scad`)

Hay dos versiones, que se eligen con el parámetro `version`:

| Versión A: palanca hacia arriba | Versión B: palanca hacia abajo (reflejo) |
|---|---|
| ![A](img/interruptor_v2A_perfil.png) | ![B](img/interruptor_v2B_perfil.png) |
| ![A ciclista](img/interruptor_v2A_ciclista.png) | ![B ciclista](img/interruptor_v2B_ciclista.png) |

Archivos para imprimir:
- Versión A: `interruptor_v2A_superior.stl` + `interruptor_v2A_inferior.stl`
- Versión B: `interruptor_v2B_superior.stl` + `interruptor_v2B_inferior.stl`

- Se parte **en horizontal**, por el eje del manillar.
- Lleva **2 tornillos M3 × 12** verticales, uno delante y otro detrás del manillar. Entran por
  abajo (las cabezas quedan ocultas) y roscan en **insertos de latón termofijados** puestos en
  la pieza superior. El agujero del inserto es de Ø4,0 × 6 mm (`insert_d`, `insert_h`):
  ajústalo al diámetro que recomiende el fabricante de los tuyos.
- La palanca está **inclinada 15° hacia el ciclista** (`tilt`, con el panel a `pan_z` = 14) y se
  mueve a lo largo del manillar. En la versión A está arriba; en la B, abajo, como un reflejo.
  Es el punto que ocupa menos sin que la palanca, la tuerca ni la arandela rocen con la pieza:
  no sobresale del aro del manillar ni por arriba ni por abajo, y mide unos 52 mm de delante
  atrás en la A y 54 mm en la B. Con 25° serían 55 y 57 mm, y asoma ~1,8 mm.
- La forma es compacta. El hueco está ajustado a un interruptor miniatura típico
  (cuerpo 13 × 8 × 10 mm): 15 × 11 mm de sección, con paredes de 2,2 mm. La cápsula se acerca
  al manillar todo lo que permiten 2 mm de pared (`bar_clear`). Las orejetas de los tornillos
  son elipsoides, así que la parte trasera de abajo y el frente quedan redondeados, sin pico.
- El hueco sigue el eje inclinado y está abierto hacia el corte. El interruptor entra
  deslizándolo a lo largo de su eje.
- Salida del cable: en la versión A, por abajo. En la B, por el lateral (`cable_side` = +1/−1).
- Las dos piezas se imprimen apoyadas en la cara de corte. El panel inclinado queda en
  voladizo a 15°, así que no necesita soportes.

![A imprimir](img/interruptor_v2A_imprimir.png)

### Mando sobre la abrazadera del retrovisor (`interruptor_retrovisor.scad`)

Usa **los dos tornillos** de la abrazadera del retrovisor. La pieza abraza la cara visible de la abrazadera; los tornillos la atraviesan y sus cabezas quedan hundidas 3 mm. Después baja por esa cara y, **por debajo de la abrazadera**, envuelve el interruptor:

- El cuerpo del interruptor queda escondido debajo de la abrazadera, en su mismo plano.
- Solo asoman la tuerca y la palanca, hacia el ciclista e inclinada 15° hacia abajo (`tilt`).
- El frontal queda a ras de la cara de la pieza.
- El rebaje que abraza la abrazadera queda abierto por arriba: no hay borde que choque con la curva donde la abrazadera pasa al cilindro del espejo.

Es simétrica, así que vale para los dos lados del manillar.

![Perfil, como el croquis](img/retrovisor_perfil.png)
![Vista 3D](img/retrovisor_3d.png)
![Desde el ciclista](img/retrovisor_ciclista.png)

- `interruptor_retrovisor.stl`: la pieza, ya orientada para imprimir.
- `interruptor_retrovisor_tapon.stl`: tapón trasero. Es el final redondeado de la propia cápsula, cortado con un plano a 4 mm del final: por fuera sigue la forma de la pieza y solo se ve una línea de unión.
  - Por dentro lleva un labio de 3 mm que entra en el hueco y lo centra. Se sujeta a presión y con la silicona.
  - Salida de cable de Ø5. La holgura del labio se ajusta con `plug_tol`.
  - Se imprime de pie sobre el final redondeado, con el labio hacia arriba.

![Tapón integrado en la cápsula](img/retrovisor_tapon.png)

Vista explotada (se genera con `part="explotada"`):

![Vista explotada](img/retrovisor_explotada.png)
![Vista explotada, de lado](img/retrovisor_explotada_lateral.png)
- Montaje:
  1. Quita la tuerca interior del interruptor (la que queda entre el cuerpo y el panel): no cabe en el hueco y no hace falta. Mete el interruptor por detrás hasta que el cuerpo apoye en el panel y apriétalo con la tuerca exterior.
     El hueco mide 14 × 9 mm: deja 0,5 mm de holgura por lado a un cuerpo de 13 × 8 mm.
  2. Pasa el cable por el tapón **antes de soldar**. Suelda, rellena con silicona y encaja el tapón.
  3. Monta la pieza con los tornillos **unos 6,5 mm más largos** que los originales (M5 según las fotos; comprueba la métrica).
- Impresión: de lado, con el perfil apoyado en la cama.
  - Las capas siguen la forma de gancho, que es como más resiste.
  - El hueco del interruptor solo necesita un puente corto de 11 mm.
  - Los cantos son redondeados, así que conviene un brim.

![Orientación de impresión](img/retrovisor_imprimir.png)

Plano de toda la pieza con cotas ([SVG](planos/pieza_retrovisor.svg)):

![Plano de la pieza](planos/pieza_retrovisor.png)

Plano del hueco del interruptor y del tapón ([SVG](planos/hueco_interruptor_retrovisor.svg)):

![Plano del hueco](planos/hueco_interruptor_retrovisor.png)

**Medidas de la abrazadera.** La distancia entre tornillos está medida; el resto sale de las fotos con regla ([1](img/medidas_abrazadera_1.png), [2](img/medidas_abrazadera_2.png)):

| Parámetro | Valor | Qué es |
|---|---|---|
| `scr_sp` | **32** (medido) | distancia entre los centros de los dos tornillos (A) |
| `ear_bot` | 5 | del centro del tornillo de abajo al borde de abajo de la abrazadera (B): la cápsula va justo debajo |
| `bar_y` | −16 | grosor desde el apoyo de las cabezas hasta la cara de unión, donde está el eje del manillar (C) |
| `cl_w` | 17 | ancho de la abrazadera a lo largo del manillar (probado: con 19 el hueco quedaba 2 mm ancho); la pieza mide 22 de ancho |
| `ring_r` | 19,7 | radio exterior del aro |
| `boss_d`, `boss_z1` | 13 / 35,5 | cilindro del espejo: diámetro y hasta dónde sube |
| `scr_d` | 6,5 | agujero de paso (M5 con holgura) |
| `tilt` | −15 | inclinación de la palanca (0 = horizontal) |
