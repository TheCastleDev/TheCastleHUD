# TheCastleHUD

HUD nativo para macOS (proyecto de la colección **TheCastle’s GamingHub**).

Objetivo: un overlay/HUD ligero para juegos en macOS (especialmente rutas Wine/DXVK/NVK→Metal) con métricas básicas visibles.

## Estado (v0.1)

Implementado como app macOS (SwiftUI/AppKit) con panel flotante:
- **FPS / frame time (ms)**: medidos por el loop de render del HUD (útil como overlay vivo; no engancha todavía al pipeline interno del juego).
- **CPU % / RAM MB**: del proceso del HUD.
- **GPU**: N/D por ahora (pendiente integración Metal/NVMTL/IOKit/NullMoth).
- Hotkey **F8** para mostrar/ocultar. Menú de barra para salir.

> No es un port de MangoHud. MangoHud es Linux-first; aquí la idea es hacerlo nativo para macOS/TheCastle.

## Compilar

```bash
./build.sh           # build/TheCastleHUD.app + build/thecastlehud
./build.sh --install # instala en /Applications
```

## Uso

```bash
open ./build/TheCastleHUD.app
./build/thecastlehud status
```

## Limitaciones honestas

- No promete FPS del juego ni métricas GPU reales todavía.
- No inyecta en DXVK/Metal; es un overlay independiente.
- Para métricas reales de juego/GPU hay que integrar contadores (MTL HUD/Metal performance counters/DXVK HUD/logs/NVMTL) en siguientes versiones.
