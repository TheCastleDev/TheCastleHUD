import Foundation
import Darwin
import QuartzCore

struct HUDSnapshot {
    var fps: Double = 0
    var frameMs: Double = 0
    var cpuPercent: Double = 0
    var memMB: Double = 0
    var gpuPercent: Double? = nil
    var note: String = "TheCastleHUD"
}

final class HUDMetrics {
    private var lastFrameTime: CFTimeInterval = CACurrentMediaTime()
    private var frameCount: Int = 0
    private var fpsAccum: CFTimeInterval = 0
    private var lastCPU: host_cpu_load_info_data_t?
    private var smoothedFPS: Double = 0

    func tick() -> HUDSnapshot {
        let now = CACurrentMediaTime()
        let delta = now - lastFrameTime
        lastFrameTime = now
        frameCount += 1
        fpsAccum += delta

        if fpsAccum >= 0.5 {
            let fps = Double(frameCount) / fpsAccum
            smoothedFPS = smoothedFPS == 0 ? fps : (smoothedFPS * 0.65 + fps * 0.35)
            frameCount = 0
            fpsAccum = 0
        }

        var snap = HUDSnapshot()
        snap.fps = smoothedFPS
        snap.frameMs = smoothedFPS > 0 ? 1000.0 / smoothedFPS : 0
        snap.cpuPercent = cpuUsage()
        snap.memMB = memoryMB()
        return snap
    }

    private func cpuUsage() -> Double {
        var info = host_cpu_load_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info_data_t>.stride / MemoryLayout<integer_t>.stride)
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &count)
            }
        }
        guard result == KERN_SUCCESS else { return 0 }
        let user = Double(info.cpu_ticks.0)
        let sys = Double(info.cpu_ticks.1)
        let idle = Double(info.cpu_ticks.2)
        let nice = Double(info.cpu_ticks.3)
        defer { lastCPU = info }
        guard let prev = lastCPU else { return 0 }
        let pUser = user - Double(prev.cpu_ticks.0)
        let pSys = sys - Double(prev.cpu_ticks.1)
        let pIdle = idle - Double(prev.cpu_ticks.2)
        let pNice = nice - Double(prev.cpu_ticks.3)
        let pTotal = pUser + pSys + pIdle + pNice
        guard pTotal > 0 else { return 0 }
        return ((pUser + pSys + pNice) / pTotal) * 100.0
    }

    private func memoryMB() -> Double {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size / MemoryLayout<natural_t>.size)
        let kerr = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
            }
        }
        guard kerr == KERN_SUCCESS else { return 0 }
        return Double(info.resident_size) / (1024.0 * 1024.0)
    }
}
