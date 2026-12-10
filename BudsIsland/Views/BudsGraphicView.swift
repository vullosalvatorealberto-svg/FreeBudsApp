import SwiftUI

/// Stylized vector illustration inspired by the HUAWEI FreeBuds 5i pebble case and earbuds.
struct BudsGraphicView: View {
    var isActive: Bool
    var isDemo: Bool
    var size: CGFloat = 132

    @State private var isFloating = false
    @State private var pulseScale: CGFloat = 0.92

    private var accentColor: Color {
        if isDemo {
            return .orange
        }
        return isActive ? Color(red: 0.16, green: 0.56, blue: 0.98) : .secondary
    }

    var body: some View {
        ZStack {
            // Subtle connection halo
            Circle()
                .fill(accentColor.opacity(isActive || isDemo ? 0.14 : 0.06))
                .frame(width: size * 1.15, height: size * 1.15)
                .scaleEffect(pulseScale)

            Circle()
                .stroke(accentColor.opacity(isActive || isDemo ? 0.25 : 0.1), lineWidth: 1.5)
                .frame(width: size * 0.98, height: size * 0.98)

            // Pebble charging case in back + twin earbuds in front
            ZStack(alignment: .bottom) {
                pebbleCase
                    .offset(y: -size * 0.08)

                HStack(spacing: size * 0.14) {
                    singleEarbud(isLeft: true)
                    singleEarbud(isLeft: false)
                }
                .offset(y: isFloating ? -size * 0.11 : -size * 0.05)
            }
        }
        .frame(width: size * 1.25, height: size * 1.2)
        .onAppear {
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                isFloating = true
                pulseScale = 1.04
            }
        }
    }

    private var pebbleCase: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.34, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(white: 0.97),
                            Color(white: 0.87)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size * 0.72, height: size * 0.56)
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.34, style: .continuous)
                        .stroke(Color.white.opacity(0.9), lineWidth: 1.5)
                )
                .shadow(color: .black.opacity(0.12), radius: 10, y: 6)

            // Lid seam
            Capsule()
                .fill(Color.black.opacity(0.08))
                .frame(width: size * 0.66, height: 1.5)
                .offset(y: -size * 0.04)

            // Status LED dot
            Circle()
                .fill(isActive ? Color.green : (isDemo ? Color.orange : Color.gray.opacity(0.5)))
                .frame(width: size * 0.055, height: size * 0.055)
                .shadow(color: (isActive ? Color.green : .clear).opacity(0.6), radius: 4)
                .offset(y: size * 0.08)
        }
    }

    private func singleEarbud(isLeft: Bool) -> some View {
        ZStack(alignment: .top) {
            // Stem
            RoundedRectangle(cornerRadius: size * 0.05, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white, Color(white: 0.88)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: size * 0.085, height: size * 0.34)
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.05, style: .continuous)
                        .stroke(Color.black.opacity(0.06), lineWidth: 0.8)
                )
                .offset(y: size * 0.12)

            // Earbud head
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [Color.white, Color(white: 0.91)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: size * 0.18, height: size * 0.2)
                .overlay(
                    Capsule()
                        .stroke(Color.black.opacity(0.06), lineWidth: 0.8)
                )
                .offset(x: isLeft ? size * 0.035 : -size * 0.035)

            // Silicone tip accent
            Ellipse()
                .fill(Color(white: 0.84))
                .frame(width: size * 0.095, height: size * 0.12)
                .offset(x: isLeft ? size * 0.095 : -size * 0.095, y: size * 0.035)
        }
        .shadow(color: .black.opacity(0.14), radius: 6, y: 4)
    }
}

#Preview {
    BudsGraphicView(isActive: true, isDemo: false)
        .padding()
}
