import SwiftUI

// MARK: - Beastiary entry model (species x notable variants = 150 entries)
struct BeastiaryEntry: Identifiable {
    enum Kind { case base, band(Int), prime }
    let id: String          // matches GameStore discovery keys
    let species: Species
    let kind: Kind

    var name: String {
        switch kind {
        case .base: return species.name
        case .band(let b): return "\(species.name) — \(BeastiaryData.bandNames[b])"
        case .prime: return "Prime \(species.name)"
        }
    }
    var displayColor: Color {
        switch kind {
        case .base: return GenePalette.color(5)
        case .band(let b): return GenePalette.color(b)
        case .prime: return Brand.gold.opacity(0.85)
        }
    }
    var patternIdx: Int {
        switch kind {
        case .base: return 0
        case .band(let b): return b + 1
        case .prime: return 5
        }
    }
    var isPrime: Bool { if case .prime = kind { return true }; return false }

    var lore: String {
        switch kind {
        case .base:
            return species.lore
        case .band(let b):
            return "\(BeastiaryData.bandLore[b]) Breeders chase this \(species.name) line for its distinctive \(BeastiaryData.bandNames[b].lowercased()) phenotype."
        case .prime:
            return "A one-in-sixty-four genetic surge. Prime \(species.name) expresses every stat locus a full grade higher and is the crown of any competitive stable."
        }
    }
}

enum BeastiaryData {
    static let bandNames = ["Ember Coat", "Frost Coat", "Moss Coat"]
    static let bandLore = [
        "A warm-toned coat expressed by the dominant ember pigment allele.",
        "A cool-toned coat expressed when the frost pigment allele dominates.",
        "An earthy coat from the recessive moss pigment pairing."
    ]

    static let entries: [BeastiaryEntry] = {
        var list: [BeastiaryEntry] = []
        for sp in Bestiary.species {
            list.append(BeastiaryEntry(id: "\(sp.id)_base", species: sp, kind: .base))
            for b in 0..<3 {
                list.append(BeastiaryEntry(id: "\(sp.id)_v\(b)", species: sp, kind: .band(b)))
            }
            list.append(BeastiaryEntry(id: "\(sp.id)_prime", species: sp, kind: .prime))
        }
        return list
    }()
}

// MARK: - Silhouette tile (locked entries draw a dark shadow form)
struct VariantSilhouette: View {
    let entry: BeastiaryEntry
    let discovered: Bool
    var size: CGFloat = 92

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(LinearGradient(colors: [Brand.cardRaised, Brand.card], startPoint: .top, endPoint: .bottom))
            Canvas { ctx, _ in
                drawSilhouette(ctx: ctx, side: size,
                               shape: entry.species.bodyShape,
                               body: discovered ? entry.displayColor : Brand.bgDeep,
                               accent: discovered ? entry.species.affinity.color : Brand.stroke.opacity(0.4),
                               pattern: discovered ? entry.patternIdx : 0,
                               prime: discovered && entry.isPrime)
            }
            .frame(width: size, height: size)
            if !discovered {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        LockIcon(size: max(12, size * 0.16), color: Brand.textFaint).padding(5)
                    }
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

// MARK: - Beastiary grid
struct BeastiaryView: View {
    @EnvironmentObject var store: GameStore
    @State private var filterAffinity: Affinity? = nil
    @State private var showUndiscovered = true

    var filtered: [BeastiaryEntry] {
        var list = BeastiaryData.entries
        if let a = filterAffinity { list = list.filter { $0.species.affinity == a } }
        if !showUndiscovered { list = list.filter { store.s.discoveredVariants.contains($0.id) } }
        return list
    }

    var discoveredTotal: Int {
        BeastiaryData.entries.filter { store.s.discoveredVariants.contains($0.id) }.count
    }

    let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                VStack(spacing: 14) {
                    HStack {
                        ScreenHeader(title: "Beastiary", subtitle: "\(discoveredTotal)/\(BeastiaryData.entries.count) entries recorded")
                        Spacer()
                        BookIcon(size: 32, color: Brand.teal)
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ChipButton(title: "All", active: filterAffinity == nil) { filterAffinity = nil }
                            ForEach(Affinity.allCases) { a in
                                ChipButton(title: a.rawValue, active: filterAffinity == a) {
                                    filterAffinity = (filterAffinity == a) ? nil : a
                                }
                            }
                            ChipButton(title: showUndiscovered ? "Hide Locked" : "Show Locked", active: !showUndiscovered) {
                                showUndiscovered.toggle()
                            }
                        }
                    }

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(filtered) { entry in
                            let discovered = store.s.discoveredVariants.contains(entry.id)
                            NavigationLink(destination: BeastiaryDetailView(entry: entry, discovered: discovered)) {
                                VStack(spacing: 5) {
                                    VariantSilhouette(entry: entry, discovered: discovered)
                                    Text(discovered ? entry.name : "Unknown")
                                        .font(.system(size: 10, weight: .bold, design: .rounded))
                                        .foregroundColor(discovered ? Brand.text : Brand.textFaint)
                                        .lineLimit(2)
                                        .multilineTextAlignment(.center)
                                        .frame(height: 26)
                                }
                            }
                        }
                    }
                }
                .padding()
                .clampedContent()
            }
        }
        .navigationTitle("Beastiary")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Beastiary entry detail
struct BeastiaryDetailView: View {
    let entry: BeastiaryEntry
    let discovered: Bool

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                VStack(spacing: 16) {
                    VariantSilhouette(entry: entry, discovered: discovered, size: 170)
                    Text(discovered ? entry.name : "Undiscovered Beast")
                        .font(.system(size: 22, weight: .heavy, design: .rounded))
                        .foregroundColor(discovered ? Brand.text : Brand.textFaint)
                    AffinityBadge(affinity: entry.species.affinity)

                    if discovered {
                        if entry.isPrime {
                            Text("PRIME VARIANT").font(.system(size: 12, weight: .black, design: .rounded)).foregroundColor(Brand.gold)
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Field Notes").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Brand.gold)
                            Text(entry.lore).font(.system(size: 13, weight: .medium)).foregroundColor(Brand.textDim).lineSpacing(3)
                        }.frame(maxWidth: .infinity, alignment: .leading).panel()

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Base Stat Template").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                            ForEach(StatKind.allCases) { k in
                                StatBar(kind: k, value: entry.species.base(k), maxValue: 100)
                            }
                        }.panel()

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Signature Abilities").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                            ForEach(entry.species.signatureAbilities, id: \.self) { aid in
                                let ab = AbilityCatalog.by(id: aid)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(ab.name).font(.system(size: 13, weight: .bold)).foregroundColor(Brand.teal)
                                    Text(ab.desc).font(.system(size: 12)).foregroundColor(Brand.textDim)
                                }
                            }
                        }.frame(maxWidth: .infinity, alignment: .leading).panel()
                    } else {
                        VStack(spacing: 10) {
                            LockIcon(size: 36, color: Brand.textFaint)
                            Text("This entry has not been recorded yet. Encounter, hatch, or breed this variant to unlock its field notes.")
                                .font(.system(size: 13, weight: .medium)).foregroundColor(Brand.textDim)
                                .multilineTextAlignment(.center)
                        }.padding(.vertical, 20).frame(maxWidth: .infinity).panel()
                    }
                }
                .padding()
                .clampedContent()
            }
        }
        .navigationTitle("Codex Entry")
        .navigationBarTitleDisplayMode(.inline)
    }
}
