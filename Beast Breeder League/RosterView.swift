import SwiftUI

enum RosterSort: String, CaseIterable { case power = "Power", level = "Level", name = "Name", affinity = "Affinity" }

struct RosterView: View {
    @EnvironmentObject var store: GameStore
    @State private var sort: RosterSort = .power
    @State private var filterAffinity: Affinity? = nil
    @State private var showFavoritesOnly = false

    var filtered: [Beast] {
        var list = store.s.beasts
        if let a = filterAffinity { list = list.filter { $0.affinity == a } }
        if showFavoritesOnly { list = list.filter { $0.isFavorite } }
        switch sort {
        case .power: list.sort { $0.powerRating > $1.powerRating }
        case .level: list.sort { $0.level > $1.level }
        case .name: list.sort { $0.displayName < $1.displayName }
        case .affinity: list.sort { $0.affinity.rawValue < $1.affinity.rawValue }
        }
        return list
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                HStack {
                    ScreenHeader(title: "Roster", subtitle: "\(store.s.beasts.count)/\(store.s.stableCapacity) beasts")
                    Spacer()
                }

                // Sort
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Text("Sort").font(.system(size: 12, weight: .bold)).foregroundColor(Brand.textDim)
                        ForEach(RosterSort.allCases, id: \.self) { srt in
                            ChipButton(title: srt.rawValue, active: sort == srt) { sort = srt }
                        }
                    }
                }
                // Filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ChipButton(title: "All", active: filterAffinity == nil) { filterAffinity = nil }
                        ForEach(Affinity.allCases) { a in
                            ChipButton(title: a.rawValue, active: filterAffinity == a) {
                                filterAffinity = (filterAffinity == a) ? nil : a
                            }
                        }
                        ChipButton(title: "Favorites", active: showFavoritesOnly) { showFavoritesOnly.toggle() }
                    }
                }

                if filtered.isEmpty {
                    EmptyNote(text: "No beasts match your filters.")
                } else {
                    LazyVStack(spacing: 10) {
                        ForEach(filtered) { b in
                            NavigationLink(destination: BeastDetailView(beastID: b.id)) {
                                BeastRowCard(beast: b, trailing: AnyView(teamTag(b)))
                            }
                        }
                    }
                }
            }
            .padding()
            .clampedContent()
        }
        .background(ScreenBackground())
        .navigationBarHidden(true)
    }

    @ViewBuilder
    func teamTag(_ b: Beast) -> some View {
        if store.s.teamIDs.contains(b.id) {
            Text("TEAM").font(.system(size: 10, weight: .black, design: .rounded))
                .foregroundColor(Brand.bg)
                .padding(.horizontal, 6).padding(.vertical, 3)
                .background(Capsule().fill(Brand.teal))
        } else {
            ChevronRight()
        }
    }
}
