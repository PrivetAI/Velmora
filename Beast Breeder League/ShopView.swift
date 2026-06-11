import SwiftUI

// MARK: - Shop: charms & stable upgrades
struct ShopView: View {
    @EnvironmentObject var store: GameStore
    @State private var toast: String? = nil

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                VStack(spacing: 16) {
                    HStack {
                        ScreenHeader(title: "Shop", subtitle: "Charms & stable upgrades")
                        Spacer()
                    }
                    ResourceHUD().frame(maxWidth: .infinity, alignment: .leading)

                    // Stable upgrades
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Stable Upgrades").font(.system(size: 16, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                        upgradeRow(
                            title: "Expand Stable",
                            detail: "Capacity \(store.s.stableCapacity) beasts, +4 per upgrade",
                            cost: store.stableUpgradeCost,
                            icon: AnyView(HomeIcon(size: 26, color: Brand.teal)),
                            canBuy: store.s.coins >= store.stableUpgradeCost
                        ) {
                            if store.buyStableUpgrade() { flash("Stable expanded to \(store.s.stableCapacity)!") }
                            else { flash("Not enough coins") }
                        }
                        upgradeRow(
                            title: "Add Incubator Slot",
                            detail: store.s.incubatorSlots >= 6
                                ? "Maximum 6 slots reached"
                                : "Slots \(store.s.incubatorSlots)/6, +1 per upgrade",
                            cost: store.incubatorUpgradeCost,
                            icon: AnyView(EggIcon(size: 26, color: Brand.gold, spots: Brand.teal)),
                            canBuy: store.s.coins >= store.incubatorUpgradeCost && store.s.incubatorSlots < 6
                        ) {
                            if store.buyIncubatorUpgrade() { flash("Incubator slot added!") }
                            else { flash(store.s.incubatorSlots >= 6 ? "Already at max slots" : "Not enough coins") }
                        }
                    }
                    .panel()

                    // Charms
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Battle Charms").font(.system(size: 16, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                        Text("Own a charm once, then equip it to any beast from its detail page.")
                            .font(.system(size: 11)).foregroundColor(Brand.textDim)
                        ForEach(ShopData.charms) { c in charmRow(c) }
                    }
                    .panel()
                }
                .padding()
                .clampedContent()
            }
            if let t = toast { VStack { Spacer(); Toast(text: t).padding(.bottom, 30) } }
        }
        .navigationTitle("Shop")
        .navigationBarTitleDisplayMode(.inline)
    }

    func upgradeRow(title: String, detail: String, cost: Int, icon: AnyView, canBuy: Bool, action: @escaping () -> Void) -> some View {
        HStack(spacing: 12) {
            icon.frame(width: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                Text(detail).font(.system(size: 11)).foregroundColor(Brand.textDim)
            }
            Spacer()
            Button(action: action) {
                HStack(spacing: 4) {
                    CoinIcon(size: 13)
                    Text("\(cost)").font(.system(size: 12, weight: .bold))
                        .foregroundColor(canBuy ? Brand.bg : Brand.textFaint)
                }
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Capsule().fill(canBuy ? Brand.gold : Brand.card))
            }
            .disabled(!canBuy)
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 12).fill(Brand.bgDeep.opacity(0.5)))
    }

    func charmRow(_ c: Charm) -> some View {
        let owned = store.s.ownedCharmIDs.contains(c.id)
        let canBuy = !owned && store.s.coins >= c.cost
        return HStack(spacing: 12) {
            ZStack {
                Circle().fill(c.stat == .hp || c.stat == .will ? Brand.gold.opacity(0.18) : Brand.teal.opacity(0.18))
                    .frame(width: 38, height: 38)
                Text(c.stat.rawValue).font(.system(size: 11, weight: .black, design: .rounded)).foregroundColor(Brand.teal)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(c.name).font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                Text(c.detail).font(.system(size: 11)).foregroundColor(Brand.textDim)
            }
            Spacer()
            if owned {
                HStack(spacing: 3) { CheckIcon(size: 14); Text("Owned").font(.system(size: 11, weight: .bold)).foregroundColor(Brand.good) }
            } else {
                Button(action: {
                    if store.buyCharm(c) { flash("\(c.name) purchased!") }
                    else { flash("Not enough coins") }
                }) {
                    HStack(spacing: 4) {
                        CoinIcon(size: 13)
                        Text("\(c.cost)").font(.system(size: 12, weight: .bold))
                            .foregroundColor(canBuy ? Brand.bg : Brand.textFaint)
                    }
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(Capsule().fill(canBuy ? Brand.teal : Brand.card))
                }
                .disabled(!canBuy)
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 12).fill(Brand.bgDeep.opacity(0.5)))
    }

    func flash(_ t: String) {
        toast = t
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { if toast == t { toast = nil } }
    }
}
