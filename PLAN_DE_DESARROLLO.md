# Eclipse Frontier — Plan de desarrollo

Documento de organización para evolucionar el prototipo actual hacia un juego de supervivencia 3D original, inspirado en el ritmo de exploración, recolección, fabricación y noches progresivamente difíciles de los juegos de supervivencia arcade. No copiar mapas, personajes, nombres, arte ni contenido de otros juegos.

## Estado de partida

- Proyecto actual: repositorio `joaquingili46-ctrl/DDDDDDDDDD`.
- Archivo principal actual: `mundo.gd`.
- La última versión publicada del script es V121.
- El agua ya tiene una base funcional de colisión/fondo y un intento de salto para salir. La compilación y el comportamiento final de V121 deben confirmarse dentro de Godot antes de ampliar esa parte.
- El repositorio contiene `assets/models`, pero la raíz visible todavía no contiene un proyecto Godot completo (`project.godot`, escenas y recursos organizados). Este plan no reemplaza el proyecto local del usuario.

## Dirección visual

- Estilo objetivo: low-poly estilizado, colores vivos, siluetas legibles y materiales coherentes.
- Mantener una misma escala, paleta y nivel de detalle entre mundo, personajes, fauna, edificios y objetos.
- Preferir GLB/glTF para importar modelos en Godot 4.
- Antes de incorporar cualquier recurso: comprobar licencia, formato, escala, orientación, materiales, rig/animaciones, número de polígonos y colisiones.
- Guardar una copia de la licencia y la URL de origen de cada recurso externo.
- No sustituir varios grupos de modelos a la vez. Integrar una familia, probarla y recién después seguir.

## Hoja de ruta por etapas

### Etapa 0 — Estabilizar la base
1. Abrir el proyecto local y confirmar que V121 compila sin errores.
2. Probar entrar al agua, permanecer en superficie, sumergirse, tocar el fondo y salir por una orilla.
3. Probar fauna cerca de lagos y verificar que no atraviese el terreno ni quede suspendida.
4. Crear una copia de seguridad de la versión estable antes de cada cambio importante.
5. Registrar errores con número de línea y mensaje exacto.

Criterio para avanzar: no hay errores de análisis y los recorridos básicos por tierra/agua funcionan.

### Etapa 1 — Organización técnica y rendimiento
1. Separar gradualmente el script monolítico en sistemas: jugador, mundo, agua, fauna, enemigos, inventario, fabricación, generación y guardado.
2. Mantener interfaces pequeñas entre sistemas y evitar duplicar lógica.
3. Medir FPS, tiempo de cuadro, cantidad de nodos, cuerpos físicos y memoria antes y después de optimizar.
4. Añadir límites de distancia para IA y efectos; reducir actualizaciones de objetos lejanos.
5. Usar niveles de detalle, instanciación y reutilización de escenas donde corresponda.
6. No eliminar colisiones o sistemas existentes sin una prueba de regresión.

Criterio para avanzar: misma jugabilidad con rendimiento medido y sin regresiones.

### Etapa 2 — Inventario y fabricación
1. Rediseñar la interfaz con cuadrícula clara, selección visible, descripción del objeto y cantidades.
2. Categorías iniciales: recursos, materiales, comida/consumibles, objetos fabricables y equipo.
3. Añadir arrastrar/soltar, dividir pilas, mover objetos, descartar con confirmación y accesos rápidos.
4. Mostrar recetas, materiales requeridos y estaciones necesarias.
5. Crear escenas 3D para estaciones y objetos de fabricación: mesa de trabajo, yunque, horno, cofres, mesas, estanterías y elementos decorativos.
6. Mantener los datos de objetos separados de la interfaz para facilitar ampliar contenido.

Criterio para avanzar: recoger, apilar, mover, fabricar, guardar y recuperar objetos sin perder cantidades.

### Etapa 3 — Ciclo de día y noche
1. Mostrar número de día/noche en el HUD y un reloj legible.
2. Definir duración configurable de día y noche.
3. Aumentar dificultad por noche de forma gradual: cantidad, resistencia, velocidad y composición de grupos, con límites para no saturar el juego.
4. Dar avisos antes del anochecer y al amanecer.
5. Guardar el progreso de la noche y el estado del mundo.
6. Añadir pruebas para evitar que los enemigos se generen dentro de casas, paredes, agua profunda o cerca del jugador.

Criterio para avanzar: cada noche es más desafiante, pero justa y predecible.

### Etapa 4 — Enemigos nocturnos y castillo
1. Definir familias de criaturas con roles diferentes: explorador rápido, criatura resistente, criatura a distancia dentro de la ficción y guardián de zona.
2. Crear estados de IA: patrullar, investigar, perseguir, atacar, recibir impacto, retirarse y desaparecer al morir.
3. Añadir señales visuales y sonoras para que el jugador entienda cuándo una criatura detectó su presencia.
4. Separar enemigos comunes de guardianes del castillo.
5. Construir el encuentro del salón del trono: guardián inicialmente quieto, activación al entrar y arena con límites claros.
6. Añadir límites de aparición y pausas de IA para enemigos lejanos.

Criterio para avanzar: enemigos visibles, animados, legibles y con comportamiento estable.

### Etapa 5 — Aldeas, casas y castillo
1. Probar primero una casa modular pequeña.
2. Crear variaciones de casas mediante piezas combinables, no copias idénticas.
3. Generar aldeas con separación, caminos, puntos de interés y reglas para no superponer edificios.
4. Construir el castillo con muralla exterior, portón, patio, torreón principal y salón del trono.
5. Revisar interiores, puertas, escaleras, navegación y colisiones.
6. Reemplazar gradualmente las construcciones geométricas temporales por modelos compatibles.

Criterio para avanzar: el jugador puede entrar, recorrer y salir de cada estructura sin atravesar paredes ni quedar atrapado.

### Etapa 6 — Personaje, fauna y objetos 3D
1. Elegir un modelo humanoide estilizado con rig y animaciones compatibles.
2. Revisar escala, pivote, orientación y animaciones de reposo, caminar, correr y acciones generales.
3. Reemplazar un animal cada vez, verificando locomoción, colisiones y navegación.
4. Reemplazar estaciones de fabricación y objetos del mundo por modelos con colisiones sencillas.
5. Mantener modelos de baja complejidad para objetos repetidos y reservar detalle para elementos cercanos/importantes.

Criterio para avanzar: cada modelo importado funciona en una escena de prueba antes de integrarse al mundo.

### Etapa 7 — Agua y entorno
1. Conservar la geometría y colisión que ya dieron resultado.
2. Mejorar la apariencia con shader: variación de color, reflejos controlados, ondas suaves, transparencia moderada y espuma en orillas.
3. No aumentar subdivisiones indiscriminadamente: medir el coste de cada efecto.
4. Separar visualmente lago, río y océano sin duplicar innecesariamente la física.
5. Añadir vegetación, rocas, senderos y cambios de terreno con distribución controlada.

Criterio para avanzar: aspecto más natural sin alterar la física que ya funciona.

### Etapa 8 — Guardado, sonido y presentación
1. Guardar inventario, posición, día/noche, construcciones y progreso.
2. Añadir música/ambiente y efectos de interfaz.
3. Preparar menú principal, pausa, opciones gráficas y controles.
4. Probar distintas resoluciones y rendimiento en equipos modestos.
5. Preparar capturas, tráiler y página de Steam solo cuando exista una versión estable.

## Bibliotecas de recursos preseleccionadas

Estas son fuentes para revisar, no una orden de importar todo. Cada archivo concreto debe inspeccionarse antes de integrarlo.

- Quaternius Medieval Village MegaKit: https://quaternius.com/packs/medievalvillagemegakit.html — piezas modulares de casas, paredes, techos, escaleras y puertas; glTF; CC0.
- Quaternius Medieval Village Pack: https://quaternius.com/packs/medievalvillage.html — edificios y elementos medievales; CC0.
- Quaternius Universal Base Characters: https://quaternius.com/packs/universalbasecharacters — personajes humanoides riggeados; glTF; CC0.
- Quaternius Ultimate Animated Animal Pack: https://quaternius.com/packs/ultimateanimatedanimals.html — fauna con animaciones; glTF; CC0.
- Quaternius Ultimate Stylized Nature Pack: https://quaternius.com/packs/ultimatestylizednature.html — vegetación y elementos naturales; glTF; CC0.
- Kenney Survival Kit: https://kenney-assets.itch.io/survival-kit — objetos de supervivencia y fabricación; glTF; CC0.
- Kenney UI Pack: https://kenney-assets.itch.io/ui-pack — elementos visuales de interfaz; CC0.
- ambientCG: https://ambientcg.com/ — materiales y texturas CC0.
- Godot Shaders, Water Shader 3D: https://godotshaders.com/shader/water-shader-3d-godot-4-3/ — referencia para efectos visuales de agua; adaptar y medir antes de usar.

## Orden de trabajo recomendado al retomar

1. Confirmar compilación y pruebas de agua de V121.
2. Crear una escena de prueba para importar una casa modular y verificar escala/materiales/colisión.
3. Elegir una familia visual única para edificios y naturaleza.
4. Rediseñar el inventario antes de agregar decenas de recetas.
5. Implementar contador de noche y escalado de dificultad con parámetros fáciles de ajustar.
6. Trabajar enemigos y castillo.
7. Optimizar con mediciones, no a ciegas.

## Regla de seguridad del proyecto

Trabajar en una rama separada para cambios grandes, conservar una versión estable y no afirmar que algo fue probado en ejecución si solo se revisó el código. La validación final de cada cambio debe hacerse en el proyecto Godot local.
