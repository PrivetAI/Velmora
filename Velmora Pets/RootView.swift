import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: GameStore
    @State private var selectedTab = 0
    @State private var showOnboarding = false

    var body: some View {
        ZStack {
            ScreenBackground()
            VStack(spacing: 0) {
                Group {
                    switch selectedTab {
                    case 0: NavigationView { StableHomeView(selectedTab: $selectedTab) }.navigationViewStyle(StackNavigationViewStyle())
                    case 1: NavigationView { RosterView() }.navigationViewStyle(StackNavigationViewStyle())
                    case 2: NavigationView { BreedingView() }.navigationViewStyle(StackNavigationViewStyle())
                    case 3: NavigationView { LeagueHubView() }.navigationViewStyle(StackNavigationViewStyle())
                    default: NavigationView { MoreMenuView() }.navigationViewStyle(StackNavigationViewStyle())
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                tabBar
            }
        }
        .onAppear {
            if !store.s.onboardingDone { showOnboarding = true }
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingView {
                store.s.onboardingDone = true
                store.save()
                showOnboarding = false
            }
            .environmentObject(store)
        }
    }

    var tabBar: some View {
        HStack(spacing: 0) {
            tabButton(0, "Stable", AnyView(HomeIcon(size: 22, color: tint(0))))
            tabButton(1, "Roster", AnyView(PawIcon(size: 22, color: tint(1))))
            tabButton(2, "Breed", AnyView(DNAIcon(size: 22, color: tint(2))))
            tabButton(3, "League", AnyView(TrophyIcon(size: 22, color: tint(3))))
            tabButton(4, "More", AnyView(GearIcon(size: 22, color: tint(4))))
        }
        .padding(.top, 8).padding(.bottom, 4)
        .background(Brand.bgDeep.edgesIgnoringSafeArea(.bottom))
        .overlay(Rectangle().fill(Brand.stroke.opacity(0.4)).frame(height: 1), alignment: .top)
    }

    func tint(_ i: Int) -> Color { selectedTab == i ? Brand.teal : Brand.textFaint }

    func tabButton(_ i: Int, _ label: String, _ icon: AnyView) -> some View {
        Button(action: { selectedTab = i }) {
            VStack(spacing: 4) {
                icon.frame(height: 24)
                Text(label).font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundColor(tint(i))
            }
            .frame(maxWidth: .infinity)
        }
    }
}
