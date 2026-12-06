
import Foundation
import Darwin
import Metal
import IOKit

public enum SystemInfo {

    // MARK: - GPU

    public struct GPUInfo {
        public let name: String
        public let unifiedMemory: Bool
        public let memory: String
    }

    public static var gpu: [GPUInfo] {
        MTLCopyAllDevices().map { device in
            GPUInfo(
                name: device.name,
                unifiedMemory: device.hasUnifiedMemory,
                memory: device.hasUnifiedMemory
                    ? "Unified Memory"
                    : "Unknown"
            )
        }
    }

    public static var gpuName: String {
        gpu.map(\.name).joined(separator: ", ")
    }

    public static var gpuMemory: String {
        gpu.map(\.memory).joined(separator: ", ")
    }

    // MARK: - Chip

    public static var chip: String {
        sysctlString("machdep.cpu.brand_string")
            ?? (isAppleSilicon ? "Apple Silicon" : "Intel")
    }

    // MARK: - Architecture

    public static var architecture: String {
        #if arch(arm64)
        return "ARM64"
        #elseif arch(x86_64)
        return "x86_64"
        #else
        return "Unknown"
        #endif
    }

    private static var isAppleSilicon: Bool {
        sysctlInt("hw.optional.arm64") == 1
    }
    // MARK: - Memory

    public static var memory: String {
        ByteCountFormatter.string(
            fromByteCount: Int64(clamping:
                ProcessInfo.processInfo.physicalMemory
            ),
            countStyle: .memory
        )
    }

    // MARK: - SSD

    public static var disk: String {
        guard let values = try? URL(
            fileURLWithPath: "/"
        ).resourceValues(forKeys: [
            .volumeTotalCapacityKey,
            .volumeAvailableCapacityKey
        ]),
        let total = values.volumeTotalCapacity,
        let available = values.volumeAvailableCapacity else {
            return "Unknown"
        }

        let totalText = ByteCountFormatter.string(
            fromByteCount: Int64(total),
            countStyle: .file
        )

        let availableText = ByteCountFormatter.string(
            fromByteCount: Int64(available),
            countStyle: .file
        )

        return "\(availableText) / \(totalText)"
    }

    // MARK: - Sysctl

    private static func sysctlString(_ name: String) -> String? {
        var size = 0

        guard sysctlbyname(name, nil, &size, nil, 0) == 0,
              size > 0 else {
            return nil
        }

        var buffer = [CChar](repeating: 0, count: size)

        let result = buffer.withUnsafeMutableBufferPointer {
            sysctlbyname(name, $0.baseAddress, &size, nil, 0)
        }

        guard result == 0 else {
            return nil
        }

        let value = String(
            decoding: buffer.prefix { $0 != 0 }.map {
                UInt8(bitPattern: $0)
            },
            as: UTF8.self
        )

        return value.isEmpty ? nil : value
    }

    private static func sysctlInt(_ name: String) -> Int32? {
        var value: Int32 = 0
        var size = MemoryLayout<Int32>.size

        guard sysctlbyname(name, &value, &size, nil, 0) == 0 else {
            return nil
        }

        return value
    }
}
