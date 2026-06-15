import SwiftUI

struct BattleSetupView: View {
    @EnvironmentObject var store: GameStore
    let opponent: OpponentTeam
    var cup: Cup? = nil
    var cupRound: Int = 0
    @State private var startBattle = false

    var eligible: Bool {
        guard let c = cup else { return !store.teamBeasts.isEmpty }
        return c.eligible(store.teamBeasts) && !store.teamBeasts.isEmpty
    }

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                VStack(spacing: 16) {
                    HStack {
                        ScreenHeader(title: "Battle Prep", subtitle: opponent.trainerName)
                        Spacer()
                    }

                    // Field
                    if opponent.field != .none {
                        HStack {
                            Text("Field Condition:").font(.system(size: 13, weight: .semibold)).foregroundColor(Brand.textDim)
                            Text(opponent.field.label).font(.system(size: 13, weight: .bold)).foregroundColor(Brand.teal)
                            if let bf = opponent.field.boostedAffinity {
                                Text("(+\(bf.rawValue))").font(.system(size: 12)).foregroundColor(bf.color)
                            }
                            Spacer()
                        }.panel(12)
                    }

                    // Opponent team
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Rival Team").font(.system(size: 14, weight: .bold)).foregroundColor(Brand.text)
                        let preview = opponent.buildTeam(seed: 42).members
                        ForEach(preview) { c in
                            HStack(spacing: 10) {
                                BeastPortrait(beast: c.beast, size: 44)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(c.beast.species.name).font(.system(size: 13, weight: .bold)).foregroundColor(Brand.text)
                                    HStack(spacing: 4) {
                                        AffinityBadge(affinity: c.beast.affinity, compact: true)
                                        Text("Lv \(c.beast.level)").font(.system(size: 11)).foregroundColor(Brand.textDim)
                                    }
                                }
                                Spacer()
                            }
                        }
                    }.panel()

                    // Your team
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Your Team (\(store.teamBeasts.count)/4)").font(.system(size: 14, weight: .bold)).foregroundColor(Brand.text)
                            Spacer()
                            NavigationLink(destination: RosterView()) {
                                Text("Edit in Roster").font(.system(size: 12, weight: .semibold)).foregroundColor(Brand.teal)
                            }
                        }
                        if store.teamBeasts.isEmpty {
                            EmptyNote(text: "Add beasts to your team from the Roster first.")
                        } else {
                            ForEach(store.teamBeasts) { b in
                                HStack(spacing: 10) {
                                    BeastPortrait(beast: b, size: 44)
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(b.displayName).font(.system(size: 13, weight: .bold)).foregroundColor(Brand.text)
                                        HStack(spacing: 4) {
                                            AffinityBadge(affinity: b.affinity, compact: true)
                                            Text("Lv \(b.level)").font(.system(size: 11)).foregroundColor(Brand.textDim)
                                            let eff = TypeChart.multiplier(attacker: b.affinity, defender: opponent.buildTeam(seed: 1).members.first!.beast.affinity)
                                            Text(TypeChart.label(eff)).font(.system(size: 10, weight: .bold))
                                                .foregroundColor(eff >= 1.15 ? Brand.good : (eff < 1.0 ? Brand.bad : Brand.textDim))
                                        }
                                    }
                                    Spacer()
                                }
                            }
                        }
                    }.panel()

                    if let c = cup, !c.eligible(store.teamBeasts) {
                        Text("Your team does not meet this cup's rule: \(c.rule.text)")
                            .font(.system(size: 12, weight: .semibold)).foregroundColor(Brand.bad)
                            .multilineTextAlignment(.center).padding(.horizontal)
                    }

                    NavigationLink(destination: BattleScreen(opponent: opponent, cup: cup, cupRound: cupRound), isActive: $startBattle) { EmptyView() }
                    BigButton(title: "Begin Battle", color: Brand.gold, enabled: eligible) { startBattle = true }
                }
                .padding()
                .clampedContent()
            }
        }
        .navigationTitle("Battle Prep")
        .navigationBarTitleDisplayMode(.inline)
    }
}
