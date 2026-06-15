import SwiftUI

// MARK: - Statistics
struct StatisticsView: View {
    @EnvironmentObject var store: GameStore

    var winRate: Int {
        let total = store.s.totalWins + store.s.totalLosses
        guard total > 0 else { return 0 }
        return Int((Double(store.s.totalWins) / Double(total) * 100).rounded())
    }

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                VStack(spacing: 16) {
                    HStack {
                        ScreenHeader(title: "Statistics", subtitle: "Your career in numbers")
                        Spacer()
                        ChartIcon(size: 32, color: Brand.teal)
                    }

                    section("League Career", [
                        ("Ranked wins", "\(store.s.totalWins)"),
                        ("Ranked losses", "\(store.s.totalLosses)"),
                        ("Win rate", "\(winRate)%"),
                        ("Current LP", "\(store.s.leaguePoints)"),
                        ("Peak LP", "\(store.s.peakLP)"),
                        ("Current division", store.division.name),
                        ("Season", "\(store.s.season)"),
                        ("Cups won", "\(store.s.wonCupIDs.count)/\(CupData.all.count)")
                    ])

                    section("Breeding Program", [
                        ("Beasts bred", "\(store.s.totalBred)"),
                        ("Eggs hatched", "\(store.s.totalHatched)"),
                        ("Prime variants owned", "\(store.primeCount)"),
                        ("Species owned", "\(store.ownedSpeciesCount)/30"),
                        ("Stable size", "\(store.s.beasts.count)/\(store.s.stableCapacity)"),
                        ("Training nudges", "\(store.s.totalTrainNudges)")
                    ])

                    section("Field Work", [
                        ("Expeditions completed", "\(store.s.totalExpeditions)"),
                        ("Rare beasts caught", "\(store.s.totalRareCaught)"),
                        ("Beastiary entries", "\(store.beastiaryDiscoveredCount)/\(BeastiaryData.entries.count)"),
                        ("Quests completed", "\(store.s.claimedQuestIDs.count)/\(QuestData.all.count)"),
                        ("Achievements", "\(AchievementData.all.filter { store.achievementUnlocked($0) }.count)/\(AchievementData.all.count)")
                    ])
                }
                .padding()
                .clampedContent()
            }
        }
        .navigationTitle("Statistics")
        .navigationBarTitleDisplayMode(.inline)
    }

    func section(_ title: String, _ rows: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.system(size: 15, weight: .bold, design: .rounded)).foregroundColor(Brand.gold)
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack {
                    Text(row.0).font(.system(size: 13, weight: .medium)).foregroundColor(Brand.textDim)
                    Spacer()
                    Text(row.1).font(.system(size: 13, weight: .heavy, design: .rounded)).foregroundColor(Brand.text)
                }
            }
        }
        .panel()
    }
}
