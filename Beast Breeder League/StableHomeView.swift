import SwiftUI

struct StableHomeView: View {
    @EnvironmentObject var store: GameStore
    @Binding var selectedTab: Int

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Header + HUD
                HStack(alignment: .top) {
                    ScreenHeader(title: "Beast Breeder League", subtitle: "Season \(store.s.season)")
                    Spacer()
                }
                ResourceHUD().frame(maxWidth: .infinity, alignment: .leading)

                // Rank card
                rankCard

                // Team preview
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Your Team").font(.system(size: 17, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                        Spacer()
                        Text("\(store.teamBeasts.count)/4").font(.system(size: 13, weight: .semibold)).foregroundColor(Brand.textDim)
                    }
                    if store.teamBeasts.isEmpty {
                        EmptyNote(text: "No beasts on your team. Visit the Roster to add some.")
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(store.teamBeasts) { b in
                                    VStack(spacing: 6) {
                                        BeastPortrait(beast: b, size: 76)
                                        Text(b.displayName).font(.system(size: 11, weight: .semibold)).foregroundColor(Brand.text).lineLimit(1)
                                        Text("Lv \(b.level)").font(.system(size: 10)).foregroundColor(Brand.textDim)
                                    }
                                    .frame(width: 80)
                                }
                            }
                        }
                    }
                }
                .panel()

                // Quick actions
                VStack(spacing: 10) {
                    quickAction("Enter Ranked Ladder", "Climb the season", AnyView(SwordIcon(size: 26, color: Brand.gold))) { selectedTab = 3 }
                    quickAction("Breed a Champion", "Engineer the meta", AnyView(DNAIcon(size: 26, color: Brand.teal))) { selectedTab = 2 }
                    NavigationLink(destination: ExpeditionView()) {
                        actionRow("Go on Expedition", "Find new bloodlines", AnyView(MapIcon(size: 26, color: Brand.teal)))
                    }
                    NavigationLink(destination: IncubatorView()) {
                        actionRow("Incubator", "\(store.s.eggs.count) egg(s) developing", AnyView(EggIcon(size: 26, color: Brand.gold, spots: Brand.teal)))
                    }
                }

                // Stable stats summary
                statsSummary
            }
            .padding()
            .clampedContent()
        }
        .background(ScreenBackground())
        .navigationBarHidden(true)
    }

    var rankCard: some View {
        HStack(spacing: 14) {
            ChevronRankIcon(size: 44, color: Brand.gold, count: min(3, store.division.rawValue/2 + 1))
            VStack(alignment: .leading, spacing: 3) {
                Text(store.division.name + " Division")
                    .font(.system(size: 20, weight: .heavy, design: .rounded)).foregroundColor(Brand.text)
                Text("\(store.s.leaguePoints) LP   •   Peak \(store.s.peakLP)")
                    .font(.system(size: 13, weight: .semibold)).foregroundColor(Brand.textDim)
            }
            Spacer()
        }
        .panel()
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Brand.gold.opacity(0.4), lineWidth: 1.5))
    }

    var statsSummary: some View {
        HStack(spacing: 10) {
            miniStat("\(store.s.beasts.count)", "Beasts")
            miniStat("\(store.s.totalWins)", "Wins")
            miniStat("\(store.beastiaryDiscoveredCount)", "Codex")
            miniStat("\(store.s.wonCupIDs.count)", "Cups")
        }
    }
    func miniStat(_ v: String,_ l: String) -> some View {
        VStack(spacing: 3) {
            Text(v).font(.system(size: 20, weight: .heavy, design: .rounded)).foregroundColor(Brand.teal)
            Text(l).font(.system(size: 11, weight: .medium)).foregroundColor(Brand.textDim)
        }
        .frame(maxWidth: .infinity).panel(12)
    }

    func quickAction(_ title: String,_ sub: String,_ icon: AnyView,_ act: @escaping () -> Void) -> some View {
        Button(action: act) { actionRow(title, sub, icon) }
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
        }
        .panel(14)
    }
}

// Helper to clamp content width inline (iPad safe).
struct ClampedContent: ViewModifier {
    func body(content: Content) -> some View {
        HStack {
            Spacer(minLength: 0)
            content.frame(maxWidth: 600)
            Spacer(minLength: 0)
        }
    }
}
extension View {
    func clampedContent() -> some View { modifier(ClampedContent()) }
}
