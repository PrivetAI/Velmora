import SwiftUI

struct BattleScreen: View {
    @EnvironmentObject var store: GameStore
    @Environment(\.presentationMode) var presentationMode
    let opponent: OpponentTeam
    var cup: Cup? = nil
    var cupRound: Int = 0

    @State private var engine: BattleEngine? = nil
    @State private var refresh = 0          // bump to force redraw after engine mutation
    @State private var showSwitchSheet = false
    @State private var mustReplace = false  // player active fainted, must pick
    @State private var finished = false
    @State private var won = false

    var body: some View {
        ZStack {
            ScreenBackground()
            if let eng = engine {
                content(eng)
            } else {
                VStack(spacing: 12) {
                    SwordIcon(size: 44, color: Brand.gold)
                    Text("Preparing the arena...")
                        .font(.system(size: 14, weight: .semibold)).foregroundColor(Brand.textDim)
                }
                .onAppear { setup() }
            }
        }
        .navigationTitle("Battle")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .fullScreenCover(isPresented: $finished) {
            BattleResultView(won: won, opponent: opponent, cup: cup, cupRound: cupRound) {
                // Drop the cover first, then pop the battle screen (iOS 15-safe order).
                finished = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    presentationMode.wrappedValue.dismiss()
                }
            }
            .environmentObject(store)
        }
    }

    func setup() {
        let field = opponent.field
        guard var pTeam = store.makePlayerBattleTeam(field: field) else { return }
        // cup stormfront override
        if cup?.id == "cup_storm" { pTeam.field = .stormfront }
        let foeTeam = opponent.buildTeam(seed: store.nextSeed())
        let e = BattleEngine(player: pTeam, foe: foeTeam, seed: store.nextSeed())
        e.addLog("Battle vs \(opponent.trainerName) begins!", .system)
        if e.activeField != .none { e.addLog("Field: \(e.activeField.label)", .system) }
        engine = e
    }

    func content(_ eng: BattleEngine) -> some View {
        VStack(spacing: 0) {
            // Foe area
            combatantBanner(eng.foe.active, isFoe: true, team: eng.foe)
            // Field tag
            if eng.activeField != .none {
                Text(eng.activeField.label).font(.system(size: 11, weight: .bold)).foregroundColor(Brand.teal)
                    .padding(.horizontal, 10).padding(.vertical, 3)
                    .background(Capsule().fill(Brand.teal.opacity(0.15)))
                    .padding(.vertical, 4)
            }
            // Player area
            combatantBanner(eng.player.active, isFoe: false, team: eng.player)

            // Log
            logView(eng)

            // Controls
            controls(eng)
        }
        .padding(.horizontal, 12)
        .clampedContent()
    }

    func combatantBanner(_ c: Combatant, isFoe: Bool, team: BattleTeam) -> some View {
        HStack(spacing: 12) {
            if isFoe {
                infoColumn(c, team: team, isFoe: true)
                BeastPortrait(beast: c.beast, size: 90).opacity(c.isFainted ? 0.3 : 1)
            } else {
                BeastPortrait(beast: c.beast, size: 90).opacity(c.isFainted ? 0.3 : 1)
                infoColumn(c, team: team, isFoe: false)
            }
        }
        .panel(12)
        .padding(.vertical, 4)
    }

    func infoColumn(_ c: Combatant, team: BattleTeam, isFoe: Bool) -> some View {
        VStack(alignment: isFoe ? .trailing : .leading, spacing: 5) {
            HStack(spacing: 6) {
                Text(c.beast.displayName).font(.system(size: 15, weight: .heavy, design: .rounded)).foregroundColor(Brand.text)
                AffinityBadge(affinity: c.beast.affinity, compact: true)
            }
            Text("Lv \(c.beast.level)").font(.system(size: 11)).foregroundColor(Brand.textDim)
            // HP bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Brand.bgDeep)
                    Capsule().fill(hpColor(c)).frame(width: max(2, geo.size.width * CGFloat(c.currentHP)/CGFloat(max(1,c.maxHP))))
                }
            }.frame(height: 10).frame(width: 140)
            Text("\(c.currentHP)/\(c.maxHP)").font(.system(size: 11, weight: .bold)).foregroundColor(Brand.text)
            // status
            HStack(spacing: 4) {
                if c.status != .none {
                    Text(c.status.label).font(.system(size: 9, weight: .bold)).foregroundColor(Brand.bg)
                        .padding(.horizontal, 5).padding(.vertical, 1).background(Capsule().fill(statusColor(c.status)))
                }
                if c.shielded {
                    Text("Shield").font(.system(size: 9, weight: .bold)).foregroundColor(Brand.bg)
                        .padding(.horizontal, 5).padding(.vertical, 1).background(Capsule().fill(Brand.teal))
                }
            }
            // team dots
            HStack(spacing: 3) {
                ForEach(team.members) { m in
                    Circle().fill(m.isFainted ? Brand.bad.opacity(0.5) : Brand.good).frame(width: 7, height: 7)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: isFoe ? .trailing : .leading)
    }

    func logView(_ eng: BattleEngine) -> some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 3) {
                    ForEach(eng.log.suffix(20)) { entry in
                        Text(entry.text).font(.system(size: 12, weight: logWeight(entry.kind)))
                            .foregroundColor(logColor(entry.kind))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .id(entry.id)
                    }
                }
                .padding(8)
            }
            .frame(height: 110)
            .background(RoundedRectangle(cornerRadius: 12).fill(Brand.bgDeep.opacity(0.6)))
            .onChange(of: refresh) { _ in
                if let last = eng.log.last { withAnimation { proxy.scrollTo(last.id, anchor: .bottom) } }
            }
        }
        .padding(.vertical, 6)
    }

    func controls(_ eng: BattleEngine) -> some View {
        VStack(spacing: 8) {
            if mustReplace {
                Text("Choose your next beast").font(.system(size: 13, weight: .bold)).foregroundColor(Brand.gold)
                switchGrid(eng, replacing: true)
            } else {
                let moves = eng.player.active.beast.knownMoveObjects
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(Array(moves.enumerated()), id: \.offset) { idx, m in
                        moveButton(eng, move: m, idx: idx)
                    }
                }
                Button(action: { showSwitchSheet = true }) {
                    Text("Switch Beast").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Brand.text)
                        .frame(maxWidth: .infinity).padding(.vertical, 11)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Brand.card))
                }
            }
        }
        .padding(.bottom, 10)
        .sheet(isPresented: $showSwitchSheet) {
            ZStack {
                ScreenBackground()
                VStack(spacing: 12) {
                    Text("Switch Beast").font(.system(size: 20, weight: .heavy, design: .rounded)).foregroundColor(Brand.text).padding(.top, 16)
                    switchGrid(eng, replacing: false)
                    Spacer()
                }.padding().clampedContent()
            }
        }
    }

    func moveButton(_ eng: BattleEngine, move: Move, idx: Int) -> some View {
        let prev = eng.preview(move: move, attacker: eng.player.active, defender: eng.foe.active)
        return Button(action: { takeTurn(eng, action: .move(idx)) }) {
            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(move.name).font(.system(size: 13, weight: .bold)).foregroundColor(Brand.text).lineLimit(1)
                    Spacer()
                    Circle().fill(move.affinity.color).frame(width: 9, height: 9)
                }
                if move.isAttack {
                    Text("~\(prev.minPct)-\(prev.maxPct)% HP").font(.system(size: 11, weight: .semibold)).foregroundColor(Brand.teal)
                    Text(prev.effLabel).font(.system(size: 9, weight: .bold)).foregroundColor(effColor(prev.effLabel))
                } else {
                    Text(move.inflicts == .none ? "Support" : move.inflicts.label).font(.system(size: 11, weight: .semibold)).foregroundColor(Brand.gold)
                    Text("\(prev.willHit)% acc").font(.system(size: 9)).foregroundColor(Brand.textDim)
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 12).fill(Brand.card))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(move.affinity.color.opacity(0.4), lineWidth: 1))
        }
    }

    func switchGrid(_ eng: BattleEngine, replacing: Bool) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
            ForEach(Array(eng.player.members.enumerated()), id: \.offset) { idx, m in
                let isActive = idx == eng.player.activeIndex
                Button(action: {
                    if m.isFainted || isActive { return }
                    showSwitchSheet = false
                    if replacing {
                        eng.player.activeIndex = idx
                        eng.applySwitchIn(side: .player)
                        eng.addLog("\(m.beast.displayName) was sent out!", .info)
                        mustReplace = false
                        bump(eng)
                    } else {
                        takeTurn(eng, action: .switchTo(idx))
                    }
                }) {
                    HStack(spacing: 8) {
                        BeastPortrait(beast: m.beast, size: 40).opacity(m.isFainted ? 0.3 : 1)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(m.beast.displayName).font(.system(size: 12, weight: .bold)).foregroundColor(Brand.text).lineLimit(1)
                            Text("\(m.currentHP)/\(m.maxHP)").font(.system(size: 10)).foregroundColor(Brand.textDim)
                        }
                        Spacer()
                    }
                    .padding(8)
                    .background(RoundedRectangle(cornerRadius: 10).fill(isActive ? Brand.teal.opacity(0.2) : Brand.card))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(isActive ? Brand.teal : Brand.stroke.opacity(0.4), lineWidth: 1))
                }
                .disabled(m.isFainted || isActive)
            }
        }
    }

    func takeTurn(_ eng: BattleEngine, action: BattleEngine.PlayerAction) {
        eng.resolveTurn(playerAction: action)
        bump(eng)
        checkState(eng)
    }

    func bump(_ eng: BattleEngine) { refresh += 1 }

    func checkState(_ eng: BattleEngine) {
        if eng.isOver {
            won = eng.playerWon
            // Apply rewards
            if let c = cup {
                store.applyCupBattleResult(cup: c, round: cupRound, won: won)
            } else {
                store.applyRankedResult(opponent: opponent, won: won)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { finished = true }
            return
        }
        // If player's active fainted, force replacement.
        if eng.player.active.isFainted && eng.player.hasLiving {
            mustReplace = true
        }
    }

    // color helpers
    func hpColor(_ c: Combatant) -> Color {
        let r = Double(c.currentHP)/Double(max(1,c.maxHP))
        if r > 0.5 { return Brand.good }
        if r > 0.2 { return Brand.gold }
        return Brand.bad
    }
    func statusColor(_ s: StatusEffect) -> Color {
        switch s { case .poison: return Color(red:0.6,green:0.3,blue:0.7); case .burn: return Brand.warn; case .freeze: return Color(red:0.5,green:0.8,blue:0.95); case .charm: return Color(red:0.9,green:0.5,blue:0.7); default: return Brand.teal }
    }
    func effColor(_ l: String) -> Color {
        if l.contains("Super") { return Brand.good }
        if l.contains("Resist") || l == "Weak" { return Brand.bad }
        return Brand.textDim
    }
    func logColor(_ k: BattleLogEntry.Kind) -> Color {
        switch k { case .playerHit: return Brand.teal; case .foeHit: return Brand.warn; case .status: return Brand.gold; case .faint: return Brand.bad; case .system: return Brand.text; default: return Brand.textDim }
    }
    func logWeight(_ k: BattleLogEntry.Kind) -> Font.Weight {
        switch k { case .faint, .system: return .bold; default: return .medium }
    }
}
