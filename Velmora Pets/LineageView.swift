import SwiftUI

// MARK: - 3-generation lineage tree
struct LineageView: View {
    @EnvironmentObject var store: GameStore
    let beast: Beast

    var body: some View {
        VStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Lineage").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                Text("Three generations of ancestry. Released ancestors appear as unknown.")
                    .font(.system(size: 11)).foregroundColor(Brand.textDim)
            }.frame(maxWidth: .infinity, alignment: .leading)

            // Gen 0 (this beast)
            lineageNode(beast, label: "This Beast")

            // Gen 1 (parents)
            let parents = beast.parentIDs.compactMap { store.beast($0) }
            if beast.parentIDs.isEmpty {
                Text("Foundation beast — no recorded parents.")
                    .font(.system(size: 12)).foregroundColor(Brand.textDim).padding(.vertical, 8)
            } else {
                connector
                Text("Parents").font(.system(size: 12, weight: .bold)).foregroundColor(Brand.textDim)
                HStack(spacing: 10) {
                    ForEach(0..<beast.parentIDs.count, id: \.self) { i in
                        if i < parents.count { lineageNodeCompact(parents[i]) }
                        else { unknownNode }
                    }
                }

                // Gen 2 (grandparents)
                let grandparents = parents.flatMap { $0.parentIDs }
                if !grandparents.isEmpty {
                    connector
                    Text("Grandparents").font(.system(size: 12, weight: .bold)).foregroundColor(Brand.textDim)
                    let gpBeasts = grandparents.map { store.beast($0) }
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach(0..<gpBeasts.count, id: \.self) { i in
                            if let gp = gpBeasts[i] { lineageNodeCompact(gp) }
                            else { unknownNode }
                        }
                    }
                }
            }
        }
        .panel()
    }

    func lineageNode(_ b: Beast, label: String) -> some View {
        HStack(spacing: 12) {
            BeastPortrait(beast: b, size: 64)
            VStack(alignment: .leading, spacing: 3) {
                Text(label).font(.system(size: 11, weight: .bold)).foregroundColor(Brand.gold)
                Text(b.displayName).font(.system(size: 14, weight: .bold)).foregroundColor(Brand.text)
                HStack(spacing: 6) {
                    AffinityBadge(affinity: b.affinity, compact: true)
                    Text("Lv \(b.level)").font(.system(size: 11)).foregroundColor(Brand.textDim)
                    if b.genotype.isPrime { Text("PRIME").font(.system(size: 9, weight: .black)).foregroundColor(Brand.gold) }
                }
            }
            Spacer()
        }
        .padding(10).background(RoundedRectangle(cornerRadius: 12).fill(Brand.bgDeep.opacity(0.5)))
    }

    func lineageNodeCompact(_ b: Beast) -> some View {
        VStack(spacing: 4) {
            BeastPortrait(beast: b, size: 50)
            Text(b.displayName).font(.system(size: 11, weight: .semibold)).foregroundColor(Brand.text).lineLimit(1)
            Text(b.species.name).font(.system(size: 9)).foregroundColor(Brand.textDim).lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(8).background(RoundedRectangle(cornerRadius: 10).fill(Brand.bgDeep.opacity(0.5)))
    }

    var unknownNode: some View {
        VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 10).fill(Brand.card).frame(width: 50, height: 50)
                .overlay(LockIcon(size: 24, color: Brand.textFaint))
            Text("Unknown").font(.system(size: 11)).foregroundColor(Brand.textFaint)
        }
        .frame(maxWidth: .infinity)
        .padding(8).background(RoundedRectangle(cornerRadius: 10).fill(Brand.bgDeep.opacity(0.3)))
    }

    var connector: some View {
        Rectangle().fill(Brand.stroke).frame(width: 2, height: 16)
    }
}
