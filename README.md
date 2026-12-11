# TheCastleHUD

HUD nativo para macOS (proyecto de la colección **TheCastle’s GamingHub**).

Objetivo: un overlay/HUD ligero para juegos (especialmente Wine/DXVK/NVK→Metal) con métricas tipo FPS/frametime y diagnóstico, sin depender de MangoHud (que es Linux-first).

## Estado
Bootstrap inicial del repo. Implementación pendiente.

## Dirección técnica (planeada)
- Opción A (rápida): integrar `MTL_HUD_ENABLED` + `DXVK_HUD`/logs y mostrar panel propio.
- Opción B (nativa): overlay macOS (Metal/Quartz) con métricas de proceso + frame pacing; GPU metrics según lo que exponga NullMoth/NVMTL/IOKit.

## Relación
- Hub: https://github.com/TheCastleDev/TheCastlesGamingHub
- Runtime: https://github.com/TheCastleDev/MacProt
