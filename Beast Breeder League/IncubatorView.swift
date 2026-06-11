import SwiftUI

struct IncubatorView: View {
    @EnvironmentObject var store: GameStore
    @State private var toast: String? = nil

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                VStack(spacing: 16) {
                    HStack {
                        ScreenHeader(title: "Incubator", subtitle: "\(store.s.eggs.count)/\(store.s.incubatorSlots) slots")
                        Spacer()
                    }
                    HStack(spacing: 6) {
                        CoinIcon(size: 16)
                        Text("\(store.s.coins) coins  •  Each care action costs 20")
                            .font(.system(size: 12, weight: .semibold)).foregroundColor(Brand.textDim)
                        Spacer()
                    }

                    if store.s.eggs.isEmpty {
                        VStack(spacing: 10) {
                            EggIcon(size: 70, color: Brand.stroke, spots: Brand.card)
                            Text("No eggs incubating. Breed two beasts to create one.")
                                .font(.system(size: 14, weight: .medium)).foregroundColor(Brand.textDim)
                                .multilineTextAlignment(.center)
                        }.padding(.vertical, 30)
                    } else {
                        ForEach(store.s.eggs) { egg in eggCard(egg) }
                    }
                }
                .padding()
                .clampedContent()
            }
            if let t = toast { VStack { Spacer(); Toast(text: t).padding(.bottom, 30) } }
        }
        .navigationTitle("Incubator")
        .navigationBarTitleDisplayMode(.inline)
    }

    func eggCard(_ egg: BeastEgg) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 14) {
                ZStack {
                    EggIcon(size: 64, color: egg.ready ? Brand.gold : Brand.teal, spots: egg.ready ? Brand.teal : Brand.gold)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(egg.ready ? "Ready to Hatch!" : "Developing Egg")
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .foregroundColor(egg.ready ? Brand.gold : Brand.text)
                    Text("Affinity hint: \(egg.pendingBeast.affinity.rawValue)")
                        .font(.system(size: 12)).foregroundColor(Brand.textDim)
                    Text("Care \(egg.careProgress)/\(egg.careNeeded)")
                        .font(.system(size: 12, weight: .bold)).foregroundColor(Brand.teal)
                }
                Spacer()
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Brand.bgDeep)
                    Capsule().fill(egg.ready ? Brand.gold : Brand.teal)
                        .frame(width: geo.size.width * CGFloat(egg.careProgress)/CGFloat(max(1,egg.careNeeded)))
                }
            }.frame(height: 10)

            if egg.ready {
                BigButton(title: store.isStableFull ? "Stable Full — Free Space" : "Hatch", color: Brand.gold, enabled: !store.isStableFull) {
                    store.hatchEgg(egg.id)
                    flash("A new beast hatched!")
                }
            } else {
                Button(action: {
                    if store.s.coins >= 20 { store.careForEgg(egg.id); flash("Cared for the egg") }
                    else { flash("Not enough coins") }
                }) {
                    Text("Care for Egg (20 coins)")
                        .font(.system(size: 15, weight: .bold, design: .rounded)).foregroundColor(Brand.bg)
                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Brand.teal))
                }
            }
        }
        .panel()
    }

    func flash(_ t: String) {
        toast = t
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { if toast == t { toast = nil } }
    }
}
