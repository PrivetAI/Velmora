import SwiftUI

// MARK: - Cup tournaments list
struct CupListView: View {
    @EnvironmentObject var store: GameStore

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                VStack(spacing: 14) {
                    HStack {
                        ScreenHeader(title: "Cup Tournaments", subtitle: "Themed brackets, real trophies")
                        Spacer()
                    }
                    ForEach(CupData.all) { cup in cupCard(cup) }
                }
                .padding()
                .clampedContent()
            }
        }
        .navigationTitle("Cups")
        .navigationBarTitleDisplayMode(.inline)
    }

    func cupCard(_ cup: Cup) -> some View {
        let won = store.s.wonCupIDs.contains(cup.id)
        let progress = store.cupRound(cup)
        return NavigationLink(destination: CupBracketView(cup: cup)) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    TrophyIcon(size: 28, color: won ? Brand.gold : Brand.textFaint)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(cup.name).font(.system(size: 16, weight: .heavy, design: .rounded)).foregroundColor(Brand.text)
                        Text(cup.theme).font(.system(size: 12)).foregroundColor(Brand.textDim)
                    }
                    Spacer()
                    if won {
                        HStack(spacing: 3) { CheckIcon(size: 15); Text("Won").font(.system(size: 11, weight: .bold)).foregroundColor(Brand.good) }
                    } else if progress > 0 {
                        Text("Round \(progress + 1)/\(cup.opponentIDs.count)")
                            .font(.system(size: 11, weight: .bold)).foregroundColor(Brand.teal)
                    } else {
                        ChevronRight()
                    }
                }
                Text(cup.rule.text).font(.system(size: 11, weight: .medium)).foregroundColor(Brand.textFaint)
                HStack(spacing: 10) {
                    HStack(spacing: 3) { CoinIcon(size: 13); Text("\(cup.rewardCoins)").font(.system(size: 12, weight: .bold)).foregroundColor(Brand.text) }
                    HStack(spacing: 3) { EssenceIcon(size: 13); Text("\(cup.rewardEssence)").font(.system(size: 12, weight: .bold)).foregroundColor(Brand.text) }
                    HStack(spacing: 3) { LPIcon(size: 13, color: Brand.gold); Text("\(cup.rewardLP)").font(.system(size: 12, weight: .bold)).foregroundColor(Brand.text) }
                    Spacer()
                    Text(cup.trophyName).font(.system(size: 11, weight: .bold)).foregroundColor(won ? Brand.gold : Brand.textDim)
                }
            }
            .panel()
        }
    }
}

// MARK: - Cup bracket (sequential rounds)
struct CupBracketView: View {
    @EnvironmentObject var store: GameStore
    let cup: Cup

    var rounds: [OpponentTeam] { cup.opponentIDs.compactMap { LeagueData.by(id: $0) } }
    var currentRound: Int { store.cupRound(cup) }
    var alreadyWon: Bool { store.s.wonCupIDs.contains(cup.id) }
    var teamEligible: Bool { cup.eligible(store.teamBeasts) && !store.teamBeasts.isEmpty }

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                VStack(spacing: 16) {
                    HStack {
                        ScreenHeader(title: cup.name, subtitle: cup.theme)
                        Spacer()
                        TrophyIcon(size: 36, color: alreadyWon ? Brand.gold : Brand.textFaint)
                    }

                    // Rule banner
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Cup Rule").font(.system(size: 13, weight: .bold, design: .rounded)).foregroundColor(Brand.gold)
                        Text(cup.rule.text).font(.system(size: 13, weight: .medium)).foregroundColor(Brand.text)
                        if !teamEligible {
                            Text(store.teamBeasts.isEmpty
                                 ? "You need at least one beast on your team."
                                 : "Your current team does not satisfy this rule. Adjust it in the Roster.")
                                .font(.system(size: 12, weight: .semibold)).foregroundColor(Brand.bad)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .panel()
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Brand.gold.opacity(0.35), lineWidth: 1))

                    if alreadyWon {
                        HStack(spacing: 10) {
                            MedalIcon(size: 30)
                            Text("\(cup.trophyName) is in your trophy hall. You may run the bracket again for glory (no repeat rewards).")
                                .font(.system(size: 12, weight: .semibold)).foregroundColor(Brand.textDim)
                        }.panel(12)
                    }

                    // Bracket rounds
                    Text("Bracket").font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(Brand.text).frame(maxWidth: .infinity, alignment: .leading)
                    ForEach(Array(rounds.enumerated()), id: \.offset) { idx, opp in
                        roundRow(idx: idx, opp: opp)
                    }

                    Text("Lose any round and the bracket resets to round 1.")
                        .font(.system(size: 11)).foregroundColor(Brand.textFaint)
                }
                .padding()
                .clampedContent()
            }
        }
        .navigationTitle(cup.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    func roundRow(idx: Int, opp: OpponentTeam) -> some View {
        let done = idx < currentRound
        let isNext = idx == currentRound
        let names = ["Round 1", "Round 2", "Final"]
        let label = idx < names.count ? names[idx] : "Round \(idx + 1)"

        if isNext && teamEligible {
            NavigationLink(destination: BattleSetupView(opponent: opp, cup: cup, cupRound: idx)) {
                roundContent(label: label, opp: opp, done: done, isNext: isNext)
            }
        } else {
            roundContent(label: label, opp: opp, done: done, isNext: isNext)
                .opacity(isNext ? 1.0 : (done ? 0.9 : 0.55))
        }
    }

    func roundContent(label: String, opp: OpponentTeam, done: Bool, isNext: Bool) -> some View {
        HStack(spacing: 12) {
            VStack(spacing: 2) {
                Text(label).font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundColor(isNext ? Brand.bg : Brand.textDim)
                    .padding(.horizontal, 7).padding(.vertical, 3)
                    .background(Capsule().fill(isNext ? Brand.gold : Brand.card))
            }
            .frame(width: 64)
            VStack(alignment: .leading, spacing: 2) {
                Text(opp.trainerName).font(.system(size: 15, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                Text("\(opp.theme)  •  Lv \(opp.level)").font(.system(size: 11)).foregroundColor(Brand.textDim)
            }
            Spacer()
            if done {
                CheckIcon(size: 18)
            } else if isNext {
                HStack(spacing: 4) {
                    SwordIcon(size: 16, color: Brand.gold)
                    Text("Fight").font(.system(size: 12, weight: .bold)).foregroundColor(Brand.gold)
                }
            } else {
                LockIcon(size: 16, color: Brand.textFaint)
            }
        }
        .panel(12)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(isNext ? Brand.gold.opacity(0.5) : Color.clear, lineWidth: 1.5))
    }
}
