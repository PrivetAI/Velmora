import SwiftUI

// MARK: - Post-battle result (ranked & cup)
struct BattleResultView: View {
    @EnvironmentObject var store: GameStore
    let won: Bool
    let opponent: OpponentTeam
    var cup: Cup? = nil
    var cupRound: Int = 0
    let onDone: () -> Void

    var isCupFinal: Bool {
        guard let c = cup else { return false }
        return cupRound >= c.opponentIDs.count - 1
    }

    var body: some View {
        ZStack {
            ScreenBackground()
            VStack(spacing: 22) {
                Spacer()

                if won {
                    TrophyIcon(size: 90, color: Brand.gold)
                    Text(cup == nil ? "Victory!" : (isCupFinal ? "Cup Champion!" : "Round Won!"))
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundColor(Brand.gold)
                } else {
                    SwordIcon(size: 80, color: Brand.textFaint)
                    Text("Defeat")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundColor(Brand.textDim)
                }

                Text(won ? "You defeated \(opponent.trainerName)." : "\(opponent.trainerName) bested your stable this time.")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Brand.textDim)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)

                rewardsPanel

                Spacer()

                BigButton(title: "Continue", color: won ? Brand.gold : Brand.teal) { onDone() }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 30)
                    .frame(maxWidth: 520)
            }
            .frame(maxWidth: .infinity)
        }
    }

    @ViewBuilder
    var rewardsPanel: some View {
        VStack(spacing: 10) {
            if let c = cup {
                if won && isCupFinal {
                    rewardRow(AnyView(TrophyIcon(size: 18, color: Brand.gold)), "\(c.trophyName) earned")
                    rewardRow(AnyView(CoinIcon(size: 16)), "+\(c.rewardCoins) coins")
                    rewardRow(AnyView(EssenceIcon(size: 16)), "+\(c.rewardEssence) essence")
                    rewardRow(AnyView(LPIcon(size: 16, color: Brand.gold)), "+\(c.rewardLP) LP")
                } else if won {
                    rewardRow(AnyView(CoinIcon(size: 16)), "+120 coins — advance to round \(cupRound + 2)")
                    rewardRow(AnyView(ChevronRankIcon(size: 16, color: Brand.teal, count: 1)), "Team gained experience")
                } else {
                    rewardRow(AnyView(XIcon(size: 16, color: Brand.bad)), "Bracket reset — start the cup again")
                }
            } else {
                if won {
                    rewardRow(AnyView(LPIcon(size: 16, color: Brand.gold)), "+\(opponent.rewardLP) League Points")
                    rewardRow(AnyView(CoinIcon(size: 16)), "+\(opponent.rewardCoins) coins")
                    rewardRow(AnyView(ChevronRankIcon(size: 16, color: Brand.teal, count: 1)), "Team gained experience")
                } else {
                    rewardRow(AnyView(LPIcon(size: 16, color: Brand.textFaint)), "-8 League Points")
                }
                HStack {
                    Text("Current rank").font(.system(size: 13, weight: .semibold)).foregroundColor(Brand.textDim)
                    Spacer()
                    Text("\(store.division.name)  •  \(store.s.leaguePoints) LP")
                        .font(.system(size: 13, weight: .bold)).foregroundColor(Brand.text)
                }
            }
        }
        .panel()
        .padding(.horizontal, 24)
        .frame(maxWidth: 520)
    }

    func rewardRow(_ icon: AnyView, _ text: String) -> some View {
        HStack(spacing: 8) {
            icon
            Text(text).font(.system(size: 14, weight: .semibold)).foregroundColor(Brand.text)
            Spacer()
        }
    }
}
