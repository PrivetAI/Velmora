import SwiftUI

// MARK: - Resource HUD
struct ResourceHUD: View {
    @EnvironmentObject var store: GameStore
    var body: some View {
        HStack(spacing: 10) {
            chip(CoinIcon(size: 16), "\(store.s.coins)")
            chip(EssenceIcon(size: 16), "\(store.s.essence)")
            chip(LPIcon(size: 16, color: Brand.gold), "\(store.s.leaguePoints)")
        }
    }
    func chip<I: View>(_ icon: I, _ text: String) -> some View {
        HStack(spacing: 4) {
            icon
            Text(text).font(.system(size: 13, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
        }
        .padding(.horizontal, 9).padding(.vertical, 5)
        .background(Capsule().fill(Brand.card))
        .overlay(Capsule().stroke(Brand.stroke.opacity(0.6), lineWidth: 1))
    }
}

// MARK: - Screen header
struct ScreenHeader: View {
    let title: String
    var subtitle: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.system(size: 26, weight: .heavy, design: .rounded)).foregroundColor(Brand.text)
            if let sub = subtitle {
                Text(sub).font(.system(size: 13, weight: .medium)).foregroundColor(Brand.textDim)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Affinity badge
struct AffinityBadge: View {
    let affinity: Affinity
    var compact: Bool = false
    var body: some View {
        HStack(spacing: 4) {
            Circle().fill(affinity.color).frame(width: 8, height: 8)
            Text(compact ? affinity.short : affinity.rawValue)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(Brand.text)
        }
        .padding(.horizontal, 7).padding(.vertical, 3)
        .background(Capsule().fill(affinity.color.opacity(0.18)))
        .overlay(Capsule().stroke(affinity.color.opacity(0.5), lineWidth: 1))
    }
}

// MARK: - Stat bar
struct StatBar: View {
    let kind: StatKind
    let value: Int
    let maxValue: Int
    var grade: Int? = nil
    var body: some View {
        HStack(spacing: 8) {
            Text(kind.rawValue).font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(Brand.textDim).frame(width: 34, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Brand.bgDeep)
                    Capsule().fill(barColor)
                        .frame(width: max(4, geo.size.width * CGFloat(min(value, maxValue)) / CGFloat(max(1, maxValue))))
                }
            }
            .frame(height: 10)
            Text("\(value)").font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(Brand.text).frame(width: 38, alignment: .trailing)
            if let g = grade {
                Text(gradeLetter(g)).font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundColor(gradeColor(g)).frame(width: 16)
            }
        }
    }
    var barColor: Color {
        let ratio = Double(value) / Double(max(1, maxValue))
        if ratio > 0.75 { return Brand.good }
        if ratio > 0.45 { return Brand.gold }
        return Brand.warn
    }
}

func gradeLetter(_ g: Int) -> String {
    switch g { case 5: return "S"; case 4: return "A"; case 3: return "B"; case 2: return "C"; case 1: return "D"; default: return "F" }
}
func gradeColor(_ g: Int) -> Color {
    switch g { case 5: return Brand.gold; case 4: return Brand.good; case 3: return Brand.teal; case 2: return Brand.textDim; default: return Brand.textFaint }
}

// MARK: - Primary button
struct BigButton: View {
    let title: String
    var color: Color = Brand.teal
    var enabled: Bool = true
    let action: () -> Void
    var body: some View {
        Button(action: { if enabled { action() } }) {
            Text(title)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(enabled ? Brand.bg : Brand.textFaint)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(RoundedRectangle(cornerRadius: 14).fill(enabled ? color : Brand.card))
        }
        .disabled(!enabled)
    }
}

// MARK: - Small chip button
struct ChipButton: View {
    let title: String
    var active: Bool = false
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(active ? Brand.bg : Brand.text)
                .padding(.horizontal, 12).padding(.vertical, 7)
                .background(Capsule().fill(active ? Brand.teal : Brand.card))
                .overlay(Capsule().stroke(Brand.stroke.opacity(0.5), lineWidth: active ? 0 : 1))
        }
    }
}

// MARK: - Beast row card
struct BeastRowCard: View {
    let beast: Beast
    var trailing: AnyView? = nil
    var body: some View {
        HStack(spacing: 12) {
            BeastPortrait(beast: beast, size: 56)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(beast.displayName)
                        .font(.system(size: 15, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                    if beast.isFavorite { Circle().fill(Brand.gold).frame(width: 7, height: 7) }
                }
                HStack(spacing: 6) {
                    AffinityBadge(affinity: beast.affinity, compact: true)
                    Text("Lv \(beast.level)").font(.system(size: 12, weight: .semibold)).foregroundColor(Brand.textDim)
                    Text("PR \(beast.powerRating)").font(.system(size: 12, weight: .semibold)).foregroundColor(Brand.teal)
                }
            }
            Spacer()
            if let t = trailing { t }
            else { ChevronRight() }
        }
        .panel(12)
    }
}

// MARK: - Empty state
struct EmptyNote: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(Brand.textDim)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 30)
    }
}

// MARK: - Toast overlay
struct Toast: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .foregroundColor(Brand.bg)
            .padding(.horizontal, 18).padding(.vertical, 12)
            .background(Capsule().fill(Brand.gold))
            .shadow(color: .black.opacity(0.3), radius: 8, y: 4)
    }
}

// MARK: - Background
struct ScreenBackground: View {
    var body: some View {
        LinearGradient(colors: [Brand.bgDeep, Brand.bg], startPoint: .top, endPoint: .bottom)
            .edgesIgnoringSafeArea(.all)
    }
}
