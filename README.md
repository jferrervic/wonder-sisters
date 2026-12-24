# Wonder Sisters: Pequeños grandes problemas

Videojuego de plataformas 2D desarrollado en **Godot 4.7** como Trabajo Final de Grado (TFG) de la **Universitat Oberta de Catalunya (UOC)**.

Laia y Enara son dos hermanas que tienen que superar juntas los "pequeños grandes problemas" de su día a día. Cada hermana tiene habilidades distintas y solo cooperando pueden llegar al final de los niveles.

## Estado del proyecto

**Versión final (v1.0).** Juego completo, entregado como TFG.

Incluye:
- Cinco niveles divididos en catorce subniveles:
  - **Nivel 1, La mañana en casa:** dormitorio, desayuno congelado y lavado bucal.
  - **Nivel 2, El colegio:** camino al cole, colegio y vuelta a casa.
  - **Nivel 3, La siesta:** valle de los sueños, cielo de algodón y regreso a casa.
  - **Nivel 4:** parqueliseo (una arena con oleadas de enemigos), el atajo del dragón y volando hacia la tormenta (a lomos del dragón).
  - **Nivel 5:** patas arriba y batalla final contra el padre.
- Control de las dos hermanas y cambio entre ellas.
- Laia: Salta más alto y puede agarrar las cajas para empujarlas o tirar de ellas.
- Enara: Corre más rápido y puede hacerse bola para pasar por huecos pequeños.
- Enemigos que patrullan, vuelan y saltan, con variantes en cada nivel, y un jefe final.
- Cajas, botones, cadenas, plataformas móviles, borradores, baba, pinchos y teletransportador.
- Vidas con corazones, pociones y objetos que hay que recoger para abrir la salida.
- Ayudas en pantalla y flechas que indican qué hacer en los momentos clave.
- Música y efectos de sonido.
- Opciones: dificultad (normal con 3 corazones o fácil con 5) e interfaz visible u oculta.
- Viñetas entre niveles, selección de niveles, menú de pausa y créditos.

## Controles

| Acción | Teclado / ratón | Hermana |
|---|---|---|
| Moverse | A / D o flechas izquierda / derecha | Ambas |
| Saltar | Espacio, W o flecha arriba | Ambas |
| Agarrar y arrastrar | E (junto a una caja) | Laia |
| Hacerse bola | S o flecha abajo | Enara |
| Cambiar de hermana | Q | Ambas |
| Volar con el dragón (nivel 4.3) | W / A / S / D o flechas | - |
| Disparar (nivel 4.3) | Espacio | - |
| Pausa | Esc | - |
| Pasar viñeta | Enter, Espacio o clic izquierdo | - |
| Saltar las viñetas | Esc | - |

## Cómo jugar

**Opción 1: Ejecutable (Windows 64 bits)**
Descarga el `.zip` de la última versión desde el apartado **Releases** de este repositorio, descomprímelo y abre `WonderSisters.exe`.

**Opción 2: Desde Godot**
1. Instala [Godot 4.7](https://godotengine.org/download).
2. Clona o descarga este repositorio.
3. En Godot, pulsa **Importar** y selecciona el archivo `project.godot`.
4. Pulsa **Play** o **F5** para jugar.

## Herramientas

- Motor: Godot 4.7 (GDScript)
- Control de versiones: Git y GitHub
- Música: generada con [Suno](https://suno.com)
- Arte (personajes, fondos y viñetas): generado con ChatGPT (OpenAI)

## Autor

**Jesús Ferrer Vicente** ([@jferrervic](https://github.com/jferrervic))
Grado en Ingeniería Informática, Universitat Oberta de Catalunya

## Recursos de terceros

- **Godot Engine:** licencia MIT. https://godotengine.org/license
- **Arte:** generado con ChatGPT (OpenAI). Su uso sigue los términos de OpenAI.
- **Fuentes:**
  - Luckiest Guy: Apache License 2.0.
  - Pixelify Sans: SIL Open Font License 1.1.

  Los textos de las licencias están en `assets/fuentes/` (`LICENSE.txt` para Luckiest Guy y `OFL.txt` para Pixelify Sans).

## Licencia

Este proyecto está bajo la licencia **Creative Commons Reconocimiento-NoComercial-SinObraDerivada 4.0 Internacional (CC BY-NC-ND 4.0)**.

Puedes ver y compartir el proyecto citando al autor, pero no puedes usarlo con fines comerciales ni distribuir versiones modificadas. Más información en el archivo [LICENSE](LICENSE.md) o en https://creativecommons.org/licenses/by-nc-nd/4.0/deed.es

Los recursos de terceros de la sección anterior no entran en esta licencia y mantienen la suya.