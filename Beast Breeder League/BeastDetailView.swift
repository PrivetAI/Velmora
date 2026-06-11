import SwiftUI

struct BeastDetailView: View {
    @EnvironmentObject var store: GameStore
    let beastID: UUID
    @State private var tab = 0   // 0 stats, 1 genotype, 2 moves, 3 lineage
    @State private var showRename = false
    @State private var nameField = ""
    @State private var showReleaseConfirm = false

    var beast: Beast? { store.beast(beastID) }

    var body: some View {
        ScrollView {
            if let b = beast {
                VStack(spacing: 16) {
                    header(b)
                    segPicker
                    Group {
                        switch tab {
                        case 0: statsSection(b)
                        case 1: genotypeSection(b)
                        case 2: movesSection(b)
                        default: LineageView(beast: b)
                        }
                    }
                }
                .padding()
                .clampedContent()
            } else {
                EmptyNote(text: "Beast not found.")
            }
        }
        .background(ScreenBackground())
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(beast?.displayName ?? "Beast")
        .alert("Rename Beast", isPresented: $showRename) {
            TextField("Nickname", text: $nameField)
            Button("Save") {
                if var b = beast { b.nickname = String(nameField.prefix(16)); store.updateBeast(b) }
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    func header(_ b: Beast) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                BeastPortrait(beast: b, size: 110)
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text(b.displayName).font(.system(size: 20, weight: .heavy, design: .rounded)).foregroundColor(Brand.text)
                        Button(action: { nameField = b.nickname; showRename = true }) {
                            Text("edit").font(.system(size: 11, weight: .semibold)).foregroundColor(Brand.teal)
                        }
                    }
                    Text(b.species.name).font(.system(size: 13, weight: .medium)).foregroundColor(Brand.textDim)
                    AffinityBadge(affinity: b.affinity)
                    HStack(spacing: 8) {
                        Text("Lv \(b.level)").font(.system(size: 13, weight: .bold)).foregroundColor(Brand.text)
                        Text("Gen \(b.generation)").font(.system(size: 12)).foregroundColor(Brand.textDim)
                        Text("PR \(b.powerRating)").font(.system(size: 12, weight: .bold)).foregroundColor(Brand.teal)
                    }
                }
                Spacer()
            }
            // XP bar
            if b.level < Beast.maxLevel {
                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text("XP").font(.system(size: 11, weight: .bold)).foregroundColor(Brand.textDim)
                        Spacer()
                        Text("\(b.xp)/\(b.xpToNext)").font(.system(size: 11)).foregroundColor(Brand.textDim)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Brand.bgDeep)
                            Capsule().fill(Brand.gold).frame(width: max(2, geo.size.width * CGFloat(b.xp)/CGFloat(max(1,b.xpToNext))))
                        }
                    }.frame(height: 8)
                }
            }
            // Action row
            HStack(spacing: 10) {
                Button(action: { store.toggleTeam(b.id) }) {
                    Text(store.s.teamIDs.contains(b.id) ? "On Team" : "Add to Team")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(store.s.teamIDs.contains(b.id) ? Brand.bg : Brand.text)
                        .frame(maxWidth: .infinity).padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 12).fill(store.s.teamIDs.contains(b.id) ? Brand.teal : Brand.card))
                }
                Button(action: { store.toggleFavorite(b.id) }) {
                    HStack(spacing: 4) {
                        LPIcon(size: 13, color: b.isFavorite ? Brand.gold : Brand.textDim)
                        Text("Fav")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(b.isFavorite ? Brand.gold : Brand.textDim)
                    }
                    .frame(width: 70).padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Brand.card))
                }
            }
        }
        .panel()
    }

    var segPicker: some View {
        HStack(spacing: 6) {
            ForEach(Array(["Stats","Genes","Moves","Lineage"].enumerated()), id: \.offset) { idx, t in
                Button(action: { tab = idx }) {
                    Text(t).font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(tab == idx ? Brand.bg : Brand.textDim)
                        .frame(maxWidth: .infinity).padding(.vertical, 9)
                        .background(RoundedRectangle(cornerRadius: 10).fill(tab == idx ? Brand.teal : Brand.card))
                }
            }
        }
    }

    func statsSection(_ b: Beast) -> some View {
        VStack(spacing: 14) {
            VStack(spacing: 10) {
                ForEach(StatKind.allCases) { k in
                    StatBar(kind: k, value: b.battleStat(k), maxValue: 240, grade: b.genotype.statGrade(k))
                }
                Divider().background(Brand.stroke)
                HStack {
                    Text("Total Stats").font(.system(size: 13, weight: .bold)).foregroundColor(Brand.textDim)
                    Spacer()
                    Text("\(b.statTotal)").font(.system(size: 16, weight: .heavy, design: .rounded)).foregroundColor(Brand.teal)
                }
                HStack {
                    Text("Max HP").font(.system(size: 13, weight: .bold)).foregroundColor(Brand.textDim)
                    Spacer()
                    Text("\(b.maxHP)").font(.system(size: 15, weight: .bold)).foregroundColor(Brand.text)
                }
            }
            .panel()

            // Abilities
            VStack(alignment: .leading, spacing: 8) {
                Text("Signature Abilities").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                ForEach(Array(b.signatureAbilityIDs.prefix(2).enumerated()), id: \.offset) { _, aid in
                    let ab = AbilityCatalog.by(id: aid)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(ab.name).font(.system(size: 13, weight: .bold)).foregroundColor(Brand.teal)
                        Text(ab.desc).font(.system(size: 12)).foregroundColor(Brand.textDim)
                    }
                }
            }.panel()

            // Charm
            charmSection(b)

            NavigationLink(destination: TrainView(beastID: b.id)) {
                actionRow("Training Grounds", "Nudge stats & teach moves", AnyView(ChartIcon(size: 26, color: Brand.gold)))
            }

            Button(action: { showReleaseConfirm = true }) {
                Text("Release Beast").font(.system(size: 13, weight: .bold)).foregroundColor(Brand.bad)
                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                    .background(RoundedRectangle(cornerRadius: 12).stroke(Brand.bad.opacity(0.5), lineWidth: 1))
            }
            // Attached here (not on the screen root) so it never collides with the rename alert.
            .alert("Release this beast?", isPresented: $showReleaseConfirm) {
                Button("Release", role: .destructive) { store.releaseBeast(beastID) }
                Button("Cancel", role: .cancel) {}
            } message: { Text("This permanently removes the beast from your stable.") }
        }
    }

    func charmSection(_ b: Beast) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Equipped Charm").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
            if let c = store.equippedCharm(for: b.id) {
                HStack {
                    VStack(alignment: .leading) {
                        Text(c.name).font(.system(size: 13, weight: .bold)).foregroundColor(Brand.gold)
                        Text(c.detail).font(.system(size: 12)).foregroundColor(Brand.textDim)
                    }
                    Spacer()
                    Button("Remove") { store.unequipCharm(from: b.id) }
                        .font(.system(size: 12, weight: .semibold)).foregroundColor(Brand.bad)
                }
            } else if store.s.ownedCharmIDs.isEmpty {
                Text("No charms owned. Buy some in the Shop.").font(.system(size: 12)).foregroundColor(Brand.textDim)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(store.s.ownedCharmIDs, id: \.self) { cid in
                            if let c = ShopData.charm(id: cid) {
                                Button(action: { store.equipCharm(cid, to: b.id) }) {
                                    VStack(spacing: 2) {
                                        Text(c.name).font(.system(size: 11, weight: .bold)).foregroundColor(Brand.text)
                                        Text(c.detail).font(.system(size: 10)).foregroundColor(Brand.textDim)
                                    }
                                    .padding(8).background(RoundedRectangle(cornerRadius: 10).fill(Brand.card))
                                }
                            }
                        }
                    }
                }
            }
        }.panel()
    }

    func genotypeSection(_ b: Beast) -> some View {
        VStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Appearance Genes").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                geneRow("Color", "\(alleleColorName(b.genotype.colorA)) / \(alleleColorName(b.genotype.colorB))", "Shows: \(alleleColorName(TraitAllele(value: b.genotype.phenotypeColor, dominance: 0)))")
                geneRow("Pattern", "\(GenePalette.patternName(b.genotype.patternA.value)) / \(GenePalette.patternName(b.genotype.patternB.value))", "Shows: \(GenePalette.patternName(b.genotype.phenotypePattern))")
            }.panel()

            VStack(alignment: .leading, spacing: 8) {
                Text("Stat Alleles").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                ForEach(StatKind.allCases) { k in
                    let pair = b.genotype.stats[k] ?? []
                    HStack {
                        Text(k.full).font(.system(size: 13, weight: .semibold)).foregroundColor(Brand.text).frame(width: 80, alignment: .leading)
                        Spacer()
                        ForEach(Array(pair.enumerated()), id: \.offset) { _, al in
                            Text(al.letter).font(.system(size: 13, weight: .black, design: .rounded))
                                .foregroundColor(gradeColor(al.grade))
                                .frame(width: 26, height: 26)
                                .background(Circle().fill(Brand.card))
                        }
                        Text("→ \(gradeLetter(b.genotype.statGrade(k)))").font(.system(size: 13, weight: .bold)).foregroundColor(Brand.teal).frame(width: 44)
                    }
                }
            }.panel()

            VStack(alignment: .leading, spacing: 8) {
                Text("Ability Loci").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                ForEach(0..<b.genotype.abilities.count, id: \.self) { i in
                    let exp = AbilityCatalog.by(id: b.genotype.expressedAbilityIDs[i])
                    let rec = AbilityCatalog.by(id: b.genotype.recessiveAbilityIDs[i])
                    HStack {
                        Text("Slot \(i+1)").font(.system(size: 12, weight: .bold)).foregroundColor(Brand.textDim).frame(width: 50, alignment: .leading)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(exp.name).font(.system(size: 13, weight: .bold)).foregroundColor(Brand.teal)
                            Text("recessive: \(rec.name)").font(.system(size: 11)).foregroundColor(Brand.textFaint)
                        }
                        Spacer()
                    }
                }
            }.panel()

            if b.genotype.isPrime {
                HStack {
                    EggIcon(size: 24, color: Brand.gold, spots: Brand.teal)
                    Text("Prime Variant — all stats surged (+1 grade, ×1.08).")
                        .font(.system(size: 13, weight: .bold)).foregroundColor(Brand.gold)
                }.panel().overlay(RoundedRectangle(cornerRadius: 16).stroke(Brand.gold.opacity(0.5), lineWidth: 1))
            }
        }
    }

    func alleleColorName(_ a: TraitAllele) -> String {
        let names = ["Rust","Azure","Olive","Violet","Amber","Slate"]
        return names[((a.value % names.count) + names.count) % names.count]
    }

    func geneRow(_ label: String,_ alleles: String,_ shows: String) -> some View {
        HStack {
            Text(label).font(.system(size: 13, weight: .semibold)).foregroundColor(Brand.text).frame(width: 70, alignment: .leading)
            VStack(alignment: .leading, spacing: 1) {
                Text(alleles).font(.system(size: 12, weight: .medium)).foregroundColor(Brand.textDim)
                Text(shows).font(.system(size: 11, weight: .bold)).foregroundColor(Brand.teal)
            }
            Spacer()
        }
    }

    func movesSection(_ b: Beast) -> some View {
        VStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Known Moves (\(b.knownMoves.count)/4)").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                if b.knownMoveObjects.isEmpty {
                    Text("No moves learned.").font(.system(size: 12)).foregroundColor(Brand.textDim)
                }
                ForEach(b.knownMoveObjects) { m in MoveCard(move: m) }
            }.panel()
            NavigationLink(destination: TrainView(beastID: b.id, startTab: 1)) {
                actionRow("Teach Moves", "Learn moves at your level", AnyView(SwordIcon(size: 26, color: Brand.teal)))
            }
        }
    }

    func actionRow(_ title: String,_ sub: String,_ icon: AnyView) -> some View {
        HStack(spacing: 14) {
            icon.frame(width: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 15, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                Text(sub).font(.system(size: 12)).foregroundColor(Brand.textDim)
            }
            Spacer()
            ChevronRight()
        }.panel(14)
    }
}

struct MoveCard: View {
    let move: Move
    var body: some View {
        HStack(spacing: 10) {
            Circle().fill(move.affinity.color).frame(width: 10, height: 10)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(move.name).font(.system(size: 13, weight: .bold)).foregroundColor(Brand.text)
                    if move.inflicts != .none {
                        Text(move.inflicts.label).font(.system(size: 9, weight: .bold))
                            .foregroundColor(Brand.bg).padding(.horizontal, 5).padding(.vertical, 1)
                            .background(Capsule().fill(Brand.warn))
                    }
                }
                Text(move.desc).font(.system(size: 11)).foregroundColor(Brand.textDim).lineLimit(1)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 1) {
                if move.isAttack { Text("PWR \(move.power)").font(.system(size: 11, weight: .bold)).foregroundColor(Brand.teal) }
                else { Text("Support").font(.system(size: 11, weight: .bold)).foregroundColor(Brand.gold) }
                Text("\(move.accuracy)%").font(.system(size: 10)).foregroundColor(Brand.textDim)
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 10).fill(Brand.bgDeep.opacity(0.6)))
    }
}
