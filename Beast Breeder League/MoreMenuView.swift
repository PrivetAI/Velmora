import SwiftUI

// MARK: - More tab: hub for codex, quests, shop, medals, stats, settings
struct MoreMenuView: View {
    @EnvironmentObject var store: GameStore

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                HStack {
                    ScreenHeader(title: "More", subtitle: "Codex, progress & settings")
                    Spacer()
                }

                NavigationLink(destination: BeastiaryView()) {
                    menuRow("Beastiary", "\(store.beastiaryDiscoveredCount)/\(BeastiaryData.entries.count) entries recorded",
                            AnyView(BookIcon(size: 28, color: Brand.teal)))
                }
                NavigationLink(destination: QuestsView()) {
                    menuRow("Quests", "\(store.s.claimedQuestIDs.count)/\(QuestData.all.count) completed",
                            AnyView(ScrollIcon(size: 28, color: Brand.teal)))
                }
                NavigationLink(destination: ShopView()) {
                    menuRow("Shop", "Charms & stable upgrades",
                            AnyView(CoinIcon(size: 28)))
                }
                NavigationLink(destination: AchievementsView()) {
                    menuRow("Achievements", "\(AchievementData.all.filter { store.achievementUnlocked($0) }.count)/\(AchievementData.all.count) unlocked",
                            AnyView(MedalIcon(size: 28)))
                }
                NavigationLink(destination: StatisticsView()) {
                    menuRow("Statistics", "Your career in numbers",
                            AnyView(ChartIcon(size: 28, color: Brand.teal)))
                }
                NavigationLink(destination: SettingsView()) {
                    menuRow("Settings", "Sound, haptics, privacy & reset",
                            AnyView(GearIcon(size: 28, color: Brand.textDim)))
                }
            }
            .padding()
            .clampedContent()
        }
        .background(ScreenBackground())
        .navigationBarHidden(true)
    }

    func menuRow(_ title: String, _ sub: String, _ icon: AnyView) -> some View {
        HStack(spacing: 14) {
            icon.frame(width: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 15, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                Text(sub).font(.system(size: 12)).foregroundColor(Brand.textDim)
            }
            Spacer()
            ChevronRight()
        }
        .panel(14)
    }
}

// MARK: - Settings
struct SettingsView: View {
    @EnvironmentObject var store: GameStore
    @State private var showResetConfirm = false
    @State private var showPrivacy = false

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                VStack(spacing: 16) {
                    HStack {
                        ScreenHeader(title: "Settings", subtitle: "Beast Breeder League")
                        Spacer()
                    }

                    // Preferences
                    VStack(spacing: 12) {
                        toggleRow("Sound Effects", isOn: store.s.soundOn) {
                            store.s.soundOn.toggle(); store.save()
                        }
                        Rectangle().fill(Brand.stroke.opacity(0.4)).frame(height: 1)
                        toggleRow("Haptic Feedback", isOn: store.s.hapticsOn) {
                            store.s.hapticsOn.toggle(); store.save()
                        }
                    }
                    .panel()

                    // Privacy
                    Button(action: { showPrivacy = true }) {
                        HStack(spacing: 14) {
                            LockIcon(size: 24, color: Brand.teal).frame(width: 36)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Privacy Policy").font(.system(size: 15, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                                Text("View our policy in the built-in browser").font(.system(size: 12)).foregroundColor(Brand.textDim)
                            }
                            Spacer()
                            ChevronRight()
                        }
                        .panel(14)
                    }

                    // Danger zone
                    Button(action: { showResetConfirm = true }) {
                        HStack(spacing: 14) {
                            XIcon(size: 22, color: Brand.bad).frame(width: 36)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Reset All Progress").font(.system(size: 15, weight: .bold, design: .rounded)).foregroundColor(Brand.bad)
                                Text("Erase your stable, ranks and codex").font(.system(size: 12)).foregroundColor(Brand.textDim)
                            }
                            Spacer()
                        }
                        .panel(14)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Brand.bad.opacity(0.4), lineWidth: 1))
                    }

                    Text("Version 1.0")
                        .font(.system(size: 12, weight: .medium)).foregroundColor(Brand.textFaint)
                        .padding(.top, 10)
                }
                .padding()
                .clampedContent()
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Reset all progress?", isPresented: $showResetConfirm) {
            Button("Reset Everything", role: .destructive) { store.resetProgress() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This permanently erases your beasts, league rank, trophies, quests and Beastiary. This cannot be undone.")
        }
        .sheet(isPresented: $showPrivacy) {
            BeastBreederWebPanel(urlString: "https://example.com")
                .edgesIgnoringSafeArea(.bottom)
                .background(Color.black.ignoresSafeArea())
        }
    }

    func toggleRow(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        HStack {
            Text(title).font(.system(size: 15, weight: .semibold, design: .rounded)).foregroundColor(Brand.text)
            Spacer()
            Button(action: action) {
                ZStack(alignment: isOn ? .trailing : .leading) {
                    Capsule()
                        .fill(isOn ? Brand.teal : Brand.bgDeep)
                        .frame(width: 52, height: 30)
                        .overlay(Capsule().stroke(Brand.stroke.opacity(0.5), lineWidth: 1))
                    Circle()
                        .fill(Brand.text)
                        .frame(width: 24, height: 24)
                        .padding(3)
                }
                .animation(.easeInOut(duration: 0.15), value: isOn)
            }
        }
    }
}
