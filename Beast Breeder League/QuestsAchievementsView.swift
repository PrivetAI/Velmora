import SwiftUI

// MARK: - Quest log (8 storylines, 40 quests)
struct QuestsView: View {
    @EnvironmentObject var store: GameStore
    @State private var openStoryline: String? = nil
    @State private var toast: String? = nil

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                VStack(spacing: 14) {
                    HStack {
                        ScreenHeader(title: "Quests", subtitle: "\(store.s.claimedQuestIDs.count)/\(QuestData.all.count) completed")
                        Spacer()
                        ScrollIcon(size: 32, color: Brand.teal)
                    }
                    ForEach(QuestData.storylines(), id: \.self) { line in
                        storylineSection(line)
                    }
                }
                .padding()
                .clampedContent()
            }
            if let t = toast { VStack { Spacer(); Toast(text: t).padding(.bottom, 30) } }
        }
        .navigationTitle("Quests")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if openStoryline == nil {
                // open the first storyline with an unclaimed quest
                openStoryline = QuestData.storylines().first { line in
                    QuestData.all.contains { $0.storyline == line && !store.s.claimedQuestIDs.contains($0.id) }
                } ?? QuestData.storylines().first
            }
        }
    }

    func storylineSection(_ line: String) -> some View {
        let quests = QuestData.all.filter { $0.storyline == line }.sorted { $0.order < $1.order }
        let claimed = quests.filter { store.s.claimedQuestIDs.contains($0.id) }.count
        let isOpen = openStoryline == line
        return VStack(spacing: 10) {
            Button(action: { withAnimation { openStoryline = isOpen ? nil : line } }) {
                HStack(spacing: 10) {
                    ScrollIcon(size: 22, color: claimed == quests.count ? Brand.gold : Brand.teal)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(line).font(.system(size: 15, weight: .heavy, design: .rounded)).foregroundColor(Brand.text)
                        Text("\(claimed)/\(quests.count) quests").font(.system(size: 11)).foregroundColor(Brand.textDim)
                    }
                    Spacer()
                    if claimed == quests.count { CheckIcon(size: 16) }
                    ChevronRight().rotationEffect(.degrees(isOpen ? 90 : 0))
                }
            }
            if isOpen {
                ForEach(quests) { q in questRow(q) }
            }
        }
        .panel()
    }

    func questRow(_ q: Quest) -> some View {
        let claimed = store.s.claimedQuestIDs.contains(q.id)
        let progress = min(store.questProgress(q), q.target)
        let claimable = store.questClaimable(q)
        return VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(q.title).font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(claimed ? Brand.textFaint : Brand.text)
                    Text(q.detail).font(.system(size: 11)).foregroundColor(Brand.textDim)
                }
                Spacer()
                Text("\(progress)/\(q.target)")
                    .font(.system(size: 11, weight: .bold)).foregroundColor(claimable ? Brand.gold : Brand.textDim)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Brand.bgDeep)
                    Capsule().fill(claimed ? Brand.good : (claimable ? Brand.gold : Brand.teal))
                        .frame(width: max(2, geo.size.width * CGFloat(progress) / CGFloat(max(1, q.target))))
                }
            }.frame(height: 7)
            HStack(spacing: 8) {
                HStack(spacing: 3) { CoinIcon(size: 12); Text("\(q.rewardCoins)").font(.system(size: 11, weight: .bold)).foregroundColor(Brand.text) }
                HStack(spacing: 3) { EssenceIcon(size: 12); Text("\(q.rewardEssence)").font(.system(size: 11, weight: .bold)).foregroundColor(Brand.text) }
                if q.rewardLP > 0 {
                    HStack(spacing: 3) { LPIcon(size: 12, color: Brand.gold); Text("\(q.rewardLP)").font(.system(size: 11, weight: .bold)).foregroundColor(Brand.text) }
                }
                Spacer()
                if claimed {
                    HStack(spacing: 3) { CheckIcon(size: 13); Text("Claimed").font(.system(size: 11, weight: .bold)).foregroundColor(Brand.good) }
                } else if claimable {
                    Button(action: {
                        store.claimQuest(q)
                        toast = "Quest reward claimed!"
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { toast = nil }
                    }) {
                        Text("Claim").font(.system(size: 12, weight: .black, design: .rounded)).foregroundColor(Brand.bg)
                            .padding(.horizontal, 14).padding(.vertical, 6)
                            .background(Capsule().fill(Brand.gold))
                    }
                }
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 12).fill(Brand.bgDeep.opacity(0.5)))
    }
}

// MARK: - Achievements (28 medals)
struct AchievementsView: View {
    @EnvironmentObject var store: GameStore

    var unlockedCount: Int { AchievementData.all.filter { store.achievementUnlocked($0) }.count }

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                VStack(spacing: 14) {
                    HStack {
                        ScreenHeader(title: "Achievements", subtitle: "\(unlockedCount)/\(AchievementData.all.count) unlocked")
                        Spacer()
                        MedalIcon(size: 34)
                    }
                    LazyVStack(spacing: 10) {
                        ForEach(AchievementData.all) { a in achievementRow(a) }
                    }
                }
                .padding()
                .clampedContent()
            }
        }
        .navigationTitle("Achievements")
        .navigationBarTitleDisplayMode(.inline)
    }

    func achievementRow(_ a: Achievement) -> some View {
        let unlocked = store.achievementUnlocked(a)
        let progress = min(store.achievementProgress(a), a.target)
        return HStack(spacing: 12) {
            MedalIcon(size: 34, color: unlocked ? Brand.gold : Brand.textFaint)
                .opacity(unlocked ? 1.0 : 0.45)
            VStack(alignment: .leading, spacing: 3) {
                Text(a.name).font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(unlocked ? Brand.text : Brand.textDim)
                Text(a.detail).font(.system(size: 11)).foregroundColor(Brand.textDim)
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Brand.bgDeep)
                        Capsule().fill(unlocked ? Brand.gold : Brand.teal)
                            .frame(width: max(2, geo.size.width * CGFloat(progress) / CGFloat(max(1, a.target))))
                    }
                }.frame(height: 6)
            }
            Spacer()
            if unlocked {
                CheckIcon(size: 18)
            } else {
                Text("\(progress)/\(a.target)").font(.system(size: 11, weight: .bold)).foregroundColor(Brand.textFaint)
            }
        }
        .panel(12)
    }
}
