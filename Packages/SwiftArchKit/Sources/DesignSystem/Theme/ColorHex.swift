import SwiftUI

/// Deterministic RGB hex color token paired with optional opacity so unit tests
/// can assert exact palette values without floating-point color-space drift.
public struct HexColor: Sendable, Equatable, Hashable, CustomStringConvertible {
    public let value: UInt32
    public let alpha: Double

    public init(_ value: UInt32, alpha: Double = 1.0) {
        self.value = value & 0x00FF_FFFF
        self.alpha = min(max(alpha, 0.0), 1.0)
    }

    public var red: Double {
        Double((value >> 16) & 0xFF) / 255.0
    }

    public var green: Double {
        Double((value >> 8) & 0xFF) / 255.0
    }

    public var blue: Double {
        Double(value & 0xFF) / 255.0
    }

    public var hexString: String {
        let hex = String(value, radix: 16, uppercase: true)
        let padded = String(repeating: "0", count: max(0, 6 - hex.count)) + hex
        return "#\(padded)"
    }

    public var color: Color {
        Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }

    public var description: String {
        hexString
    }
}

extension Color {
    public init(hex: UInt32, alpha: Double = 1.0) {
        self.init(HexColor(hex, alpha: alpha))
    }

    public init(_ hexColor: HexColor) {
        self.init(
            .sRGB,
            red: hexColor.red,
            green: hexColor.green,
            blue: hexColor.blue,
            opacity: hexColor.alpha
        )
    }
}
