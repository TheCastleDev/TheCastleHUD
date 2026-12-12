import Foundation

@main
struct TheCastleHUDCLI {
    static func main() {
        let args = CommandLine.arguments.dropFirst()
        let cmd = args.first ?? "status"
        switch cmd {
        case "status":
            print("TheCastleHUD 0.1")
            print("overlay: macOS SwiftUI/AppKit (panel flotante)")
            print("hotkey: F8 mostrar/ocultar")
            print("metrics: FPS/frame(ms) estimado por render del HUD, CPU/RAM del proceso")
            print("gpu: N/D (pendiente integración Metal/NVMTL)")
        case "run":
            let app = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            print("Abre TheCastleHUD.app para usar el overlay.")
            print("Ruta sugerida: \(app.path)")
        default:
            print("Uso: thecastlehud [status|run]")
        }
    }
}
