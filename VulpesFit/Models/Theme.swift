import SwiftUI

enum VulpesTheme {
    // Palette specified for VulpesFit
    static let background = Color(hex: 0x0B0C10)
    static let card = Color(hex: 0x1E1E2E)
    static let border = Color(hex: 0x2C2C2C)
    static let surfaceElevated = Color(hex: 0x252536)

    static let accent = Color(hex: 0x10B981)
    static let textPrimary = Color(hex: 0xF5F7FA)
    static let textSecondary = Color(hex: 0xA0A7B4)
    static let textMuted = Color(hex: 0x6B7280)
}

extension Color {
    init(hex: UInt32, opacity: Double = 1.0) {
        let red = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8) & 0xFF) / 255.0
        let blue = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }
}

struct VulpesCardModifier: ViewModifier {
    var borderColor: Color = VulpesTheme.border

    func body(content: Content) -> some View {
        content
            .background(VulpesTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(borderColor, lineWidth: 1)
            )
    }
}

extension View {
    func vulpesCard(border: Color = VulpesTheme.border) -> some View {
        modifier(VulpesCardModifier(borderColor: border))
    }
}
