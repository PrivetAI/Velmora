import SwiftUI

struct BreedingView: View {
    @EnvironmentObject var store: GameStore
    @State private var parentA: UUID? = nil
    @State private var parentB: UUID? = nil
    @State private var picking: Int? = nil   // 1 or 2
    @State private var toast: String? = nil

    var beastA: Beast? { parentA.flatMap { store.beast($0) } }
    var beastB: Beast? { parentB.flatMap { store.beast($0) } }

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                VStack(spacing: 16) {
                    HStack {
                        ScreenHeader(title: "Breeding", subtitle: "Engineer the meta")
                        Spacer()
                    }
                    HStack(spacing: 6) {
                        EssenceIcon(size: 16)
                        Text("\(store.s.essence) Essence  •  Cost \(store.breedCost) per pairing")
                            .font(.system(size: 12, weight: .semibold)).foregroundColor(Brand.textDim)
                        Spacer()
                    }

                    // Parent selectors
                    HStack(spacing: 12) {
                        parentSlot(beastA, idx: 1)
                        DNAIcon(size: 30, color: Brand.teal)
                        parentSlot(beastB, idx: 2)
                    }

                    if let a = beastA, let b = beastB, a.id != b.id {
                        InheritancePreview(p1: a, p2: b)

                        BigButton(title: store.canBreed(a, b) ? "Breed (\(store.breedCost) Essence)" : breedBlockReason(a, b),
                                  color: Brand.gold, enabled: store.canBreed(a, b)) {
                            store.breed(a, b)
                            flash("Egg created! Check the Incubator.")
                            parentA = nil; parentB = nil
                        }
                    } else {
                        VStack(spacing: 8) {
                            DNAIcon(size: 60, color: Brand.stroke)
                            Text("Select two different beasts to preview their offspring.")
                                .font(.system(size: 14, weight: .medium)).foregroundColor(Brand.textDim)
                                .multilineTextAlignment(.center)
                        }.padding(.vertical, 20)
                    }

                    NavigationLink(destination: IncubatorView()) {
                        HStack(spacing: 12) {
                            EggIcon(size: 30, color: Brand.gold, spots: Brand.teal)
                            VStack(alignment: .leading) {
                                Text("Incubator").font(.system(size: 15, weight: .bold)).foregroundColor(Brand.text)
                                Text("\(store.s.eggs.count)/\(store.s.incubatorSlots) eggs developing").font(.system(size: 12)).foregroundColor(Brand.textDim)
                            }
                            Spacer(); ChevronRight()
                        }.panel(14)
                    }
                }
                .padding()
                .clampedContent()
            }
            if let t = toast { VStack { Spacer(); Toast(text: t).padding(.bottom, 30) } }
        }
        .navigationBarHidden(true)
        .sheet(item: Binding(get: { picking.map { PickWrap(id: $0) } }, set: { picking = $0?.id })) { wrap in
            ParentPickerSheet(excluding: wrap.id == 1 ? parentB : parentA) { chosen in
                if wrap.id == 1 { parentA = chosen } else { parentB = chosen }
                picking = nil
            }
            .environmentObject(store)
        }
    }

    struct PickWrap: Identifiable { let id: Int }

    func breedBlockReason(_ a: Beast,_ b: Beast) -> String {
        if store.s.essence < store.breedCost { return "Not enough Essence" }
        if store.isIncubatorFull { return "Incubator full" }
        if store.isStableFull { return "Stable full" }
        return "Cannot breed"
    }

    func parentSlot(_ b: Beast?, idx: Int) -> some View {
        Button(action: { picking = idx }) {
            VStack(spacing: 6) {
                if let b = b {
                    BeastPortrait(beast: b, size: 84)
                    Text(b.displayName).font(.system(size: 12, weight: .bold)).foregroundColor(Brand.text).lineLimit(1)
                    Text("Lv \(b.level)").font(.system(size: 10)).foregroundColor(Brand.textDim)
                } else {
                    RoundedRectangle(cornerRadius: 16).fill(Brand.card).frame(width: 84, height: 84)
                        .overlay(PlusIcon(size: 28, color: Brand.textDim))
                    Text("Parent \(idx)").font(.system(size: 12, weight: .bold)).foregroundColor(Brand.textDim)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    func flash(_ t: String) {
        toast = t
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { if toast == t { toast = nil } }
    }
}

// MARK: - Parent picker sheet
struct ParentPickerSheet: View {
    @EnvironmentObject var store: GameStore
    let excluding: UUID?
    let onPick: (UUID) -> Void

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                VStack(spacing: 10) {
                    Text("Select a Parent").font(.system(size: 20, weight: .heavy, design: .rounded)).foregroundColor(Brand.text).padding(.top, 16)
                    ForEach(store.s.beasts.filter { $0.id != excluding }) { b in
                        Button(action: { onPick(b.id) }) { BeastRowCard(beast: b) }
                    }
                }
                .padding()
                .clampedContent()
            }
        }
    }
}

// MARK: - Inheritance preview (Punnett-style, probabilities sum to 100%)
struct InheritancePreview: View {
    let p1: Beast
    let p2: Beast

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Inheritance Preview").font(.system(size: 16, weight: .heavy, design: .rounded)).foregroundColor(Brand.gold)
            Text("Offspring outcome probabilities (each row sums to 100%).")
                .font(.system(size: 11)).foregroundColor(Brand.textDim)

            // Species
            HStack {
                Text("Species").font(.system(size: 13, weight: .bold)).foregroundColor(Brand.text).frame(width: 70, alignment: .leading)
                Text("50% \(p1.species.name)  •  50% \(p2.species.name)")
                    .font(.system(size: 12)).foregroundColor(Brand.textDim)
                Spacer()
            }

            Divider().background(Brand.stroke)

            // Stat grade distributions
            Text("Expressed Stat Grade").font(.system(size: 12, weight: .bold)).foregroundColor(Brand.text)
            ForEach(StatKind.allCases) { k in
                let dist = Breeding.statOutcomeDistribution(p1.genotype, p2.genotype, k)
                HStack(spacing: 6) {
                    Text(k.rawValue).font(.system(size: 12, weight: .bold)).foregroundColor(Brand.textDim).frame(width: 36, alignment: .leading)
                    ForEach(Array(dist.enumerated()), id: \.offset) { _, d in
                        HStack(spacing: 3) {
                            Text(gradeLetter(d.grade)).font(.system(size: 12, weight: .black, design: .rounded)).foregroundColor(gradeColor(d.grade))
                            Text("\(Int(d.prob*100))%").font(.system(size: 11, weight: .semibold)).foregroundColor(Brand.text)
                        }
                        .padding(.horizontal, 6).padding(.vertical, 3)
                        .background(Capsule().fill(Brand.bgDeep))
                    }
                    Spacer()
                }
            }

            Divider().background(Brand.stroke)

            // Color distribution
            let cdist = Breeding.colorOutcomeDistribution(p1.genotype, p2.genotype)
            HStack(spacing: 6) {
                Text("Color").font(.system(size: 12, weight: .bold)).foregroundColor(Brand.textDim).frame(width: 50, alignment: .leading)
                ForEach(Array(cdist.enumerated()), id: \.offset) { _, d in
                    HStack(spacing: 4) {
                        Circle().fill(GenePalette.color(d.value)).frame(width: 12, height: 12)
                        Text("\(Int(d.prob*100))%").font(.system(size: 11, weight: .semibold)).foregroundColor(Brand.text)
                    }
                    .padding(.horizontal, 6).padding(.vertical, 3).background(Capsule().fill(Brand.bgDeep))
                }
                Spacer()
            }

            // Ability slot 1 distribution
            let adist = Breeding.abilityOutcomeDistribution(p1.genotype, p2.genotype, slot: 0)
            if !adist.isEmpty {
                HStack(spacing: 6) {
                    Text("Ability").font(.system(size: 12, weight: .bold)).foregroundColor(Brand.textDim).frame(width: 50, alignment: .leading)
                    VStack(alignment: .leading, spacing: 3) {
                        ForEach(Array(adist.enumerated()), id: \.offset) { _, d in
                            Text("\(Int(d.prob*100))% \(AbilityCatalog.by(id: d.abilityID).name)")
                                .font(.system(size: 11, weight: .semibold)).foregroundColor(Brand.teal)
                        }
                    }
                    Spacer()
                }
            }

            // Prime chance
            HStack {
                EggIcon(size: 16, color: Brand.gold, spots: Brand.teal)
                Text("Prime chance: \(String(format: "%.1f", Breeding.primePercent*100))% (1 in 64) — surges all stats.")
                    .font(.system(size: 11, weight: .bold)).foregroundColor(Brand.gold)
            }
            Text("A small mutation chance per locus may shift any gene.")
                .font(.system(size: 10)).foregroundColor(Brand.textFaint)
        }
        .panel()
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Brand.gold.opacity(0.35), lineWidth: 1))
    }
}
