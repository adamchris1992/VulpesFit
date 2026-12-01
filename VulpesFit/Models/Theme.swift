import SwiftUI

enum VulpesTheme {
    // Core Surfaces
    static let background = Color(hex: 0x0E0F12)
    static let surface = Color(hex: 0x181A20)
    static let surfaceElevated = Color(hex: 0x20232B)
    static let border = Color(hex: 0x262932)

    // Accents
    static let emerald = Color(hex: 0x10B981)
    static let emeraldDim = Color(hex: 0x10B981).opacity(0.18)
    static let amber = Color(hex: 0xF59E0B)
    static let amberDim = Color(hex: 0xF59E0B).opacity(0.18)
    static let crimson = Color(hex: 0xEF4444)
    static let slate = Color(hex: 0x64748B)
    static let slateDim = Color(hex: 0x334155)

    // Typography
    static let textPrimary = Color.white
    static let textSecondary = Color(hex: 0x94A3B8)
    static let textMuted = Color(hex: 0x64748B)
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

struct VulpesCardModifier: ViewModifier {
    var borderColor: Color = VulpesTheme.border
    var backgroundColor: Color = VulpesTheme.surface

    func body(content: Content) -> some View {
        content
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: 1)
            )
    }
}

extension View {
    func vulpesCard(
        border: Color = VulpesTheme.border,
        background: Color = VulpesTheme.surface
    ) -> some View {
        modifier(VulpesCardModifier(borderColor: border, backgroundColor: background))
    }
}
