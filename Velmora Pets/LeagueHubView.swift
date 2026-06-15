import SwiftUI

struct LeagueHubView: View {
    @EnvironmentObject var store: GameStore
    @State private var seasonToast: String? = nil

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                VStack(spacing: 16) {
                    HStack {
                        ScreenHeader(title: "League", subtitle: "Season \(store.s.season)")
                        Spacer()
                    }

                    // Current rank banner
                    HStack(spacing: 14) {
                        ChevronRankIcon(size: 40, color: Brand.gold, count: min(3, store.division.rawValue/2+1))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(store.division.name).font(.system(size: 22, weight: .heavy, design: .rounded)).foregroundColor(Brand.text)
                            Text("\(store.s.leaguePoints) LP").font(.system(size: 14, weight: .semibold)).foregroundColor(Brand.gold)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("Peak").font(.system(size: 11)).foregroundColor(Brand.textDim)
                            Text("\(store.s.peakLP)").font(.system(size: 16, weight: .bold)).foregroundColor(Brand.text)
                        }
                    }
                    .panel().overlay(RoundedRectangle(cornerRadius: 16).stroke(Brand.gold.opacity(0.4), lineWidth: 1.5))

                    // Division ladder
                    Text("Ranked Ladder").font(.system(size: 16, weight: .bold, design: .rounded)).foregroundColor(Brand.text).frame(maxWidth: .infinity, alignment: .leading)
                    ForEach(Division.allCases) { div in divisionRow(div) }

                    // Cups
                    NavigationLink(destination: CupListView()) {
                        HStack(spacing: 12) {
                            TrophyIcon(size: 30, color: Brand.gold)
                            VStack(alignment: .leading) {
                                Text("Cup Tournaments").font(.system(size: 15, weight: .bold)).foregroundColor(Brand.text)
                                Text("\(store.s.wonCupIDs.count)/\(CupData.all.count) won").font(.system(size: 12)).foregroundColor(Brand.textDim)
                            }
                            Spacer(); ChevronRight()
                        }.panel(14)
                    }

                    // End season
                    Button(action: {
                        let r = store.endSeason()
                        seasonToast = "Season ended! +\(r.coins) coins, +\(r.essence) essence"
                        DispatchQueue.main.asyncAfter(deadline: .now()+2.0) { seasonToast = nil }
                    }) {
                        VStack(spacing: 4) {
                            Text("End Season \(store.s.season)").font(.system(size: 15, weight: .bold, design: .rounded)).foregroundColor(Brand.bg)
                            Text("Claim rewards by peak rank (\(Division.forLP(store.s.peakLP).name)) & reset ladder")
                                .font(.system(size: 11)).foregroundColor(Brand.bg.opacity(0.8))
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 14)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Brand.gold))
                    }
                }
                .padding()
                .clampedContent()
            }
            if let t = seasonToast { VStack { Spacer(); Toast(text: t).padding(.bottom, 30) } }
        }
        .navigationBarHidden(true)
    }

    func divisionRow(_ div: Division) -> some View {
        let unlocked = store.s.peakLP >= div.entryThreshold
        let isCurrent = store.division == div
        return NavigationLink(destination: DivisionDetailView(division: div)) {
            HStack(spacing: 12) {
                ChevronRankIcon(size: 28, color: unlocked ? Brand.gold : Brand.textFaint, count: min(3, div.rawValue/2+1))
                VStack(alignment: .leading, spacing: 2) {
                    Text(div.name).font(.system(size: 15, weight: .bold, design: .rounded)).foregroundColor(unlocked ? Brand.text : Brand.textFaint)
                    Text("Entry \(div.entryThreshold) LP  •  \(LeagueData.opponents(in: div).count) rivals")
                        .font(.system(size: 11)).foregroundColor(Brand.textDim)
                }
                Spacer()
                if isCurrent {
                    Text("HERE").font(.system(size: 10, weight: .black)).foregroundColor(Brand.bg)
                        .padding(.horizontal, 6).padding(.vertical, 3).background(Capsule().fill(Brand.teal))
                } else if !unlocked {
                    LockIcon(size: 18, color: Brand.textFaint)
                } else {
                    ChevronRight()
                }
            }
            .panel(12)
        }
        .disabled(!unlocked)
    }
}

struct DivisionDetailView: View {
    @EnvironmentObject var store: GameStore
    let division: Division

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                VStack(spacing: 14) {
                    HStack {
                        ScreenHeader(title: division.name, subtitle: "\(LeagueData.opponents(in: division).count) ranked rivals")
                        Spacer()
                    }
                    ForEach(LeagueData.opponents(in: division)) { opp in opponentCard(opp) }
                }
                .padding()
                .clampedContent()
            }
        }
        .navigationTitle(division.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    func opponentCard(_ opp: OpponentTeam) -> some View {
        let defeated = store.s.defeatedOpponentIDs.contains(opp.id)
        return NavigationLink(destination: BattleSetupView(opponent: opp)) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(opp.trainerName).font(.system(size: 16, weight: .heavy, design: .rounded)).foregroundColor(Brand.text)
                        Text(opp.theme).font(.system(size: 12)).foregroundColor(Brand.textDim)
                    }
                    Spacer()
                    if defeated {
                        HStack(spacing: 3) { CheckIcon(size: 16); Text("Beaten").font(.system(size: 11, weight: .bold)).foregroundColor(Brand.good) }
                    }
                }
                HStack(spacing: 6) {
                    ForEach(Array(opp.speciesIDs.enumerated()), id: \.offset) { _, sid in
                        let sp = Bestiary.by(id: sid)
                        Circle().fill(sp.affinity.color.opacity(0.35)).frame(width: 26, height: 26)
                            .overlay(Text(sp.name.prefix(2)).font(.system(size: 10, weight: .bold)).foregroundColor(Brand.text))
                    }
                    Spacer()
                    Text("Lv \(opp.level)").font(.system(size: 12, weight: .bold)).foregroundColor(Brand.textDim)
                }
                HStack(spacing: 10) {
                    HStack(spacing: 3) { LPIcon(size: 13, color: Brand.gold); Text("\(opp.rewardLP)").font(.system(size: 12, weight: .bold)).foregroundColor(Brand.text) }
                    HStack(spacing: 3) { CoinIcon(size: 13); Text("\(opp.rewardCoins)").font(.system(size: 12, weight: .bold)).foregroundColor(Brand.text) }
                    if opp.field != .none {
                        Text(opp.field.label).font(.system(size: 10, weight: .bold)).foregroundColor(Brand.teal)
                            .padding(.horizontal, 6).padding(.vertical, 2).background(Capsule().fill(Brand.teal.opacity(0.15)))
                    }
                    Spacer()
                    ChevronRight()
                }
            }
            .panel()
        }
    }
}
