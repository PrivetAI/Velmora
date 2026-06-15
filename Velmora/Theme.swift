import SwiftUI

// MARK: - Brand / Visual Identity
// Sporty arena-naturalist: slate + arena teal + medal gold + affinity accents.
// Forced single color scheme (no light/dark adaptation).

enum Brand {
    // Core surfaces
    static let bg = Color(red: 0.09, green: 0.12, blue: 0.16)
    static let bgDeep = Color(red: 0.06, green: 0.08, blue: 0.11)
    static let card = Color(red: 0.14, green: 0.18, blue: 0.23)
    static let cardRaised = Color(red: 0.18, green: 0.23, blue: 0.29)
    static let stroke = Color(red: 0.27, green: 0.33, blue: 0.40)

    // Accents
    static let teal = Color(red: 0.09, green: 0.62, blue: 0.60)
    static let tealDeep = Color(red: 0.05, green: 0.45, blue: 0.45)
    static let gold = Color(red: 0.92, green: 0.74, blue: 0.26)
    static let goldDeep = Color(red: 0.78, green: 0.58, blue: 0.16)

    // Text
    static let text = Color(red: 0.93, green: 0.95, blue: 0.97)
    static let textDim = Color(red: 0.62, green: 0.68, blue: 0.75)
    static let textFaint = Color(red: 0.42, green: 0.48, blue: 0.55)

    // Status
    static let good = Color(red: 0.36, green: 0.78, blue: 0.50)
    static let warn = Color(red: 0.92, green: 0.55, blue: 0.24)
    static let bad = Color(red: 0.86, green: 0.34, blue: 0.36)
}

// MARK: - Affinities (6 types)
enum Affinity: String, Codable, CaseIterable, Identifiable {
    case beast = "Beast"
    case aero = "Aero"
    case aqua = "Aqua"
    case terra = "Terra"
    case spark = "Spark"
    case gloom = "Gloom"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .beast: return Color(red: 0.80, green: 0.45, blue: 0.30)
        case .aero:  return Color(red: 0.55, green: 0.78, blue: 0.92)
        case .aqua:  return Color(red: 0.26, green: 0.55, blue: 0.86)
        case .terra: return Color(red: 0.55, green: 0.66, blue: 0.32)
        case .spark: return Color(red: 0.95, green: 0.78, blue: 0.25)
        case .gloom: return Color(red: 0.55, green: 0.40, blue: 0.72)
        }
    }

    var short: String {
        switch self {
        case .beast: return "BST"
        case .aero:  return "AER"
        case .aqua:  return "AQA"
        case .terra: return "TER"
        case .spark: return "SPK"
        case .gloom: return "GLM"
        }
    }
}

// MARK: - Type Effectiveness Chart (6x6, symmetric cycle + cross-pairs)
// Returns multiplier of attacker vs defender affinity.
enum TypeChart {
    // Primary cycle: Beast > Terra > Aero > Aqua > Spark > Gloom > Beast
    // Each beats the next (×1.5) and is weak to the previous (×0.75).
    private static let cycle: [Affinity] = [.beast, .terra, .aero, .aqua, .spark, .gloom]

    static func multiplier(attacker: Affinity, defender: Affinity) -> Double {
        if attacker == defender { return 0.85 } // same-type resist
        guard let ai = cycle.firstIndex(of: attacker),
              let di = cycle.firstIndex(of: defender) else { return 1.0 }
        let n = cycle.count
        if (ai + 1) % n == di { return 1.5 }   // attacker beats defender
        if (di + 1) % n == ai { return 0.75 }  // defender beats attacker
        // Opposite across the wheel (distance 3) — neutral-strong pairing
        let dist = (di - ai + n) % n
        if dist == 3 { return 1.15 }
        return 1.0
    }

    static func label(_ m: Double) -> String {
        if m >= 1.5 { return "Super Effective" }
        if m >= 1.15 { return "Effective" }
        if m <= 0.75 { return "Resisted" }
        if m < 1.0 { return "Weak" }
        return "Neutral"
    }
}

// MARK: - Reusable card style
struct PanelStyle: ViewModifier {
    var padding: CGFloat = 14
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Brand.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Brand.stroke.opacity(0.6), lineWidth: 1)
            )
    }
}

extension View {
    func panel(_ padding: CGFloat = 14) -> some View { modifier(PanelStyle(padding: padding)) }

    // Clamp content width on iPad to avoid Guideline 4.0 crop; center it.
    func clampWidth() -> some View {
        modifier(ClampWidthModifier())
    }
}

struct ClampWidthModifier: ViewModifier {
    func body(content: Content) -> some View {
        GeometryReader { geo in
            let w = min(geo.size.width, UIScreen.main.bounds.width)
            HStack {
                Spacer(minLength: 0)
                content.frame(width: min(w, 600))
                Spacer(minLength: 0)
            }
            .frame(width: geo.size.width)
        }
    }
}
