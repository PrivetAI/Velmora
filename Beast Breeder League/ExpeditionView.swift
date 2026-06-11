import SwiftUI

struct ExpeditionView: View {
    @EnvironmentObject var store: GameStore
    @State private var result: ExpeditionResult? = nil

    struct ExpeditionResult: Identifiable { let id = UUID(); let beast: Beast; let rare: Bool; let stored: Bool }

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                VStack(spacing: 16) {
                    HStack {
                        ScreenHeader(title: "Expeditions", subtitle: "Find new bloodlines")
                        Spacer()
                    }
                    ResourceHUD().frame(maxWidth: .infinity, alignment: .leading)

                    ForEach(BiomeData.all) { biome in biomeCard(biome) }
                }
                .padding()
                .clampedContent()
            }
        }
        .navigationTitle("Expeditions")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $result) { res in
            EncounterResultSheet(result: res) { result = nil }.environmentObject(store)
        }
    }

    func biomeCard(_ biome: Biome) -> some View {
        let unlocked = store.division.rawValue >= biome.unlockDivision.rawValue
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Circle().fill(biome.affinityFocus.color).frame(width: 14, height: 14)
                Text(biome.name).font(.system(size: 17, weight: .heavy, design: .rounded)).foregroundColor(Brand.text)
                Spacer()
                AffinityBadge(affinity: biome.affinityFocus, compact: true)
            }
            Text(biome.desc).font(.system(size: 12)).foregroundColor(Brand.textDim)

            // Known encounter species
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(biome.encounters.enumerated()), id: \.offset) { _, enc in
                        let sp = Bestiary.by(id: enc.speciesID)
                        VStack(spacing: 2) {
                            Circle().fill(sp.affinity.color.opacity(0.3)).frame(width: 30, height: 30)
                                .overlay(Text(sp.name.prefix(2)).font(.system(size: 11, weight: .bold)).foregroundColor(Brand.text))
                            Text(enc.isRare ? "Rare" : "Common").font(.system(size: 8, weight: .bold))
                                .foregroundColor(enc.isRare ? Brand.gold : Brand.textFaint)
                        }
                    }
                }
            }

            if unlocked {
                BigButton(title: store.s.coins >= biome.cost ? "Explore (\(biome.cost) coins)" : "Not enough coins",
                          enabled: store.s.coins >= biome.cost) {
                    if let (beast, rare) = store.runExpedition(biome) {
                        let stored = !(store.s.beasts.count >= store.s.stableCapacity && !store.s.beasts.contains(where: { $0.id == beast.id }))
                        result = ExpeditionResult(beast: beast, rare: rare, stored: store.s.beasts.contains(where: { $0.id == beast.id }))
                        _ = stored
                    }
                }
            } else {
                HStack {
                    LockIcon(size: 20, color: Brand.textFaint)
                    Text("Unlocks at \(biome.unlockDivision.name) division").font(.system(size: 13, weight: .semibold)).foregroundColor(Brand.textFaint)
                    Spacer()
                }.padding(.vertical, 6)
            }
        }
        .panel()
    }
}

struct EncounterResultSheet: View {
    @EnvironmentObject var store: GameStore
    let result: ExpeditionView.ExpeditionResult
    let onClose: () -> Void

    var body: some View {
        ZStack {
            ScreenBackground()
            VStack(spacing: 20) {
                Spacer()
                if result.rare {
                    Text("RARE ENCOUNTER!").font(.system(size: 16, weight: .black, design: .rounded)).foregroundColor(Brand.gold)
                }
                BeastPortrait(beast: result.beast, size: 150)
                VStack(spacing: 6) {
                    Text(result.beast.species.name).font(.system(size: 24, weight: .heavy, design: .rounded)).foregroundColor(Brand.text)
                    AffinityBadge(affinity: result.beast.affinity)
                    Text("Level \(result.beast.level)").font(.system(size: 14, weight: .semibold)).foregroundColor(Brand.textDim)
                    if result.beast.genotype.isPrime {
                        Text("PRIME VARIANT").font(.system(size: 13, weight: .black)).foregroundColor(Brand.gold)
                    }
                }
                if result.stored {
                    Text("Added to your stable.").font(.system(size: 13, weight: .medium)).foregroundColor(Brand.good)
                } else {
                    Text("Recorded in the Beastiary, but your stable is full so it was released.")
                        .font(.system(size: 13, weight: .medium)).foregroundColor(Brand.warn)
                        .multilineTextAlignment(.center).padding(.horizontal, 20)
                }
                Spacer()
                BigButton(title: "Continue") { onClose() }.padding(.horizontal, 24).padding(.bottom, 30)
                    .frame(maxWidth: 520)
            }
        }
    }
}
