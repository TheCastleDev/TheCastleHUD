import SwiftUI
import AppKit

final class HUDWindow: NSPanel {
    init(contentRect: NSRect) {
        super.init(contentRect: contentRect,
                   styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered,
                   defer: false)
        isFloatingPanel = true
        level = .statusBar
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        ignoresMouseEvents = true
        hidesOnDeactivate = false
    }
}

@MainActor
final class HUDModel: ObservableObject {
    @Published var snapshot = HUDSnapshot()
    @Published var visible = true
    private let metrics = HUDMetrics()
    private var timer: Timer?

    func start() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/30.0, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                guard self.visible else { return }
                self.snapshot = self.metrics.tick()
            }
        }
    }
}

struct HUDOverlayView: View {
    @ObservedObject var model: HUDModel

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "gauge.with.dots.needle.67percent")
                    .foregroundStyle(.orange)
                Text("TheCastleHUD")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.95))
                Spacer()
                Text("F8 ocultar")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.white.opacity(0.45))
            }
            row("FPS", String(format: "%.0f", model.snapshot.fps), accent: .green)
            row("Frame", String(format: "%.2f ms", model.snapshot.frameMs), accent: .cyan)
            row("CPU", String(format: "%.0f %%", model.snapshot.cpuPercent), accent: .orange)
            row("RAM", String(format: "%.0f MB", model.snapshot.memMB), accent: .purple)
            if let gpu = model.snapshot.gpuPercent {
                row("GPU", String(format: "%.0f %%", gpu), accent: .yellow)
            } else {
                row("GPU", "N/D (macOS)", accent: .gray)
            }
        }
        .padding(12)
        .frame(width: 220)
        .background(.black.opacity(0.48), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(.white.opacity(0.10)))
    }

    private func row(_ k: String, _ v: String, accent: Color) -> some View {
        HStack {
            Text(k).font(.system(size: 11, weight: .medium, design: .monospaced)).foregroundStyle(.white.opacity(0.62))
            Spacer()
            Text(v).font(.system(size: 12, weight: .semibold, design: .monospaced)).foregroundStyle(accent)
        }
    }
}

@main
struct TheCastleHUDApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    var body: some Scene {
        Settings { EmptyView() }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    var window: HUDWindow?
    let model = HUDModel()
    var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let frame = NSRect(x: 24, y: NSScreen.main?.frame.height ?? 900 - 220, width: 240, height: 190)
        let panel = HUDWindow(contentRect: frame)
        let hosting = NSHostingView(rootView: HUDOverlayView(model: model))
        hosting.frame = NSRect(x: 0, y: 0, width: 240, height: 190)
        panel.contentView = hosting
        panel.setFrameOrigin(NSPoint(x: 24, y: (NSScreen.main?.visibleFrame.maxY ?? 800) - 220))
        panel.orderFrontRegardless()
        window = panel
        model.start()
        setupStatusItem()
        NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] ev in
            if ev.keyCode == 100 { // F8
                Task { @MainActor in self?.toggle() }
            }
        }
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] ev in
            if ev.keyCode == 100 { Task { @MainActor in self?.toggle() }; return nil }
            return ev
        }
    }

    private func setupStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.title = "HUD"
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Mostrar/Ocultar (F8)", action: #selector(toggle), keyEquivalent: ""))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Salir", action: #selector(quit), keyEquivalent: "q"))
        item.menu = menu
        statusItem = item
    }

    @objc func toggle() {
        model.visible.toggle()
        if model.visible { window?.orderFrontRegardless() } else { window?.orderOut(nil) }
    }

    @objc func quit() { NSApp.terminate(nil) }
}
