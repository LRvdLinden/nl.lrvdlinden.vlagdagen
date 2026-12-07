import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Huisstijl van Vlagdagen België: diep inktzwart, Belgisch geel en rood.
enum Theme {
    // Belgische driekleur
    static let flagBlack = Color(hex: 0x141414)
    static let flagYellow = Color(hex: 0xFDDA24)
    static let flagRed = Color(hex: 0xEF3340)
    static let euBlue = Color(hex: 0x003399)

    static let accent = Color(light: 0xC8102E, dark: 0xFDDA24)
    static let ink = Color(light: 0x0D1018, dark: 0xF2F2EE)
    static let muted = Color(light: 0x5D6170, dark: 0xA4A8B4)
    static let background = Color(light: 0xF4F3EE, dark: 0x0D1018)
    static let card = Color(light: 0xFFFFFF, dark: 0x1A1D26)
    static let heroTop = Color(hex: 0x23262F)
    static let heroBottom = Color(hex: 0x0D1018)
    static let gold = Color(hex: 0xFDDA24)

    static func display(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    static let eyebrow = Font.system(size: 12, weight: .semibold).width(.expanded)
}

enum AppearanceSetting: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var label: String { L("appearance.\(rawValue)") }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }

    /// Kleur met donkere variant (nodig voor MoreAppsCard en de huisstijl).
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { trait in
            let v = trait.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255,
                           green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255,
                           alpha: 1)
        })
    }
}

// MARK: - Vlag-tekeningen

/// Kleine Belgische vlag aan een mast, optioneel halfstok.
struct FlagGlyph: View {
    var halfMast: Bool = false
    var size: CGFloat = 44

    var body: some View {
        let w = size, h = size * 0.95
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 1)
                .fill(Theme.muted.opacity(0.8))
                .frame(width: max(2, w * 0.05), height: h)
            HStack(spacing: 0) {
                Theme.flagBlack
                Theme.flagYellow
                Theme.flagRed
            }
            .frame(width: w * 0.78, height: w * 0.78 * 13 / 15 * 0.75)
            .clipShape(RoundedRectangle(cornerRadius: 1.5))
            .offset(x: max(2, w * 0.05), y: halfMast ? h * 0.33 : h * 0.02)
        }
        .frame(width: w, height: h, alignment: .topLeading)
        .accessibilityHidden(true)
    }
}

/// Wapperende Belgische driekleur (verticale banen), live geanimeerd.
struct WavingBelgianFlag: View {
    var speed: Double = 1
    var amplitude: Double = 0.07

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate * speed
            Canvas { ctx, size in draw(&ctx, size, t) }
        }
        .accessibilityHidden(true)
    }

    private func draw(_ ctx: inout GraphicsContext, _ size: CGSize, _ t: Double) {
        let w = Double(size.width), h = Double(size.height)
        let amp = h * amplitude
        let steps = 60
        func dy(_ x: Double) -> Double {
            let k = x / w
            return sin(k * 2.4 * .pi - t * 4.2) * amp * (0.25 + k)
        }
        func slope(_ x: Double) -> Double { cos((x / w) * 2.4 * .pi - t * 4.2) }

        let colors = [Theme.flagBlack, Theme.flagYellow, Theme.flagRed]
        var outline = Path()
        for (i, color) in colors.enumerated() {
            let x0 = w * Double(i) / 3, x1 = w * Double(i + 1) / 3 + (i < 2 ? 0.6 : 0)
            let n = steps / 3
            var p = Path()
            p.move(to: CGPoint(x: x0, y: dy(x0)))
            for s in 0...n {
                let x = x0 + (x1 - x0) * Double(s) / Double(n)
                p.addLine(to: CGPoint(x: x, y: dy(x)))
            }
            for s in stride(from: n, through: 0, by: -1) {
                let x = x0 + (x1 - x0) * Double(s) / Double(n)
                p.addLine(to: CGPoint(x: x, y: h * 0.86 + dy(x)))
            }
            p.closeSubpath()
            ctx.fill(p, with: .color(color))
            outline.addPath(p)
        }
        var shaded = ctx
        shaded.clip(to: outline)
        let stripe = w / Double(steps)
        for s in 0..<steps {
            let x = w * Double(s) / Double(steps)
            let sl = slope(x + stripe / 2)
            let rect = CGRect(x: x, y: -amp * 2, width: stripe + 0.5, height: h + amp * 4)
            shaded.fill(Path(rect), with: .color(sl < 0 ? .black.opacity(-sl * 0.25) : .white.opacity(sl * 0.14)))
        }
    }
}

/// Labeltje (bijv. HALFSTOK, EU, VLAANDEREN)
struct Badge: View {
    let text: String
    var color: Color = Theme.accent

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 10, weight: .bold))
            .tracking(0.6)
            .lineLimit(1)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .foregroundStyle(color)
            .background(color.opacity(0.14), in: Capsule())
    }
}

extension FlagDayKind {
    @ViewBuilder var badges: some View {
        HStack(spacing: 6) {
            if isHalfMast { Badge(text: L("badge.halfmast"), color: Theme.muted) }
            ForEach(flags) { flag in
                Badge(text: flag.shortTitle, color: flag == .europe ? Color(light: 0x003399, dark: 0x8FA8FF) : Theme.accent)
            }
        }
    }
}
