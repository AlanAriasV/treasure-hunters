<p align="center">
  <img src="assets/icons/app_icon.png" alt="Treasure Hunters Icon" width="96" height="96" />
</p>

<h1 align="center">Treasure Hunters</h1>

<p align="center">
  Juego de plataformas 2D pixel-art de piratas desarrollado con <strong>Flutter</strong> y <strong>Flame</strong>.
</p>

---

## Descripción

**Treasure Hunters** es un plataformas 2D de acción y aventura con estética pixel-art en el que controlas a **Captain Clown Nose** a través de islas tropicales llenas de enemigos, trampas, tesoros ocultos y cofres piratas.

El proyecto combina el motor de videojuegos **Flame** (junto con mapas de **Tiled**) con una arquitectura moderna en **Flutter**, manejo de estado reactivo con **Riverpod 3**, navegación con **GoRouter** y persistencia local con **Hive CE**.

---

## Características principales

- **Combate y movilidad ágil**:
  - Movimiento fluido, **salto doble** y descenso rápido a través de plataformas de palmeras.
  - **Combos con espada**: combo de 3 golpes en tierra y 2 golpes en el aire.
  - **Espada arrojadiza y trampolín**: lanza tu espada contra enemigos o clávala en muros sólidos para rebotar sobre ella y alcanzar zonas elevadas.
- **Niveles hechos con Tiled (`.tmx`)**:
  - **Nivel 1 — Cannon Cliffs** (`level-1.tmx`, fortaleza costera multi-piso) y **Nivel 2 — Smugglers' Grotto** (`level-2.tmx`, cueva subterránea con techo sólido y fondo de roca oscura).
  - Terrenos, palmeras animadas como plataformas unidireccionales, agua animada, lagos subterráneos y zonas secretas.
- **Enemigos y trampas**:
  - **Enemigos**: *Crabby*, *Fierce Tooth* y *Pink Star*, cada uno con sus propios patrones de patrulla, detección y ataque.
  - **Trampas**: cañones con balas, almejas lanza-perlas, pinchos y tótems disparadores.
- **Tesoros, destructibles e inventario**:
  - Cajas y barriles destructibles en tres tiers (*Iron*, *Gold* y *Ruby*) con recompensas aleatorias.
  - Monedas de plata/oro, diamantes, **3 calaveras doradas coleccionables por nivel**, llaves de cofre y pociones de curación y velocidad.
  - Sistema de inventario rápido (`Tab`) para usar pociones en medio de la partida.
- **Interfaz pixel-art, audio y progreso guardado**:
  - Pantalla principal animada, selector de niveles con progreso por nivel, guía visual de controles, menú de pausa y pantalla de nivel completado.
  - Música de fondo (BGM) y efectos de sonido (SFX) con controles de volumen independientes.
  - Guardado local automático del botín, calaveras desbloqueadas y ajustes de audio con **Hive CE**.

---

## Controles

| Acción | Tecla / Ratón |
| --- | --- |
| Moverse izquierda / derecha | `A` / `D` |
| Saltar / Doble salto | `Space` |
| Bajar de plataforma (palmera) | `S` |
| Interactuar (abrir cofre / recoger espada) | `E` |
| Atacar con espada (combo) | `Clic izquierdo` |
| Lanzar espada | `Clic derecho` |
| Abrir inventario y pociones | `Tab` |
| Pausa / Ajustes | `Esc` |

---

## Tecnologías utilizadas

- **Motor y framework**: [Flutter](https://flutter.dev/) + [Flame](https://flame-engine.org/) (`flame`, `flame_tiled`, `flame_audio`, `flame_riverpod`)
- **Estado y generación de código**: `hooks_riverpod` + `riverpod_generator`, `freezed`, `flutter_gen_runner`, `build_runner`
- **Navegación**: `go_router` + `go_router_builder`
- **Persistencia local**: `hive_ce` + `hive_ce_flutter`
- **Ventana de escritorio y logs**: `window_manager`, `talker_flutter`, `talker_riverpod_logger`
- **Mapas**: [Tiled Map Editor](https://www.mapeditor.org/) (`.tmx`)

---

## Requisitos previos

Antes de ejecutar el proyecto, asegúrate de tener instalado lo siguiente:

1. **Git**: para clonar el repositorio.
2. **Flutter SDK** (`>= 3.47`, incluye **Dart SDK `^3.13.7`**):
   - Descarga e instalación oficial: https://docs.flutter.dev/get-started/install
3. **Herramientas de compilación para Windows** *(plataforma principal)*:
   - **Visual Studio 2022** (Community o superior) con la carga de trabajo **"Desarrollo para el escritorio con C++"** (*Desktop development with C++*), asegurándote de incluir **MSVC**, **CMake** y el **Windows 10/11 SDK**.
4. *(Opcional)* **Tiled Map Editor**: solo si deseas abrir o modificar los archivos de niveles en `assets/tiled/`.

Puedes comprobar que todo está correctamente configurado ejecutando:

```bash
flutter doctor
```

---

## Instalación y ejecución

1. **Clonar el repositorio**:

```bash
git clone https://github.com/AlanAriasV/treasure-hunters.git
cd treasure_hunters
```

2. **Instalar dependencias**:

```bash
flutter pub get
```

3. **Generar archivos de código** *(Riverpod, Freezed, GoRouter, Hive CE y FlutterGen)*:

```bash
dart run build_runner build
```

4. **Ejecutar el juego en Windows**:

```bash
flutter run -d windows
```

---

## Compilar versión Release para Windows

Para generar el ejecutable optimizado de producción:

```bash
flutter build windows --release
```

La compilación completa se generará en:

```text
build/windows/x64/runner/Release/
```

> **Importante:** Flutter genera el archivo `treasure_hunters.exe` junto con librerías dinámicas (`.dll`) y la carpeta `data/` (que contiene los assets y el código compilado).

---

## Estructura del proyecto

```text
treasure_hunters/
├── assets/
│   ├── audios/             # Música (BGM) y efectos de sonido (SFX)
│   ├── icons/              # Ícono fuente de la aplicación (app_icon.png)
│   ├── images/             # Spritesheets de personajes, UI, ítems y tesoros
│   └── tiled/              # Mapas .tmx (home, level-1, level-2) y tilesets
├── lib/
│   ├── core/               # Assets generados, enums, mixins, logger y utilidades
│   ├── game/
│   │   ├── audio/          # Gestión de BGM y SFX
│   │   ├── components/     # Coleccionables, ítems, agua, tooltips, hitbox
│   │   ├── destructibles/  # Barriles y cajas destructibles (iron/gold/ruby)
│   │   ├── enemies/        # Crabby, Fierce Tooth y Pink Star
│   │   ├── gui/            # HUD, menús, controles, inventario y widgets pixel-art
│   │   ├── mixins/         # Física, colisiones, combate y comportamientos compartidos
│   │   ├── player/         # Captain Clown Nose, espada y animaciones
│   │   ├── state/          # Estado del juego, perfil, inventario y ajustes (Riverpod + Hive)
│   │   ├── traps/          # Cañón, almeja, pinchos y tótems
│   │   └── worlds/         # Mundos base y carga de niveles Tiled
│   ├── router/             # Definición de rutas con GoRouter
│   ├── screens/            # Pantallas principales (Home, Game)
│   └── main.dart           # Punto de entrada, Hive y configuración de ventana
├── windows/                # Runner nativo e ícono de Windows
└── pubspec.yaml            # Dependencias, assets y configuración de generadores
```
