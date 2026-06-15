import SwiftUI

struct TrainView: View {
    @EnvironmentObject var store: GameStore
    let beastID: UUID
    var startTab: Int = 0
    @State private var tab = 0
    @State private var toast: String? = nil

    var beast: Beast? { store.beast(beastID) }

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                if let b = beast {
                    VStack(spacing: 16) {
                        HStack(spacing: 6) {
                            Button(action: { tab = 0 }) { segLabel("Train Stats", tab == 0) }
                            Button(action: { tab = 1 }) { segLabel("Teach Moves", tab == 1) }
                        }
                        if tab == 0 { trainStats(b) } else { teachMoves(b) }
                    }
                    .padding()
                    .clampedContent()
                } else {
                    EmptyNote(text: "Beast not found.")
                }
            }
            if let t = toast {
                VStack { Spacer(); Toast(text: t).padding(.bottom, 30) }
            }
        }
        .navigationTitle("Training Grounds")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { tab = startTab }
    }

    func segLabel(_ t: String,_ active: Bool) -> some View {
        Text(t).font(.system(size: 13, weight: .bold, design: .rounded))
            .foregroundColor(active ? Brand.bg : Brand.textDim)
            .frame(maxWidth: .infinity).padding(.vertical, 9)
            .background(RoundedRectangle(cornerRadius: 10).fill(active ? Brand.teal : Brand.card))
    }

    func trainStats(_ b: Beast) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("Coins: \(store.s.coins)").font(.system(size: 13, weight: .bold)).foregroundColor(Brand.gold)
                Spacer()
                Text("Nudge stats within genetic caps").font(.system(size: 11)).foregroundColor(Brand.textDim)
            }
            ForEach(StatKind.allCases) { k in
                let current = b.trainBonus[k] ?? 0
                let cap = b.statCap(k)
                let cost = 60 + current * 12
                VStack(spacing: 6) {
                    HStack {
                        Text(k.full).font(.system(size: 14, weight: .bold)).foregroundColor(Brand.text)
                        Spacer()
                        Text("\(b.battleStat(k))").font(.system(size: 14, weight: .heavy, design: .rounded)).foregroundColor(Brand.teal)
                    }
                    HStack {
                        // cap progress
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Brand.bgDeep)
                                Capsule().fill(Brand.gold).frame(width: geo.size.width * CGFloat(current)/CGFloat(max(1,cap)))
                            }
                        }.frame(height: 8)
                        Text("\(current)/\(cap)").font(.system(size: 11, weight: .bold)).foregroundColor(Brand.textDim).frame(width: 44)
                        Button(action: {
                            if store.train(b.id, stat: k) { flash("\(k.full) trained!") }
                            else { flash(current >= cap ? "Genetic cap reached" : "Not enough coins") }
                        }) {
                            HStack(spacing: 3) {
                                PlusIcon(size: 12, color: current < cap ? Brand.bg : Brand.textFaint)
                                Text("\(cost)").font(.system(size: 11, weight: .bold)).foregroundColor(current < cap ? Brand.bg : Brand.textFaint)
                            }
                            .padding(.horizontal, 9).padding(.vertical, 6)
                            .background(Capsule().fill(current < cap ? Brand.teal : Brand.card))
                        }
                        .disabled(current >= cap)
                    }
                }
                .panel(12)
            }
            Text("Higher gene grades raise the cap, letting you train a stat further.")
                .font(.system(size: 11)).foregroundColor(Brand.textFaint).multilineTextAlignment(.center)
        }
    }

    func teachMoves(_ b: Beast) -> some View {
        VStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Current Moveset (\(b.knownMoves.count)/4)").font(.system(size: 13, weight: .bold)).foregroundColor(Brand.text)
                ForEach(Array(b.knownMoveObjects.enumerated()), id: \.offset) { idx, m in
                    HStack {
                        MoveCard(move: m)
                        if b.knownMoves.count > 1 {
                            Button(action: {
                                if var bb = beast { bb.knownMoves.remove(at: idx); store.updateBeast(bb); flash("Forgot \(m.name)") }
                            }) { XIcon(size: 18, color: Brand.bad) }
                        }
                    }
                }
            }.panel()

            VStack(alignment: .leading, spacing: 8) {
                Text("Learnable at Lv \(b.level)").font(.system(size: 13, weight: .bold)).foregroundColor(Brand.text)
                let learnable = b.learnableMoves.filter { !b.knownMoves.contains($0.id) }
                if learnable.isEmpty {
                    Text("No new moves available. Level up to learn more.").font(.system(size: 12)).foregroundColor(Brand.textDim)
                }
                ForEach(learnable) { m in
                    Button(action: {
                        guard let bb = beast else { return }
                        if bb.knownMoves.count < 4 {
                            store.teach(bb.id, move: m, replacing: nil); flash("Learned \(m.name)!")
                        } else {
                            // replace lowest-power
                            let lowIdx = bb.knownMoveObjects.enumerated().min(by: { $0.element.power < $1.element.power })?.offset ?? 0
                            store.teach(bb.id, move: m, replacing: lowIdx); flash("Replaced a move with \(m.name)")
                        }
                    }) {
                        HStack {
                            MoveCard(move: m)
                            PlusIcon(size: 18, color: Brand.teal)
                        }
                    }
                }
            }.panel()
        }
    }

    func flash(_ t: String) {
        toast = t
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) { if toast == t { toast = nil } }
    }
}
