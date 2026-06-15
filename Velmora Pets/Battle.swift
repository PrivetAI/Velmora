import Foundation

// MARK: - Battle combatant (live state)
struct Combatant: Identifiable, Equatable {
    let id: UUID
    var beast: Beast
    var currentHP: Int
    var status: StatusEffect
    var statusTurns: Int
    var atkStage: Int        // -3...+3 rally/charm modifies
    var defStage: Int
    var shielded: Bool
    var firstMoveUsed: Bool

    var isFainted: Bool { currentHP <= 0 }
    var maxHP: Int { beast.maxHP }

    init(beast: Beast) {
        self.id = beast.id
        self.beast = beast
        self.currentHP = beast.maxHP
        self.status = .none
        self.statusTurns = 0
        self.atkStage = 0
        self.defStage = 0
        self.shielded = false
        self.firstMoveUsed = false
    }
}

struct BattleTeam {
    var name: String
    var members: [Combatant]
    var activeIndex: Int = 0
    var field: FieldCondition = .none

    var active: Combatant {
        get { members[activeIndex] }
        set { members[activeIndex] = newValue }
    }
    var hasLiving: Bool { members.contains { !$0.isFainted } }
    var livingCount: Int { members.filter { !$0.isFainted }.count }

    mutating func switchToFirstLiving() {
        if members[activeIndex].isFainted {
            if let idx = members.firstIndex(where: { !$0.isFainted }) {
                activeIndex = idx
            }
        }
    }
}

enum BattleSide { case player, foe }

struct BattleLogEntry: Identifiable {
    let id = UUID()
    let text: String
    let kind: Kind
    enum Kind { case info, playerHit, foeHit, status, faint, system }
}

// MARK: - Battle engine
final class BattleEngine {
    var player: BattleTeam
    var foe: BattleTeam
    var rng: SeededRNG
    var log: [BattleLogEntry] = []
    var turnCount = 0

    init(player: BattleTeam, foe: BattleTeam, seed: UInt64) {
        self.player = player
        self.foe = foe
        self.rng = SeededRNG(seed: seed)
    }

    // Effective stat with stages & abilities.
    func effectiveAtk(_ c: Combatant) -> Double {
        var v = Double(c.beast.battleStat(.atk))
        let abil = c.beast.signatureAbilityIDs
        if abil.contains("berserk") { v *= 1.20 }
        v *= stageMult(c.atkStage)
        if c.status == .burn { v *= 0.80 }
        return v
    }
    func effectiveFoc(_ c: Combatant) -> Double {
        var v = Double(c.beast.battleStat(.foc))
        v *= stageMult(c.atkStage)
        return v
    }
    func effectiveDef(_ c: Combatant) -> Double {
        var v = Double(c.beast.battleStat(.def))
        let abil = c.beast.signatureAbilityIDs
        if abil.contains("bulwark") { v *= 1.18 }
        if abil.contains("anchor") { v *= 1.10 }
        v *= stageMult(c.defStage)
        if c.shielded { v *= 1.5 }
        return v
    }
    func effectiveSpd(_ c: Combatant) -> Double {
        var v = Double(c.beast.battleStat(.spd))
        let abil = c.beast.signatureAbilityIDs
        if abil.contains("swift") { v *= 1.12 }
        if abil.contains("bulwark") { v *= 0.94 }
        if c.status == .freeze { v *= 0.5 }
        return v
    }
    func stageMult(_ s: Int) -> Double {
        let clamped = max(-3, min(3, s))
        return clamped >= 0 ? (1.0 + Double(clamped) * 0.25) : (1.0 / (1.0 + Double(-clamped) * 0.25))
    }

    // MARK: Damage estimate (shown as odds in UI)
    struct DamagePreview { var minPct: Int; var maxPct: Int; var effLabel: String; var willHit: Int }

    func preview(move: Move, attacker: Combatant, defender: Combatant) -> DamagePreview {
        if !move.isAttack {
            return DamagePreview(minPct: 0, maxPct: 0, effLabel: "Support", willHit: hitChance(move: move, attacker: attacker, defender: defender))
        }
        let dmgLow = computeDamage(move: move, attacker: attacker, defender: defender, roll: 0.85)
        let dmgHigh = computeDamage(move: move, attacker: attacker, defender: defender, roll: 1.0)
        let eff = TypeChart.multiplier(attacker: move.affinity, defender: defender.beast.affinity)
        return DamagePreview(
            minPct: Int((Double(dmgLow) / Double(defender.maxHP) * 100).rounded()),
            maxPct: Int((Double(dmgHigh) / Double(defender.maxHP) * 100).rounded()),
            effLabel: TypeChart.label(eff),
            willHit: hitChance(move: move, attacker: attacker, defender: defender)
        )
    }

    func hitChance(move: Move, attacker: Combatant, defender: Combatant) -> Int {
        var acc = Double(move.accuracy)
        if attacker.beast.signatureAbilityIDs.contains("keeneye") { acc += 10 }
        if !attacker.firstMoveUsed && attacker.beast.signatureAbilityIDs.contains("tactician") { acc = 100 }
        return min(100, Int(acc))
    }

    func computeDamage(move: Move, attacker: Combatant, defender: Combatant, roll: Double) -> Int {
        guard move.isAttack else { return 0 }
        let atkStat = move.category == .physical ? effectiveAtk(attacker) : effectiveFoc(attacker)
        let defStat = effectiveDef(defender)
        var base = (Double(move.power) * (atkStat / max(1, defStat))) * 0.55
        base += Double(move.power) * 0.25
        // STAB
        if attacker.beast.affinity == move.affinity { base *= 1.2 }
        // type effectiveness
        let eff = TypeChart.multiplier(attacker: move.affinity, defender: defender.beast.affinity)
        base *= eff
        // abilities
        let abil = attacker.beast.signatureAbilityIDs
        if abil.contains("predator") && defender.currentHP * 2 < defender.maxHP { base *= 1.15 }
        if abil.contains("emberheart") && move.affinity == .beast { base *= 1.10 }
        if abil.contains("stormborn") && (player.field != .none || foe.field != .none) { base *= 1.15 }
        if abil.contains("gale") && move.priority > 0 { base *= 1.15 }
        if abil.contains("umbra") && fieldFor(attacker) == .gloomfog { base *= 1.18 }
        // field boost
        if let bf = activeField.boostedAffinity, bf == move.affinity { base *= 1.20 }
        // defender berserk takes more
        if defender.beast.signatureAbilityIDs.contains("berserk") { base *= 1.10 }
        base *= roll
        return max(1, Int(base.rounded()))
    }

    var activeField: FieldCondition { player.field != .none ? player.field : foe.field }
    func fieldFor(_ c: Combatant) -> FieldCondition { activeField }

    // MARK: Turn resolution
    // playerMove: index into active beast's known moves, or -1 to switch (handled separately)
    enum PlayerAction { case move(Int); case switchTo(Int) }

    func resolveTurn(playerAction: PlayerAction) {
        turnCount += 1
        // Handle player switch first (does not consume foe attack order priority)
        var pSwitched = false
        if case .switchTo(let idx) = playerAction {
            if idx >= 0 && idx < player.members.count && !player.members[idx].isFainted && idx != player.activeIndex {
                player.activeIndex = idx
                pSwitched = true
                addLog("\(player.active.beast.displayName) was sent out!", .info)
                applySwitchIn(side: .player)
            }
        }

        // Foe chooses an action (AI never stalls).
        let foeAction = foeChooseAction()

        if case .switchTo(let fidx) = foeAction {
            foe.activeIndex = fidx
            addLog("Rival sent out \(foe.active.beast.displayName)!", .info)
            applySwitchIn(side: .foe)
        }

        // Determine move order if both attacking.
        var playerMoveIdx: Int? = nil
        if case .move(let i) = playerAction, !pSwitched { playerMoveIdx = i }
        var foeMoveIdx: Int? = nil
        if case .move(let i) = foeAction { foeMoveIdx = i }

        // Build ordered actions
        let pSpd = effectiveSpd(player.active)
        let fSpd = effectiveSpd(foe.active)
        let pPrio = playerMoveIdx.flatMap { moveAt(player.active, $0)?.priority } ?? -10
        let fPrio = foeMoveIdx.flatMap { moveAt(foe.active, $0)?.priority } ?? -10

        let playerFirst: Bool
        if pPrio != fPrio { playerFirst = pPrio > fPrio }
        else if pSpd != fSpd { playerFirst = pSpd > fSpd }
        else { playerFirst = rng.next() < 0.5 }

        if playerFirst {
            if let i = playerMoveIdx { performMove(side: .player, moveIdx: i) }
            ensureFoeAlive()
            if !foe.active.isFainted, !player.active.isFainted, let i = foeMoveIdx { performMove(side: .foe, moveIdx: i) }
        } else {
            if let i = foeMoveIdx { performMove(side: .foe, moveIdx: i) }
            ensurePlayerAlive()
            if !player.active.isFainted, let i = playerMoveIdx { performMove(side: .player, moveIdx: i) }
        }

        // End-of-turn: status ticks, regen, decrement durations.
        endOfTurn()
        ensureFoeAlive()
        ensurePlayerAlive()
    }

    func moveAt(_ c: Combatant, _ idx: Int) -> Move? {
        guard idx >= 0 && idx < c.beast.knownMoves.count else { return nil }
        return MoveCatalog.by(id: c.beast.knownMoves[idx])
    }

    func performMove(side: BattleSide, moveIdx: Int) {
        let attacker = side == .player ? player.active : foe.active
        if attacker.isFainted { return }
        guard let move = moveAt(attacker, moveIdx) else { return }
        let defender = side == .player ? foe.active : player.active

        // Charm: 35% chance to fail to act.
        if attacker.status == .charm && rng.next() < 0.35 {
            addLog("\(attacker.beast.displayName) is charmed and won't attack!", .status)
            markFirstMove(side: side)
            return
        }
        // Freeze: 30% chance to skip.
        if attacker.status == .freeze && rng.next() < 0.30 {
            addLog("\(attacker.beast.displayName) is frozen solid!", .status)
            markFirstMove(side: side)
            return
        }

        let hitC = hitChance(move: move, attacker: attacker, defender: defender)
        let didHit = Int(rng.next() * 100) < hitC

        if !didHit {
            addLog("\(attacker.beast.displayName)'s \(move.name) missed!", .info)
            markFirstMove(side: side)
            return
        }

        if move.isAttack {
            let roll = 0.85 + rng.next() * 0.15
            let dmg = computeDamage(move: move, attacker: attacker, defender: defender, roll: roll)
            // Drain moves & vampiric heal attacker
            applyDamage(to: side == .player ? .foe : .player, amount: dmg)
            let hitKind: BattleLogEntry.Kind = side == .player ? .playerHit : .foeHit
            addLog("\(attacker.beast.displayName) used \(move.name)! (\(dmg) dmg)", hitKind)

            // Vampiric / Life Drain
            var heal = 0
            if attacker.beast.signatureAbilityIDs.contains("vampiric") { heal += Int(Double(dmg) * 0.15) }
            if move.id == "g_drain" { heal += Int(Double(dmg) * 0.5) }
            if heal > 0 { healSide(side, amount: heal) }
        } else {
            addLog("\(attacker.beast.displayName) used \(move.name)!", side == .player ? .playerHit : .foeHit)
        }

        // Status / support effects
        applyMoveEffect(move: move, side: side)
        markFirstMove(side: side)
    }

    func markFirstMove(side: BattleSide) {
        if side == .player { player.active.firstMoveUsed = true }
        else { foe.active.firstMoveUsed = true }
    }

    func applyMoveEffect(move: Move, side: BattleSide) {
        let target = move.inflicts == .shield || move.inflicts == .rally ? side : (side == .player ? BattleSide.foe : BattleSide.player)
        guard move.inflicts != .none else {
            // Healing Mist heals
            if move.id == "q_mist" { healSide(side, amount: Int(Double(activeMember(side).maxHP) * 0.20)) }
            return
        }
        if move.id == "q_mist" { healSide(side, amount: Int(Double(activeMember(side).maxHP) * 0.20)) }

        var chance = move.inflictChance
        if side == .player ? player.active.beast.signatureAbilityIDs.contains("venomous") : foe.active.beast.signatureAbilityIDs.contains("venomous") {
            chance += 15
        }
        let proc = Int(rng.next() * 100) < chance
        guard proc else { return }

        switch move.inflicts {
        case .shield:
            setShield(target)
            addLog("\(activeMember(target).beast.displayName) raised a shield!", .status)
        case .rally:
            bumpAtk(target, by: 1)
            addLog("\(activeMember(target).beast.displayName) is rallied! Attack rose!", .status)
        default:
            // debuff on target — check Iron Will resist
            let tgt = activeMember(target)
            if tgt.beast.signatureAbilityIDs.contains("ironwill") && rng.next() < 0.20 {
                addLog("\(tgt.beast.displayName) shrugged off the effect!", .status)
                return
            }
            if move.inflicts == .freeze && tgt.beast.signatureAbilityIDs.contains("frostcoat") { return }
            if move.inflicts == .burn && tgt.beast.signatureAbilityIDs.contains("emberheart") { return }
            if move.inflicts == .charm && tgt.beast.signatureAbilityIDs.contains("anchor") { return }
            applyStatus(target, status: move.inflicts, turns: move.inflicts == .freeze ? 2 : 3)
            addLog("\(tgt.beast.displayName) was afflicted with \(move.inflicts.label)!", .status)
        }
    }

    func activeMember(_ side: BattleSide) -> Combatant { side == .player ? player.active : foe.active }

    func setShield(_ side: BattleSide) {
        if side == .player { player.active.shielded = true; player.active.statusTurns = max(player.active.statusTurns, 2) }
        else { foe.active.shielded = true; foe.active.statusTurns = max(foe.active.statusTurns, 2) }
    }
    func bumpAtk(_ side: BattleSide, by: Int) {
        if side == .player { player.active.atkStage = min(3, player.active.atkStage + by) }
        else { foe.active.atkStage = min(3, foe.active.atkStage + by) }
    }
    func applyStatus(_ side: BattleSide, status: StatusEffect, turns: Int) {
        if side == .player { player.active.status = status; player.active.statusTurns = turns }
        else { foe.active.status = status; foe.active.statusTurns = turns }
    }

    func applyDamage(to side: BattleSide, amount: Int) {
        var dmg = amount
        let target = activeMember(side)
        if target.shielded { dmg = Int(Double(dmg) * 0.6) }
        if target.beast.signatureAbilityIDs.contains("thickhide") { dmg = Int(Double(dmg) * 0.88) }
        if side == .player {
            player.active.currentHP = max(0, player.active.currentHP - dmg)
            if player.active.currentHP == 0 { addLog("\(player.active.beast.displayName) fainted!", .faint) }
        } else {
            foe.active.currentHP = max(0, foe.active.currentHP - dmg)
            if foe.active.currentHP == 0 { addLog("\(foe.active.beast.displayName) fainted!", .faint) }
        }
    }

    func healSide(_ side: BattleSide, amount: Int) {
        if amount <= 0 { return }
        if side == .player {
            player.active.currentHP = min(player.active.maxHP, player.active.currentHP + amount)
        } else {
            foe.active.currentHP = min(foe.active.maxHP, foe.active.currentHP + amount)
        }
    }

    func applySwitchIn(side: BattleSide) {
        let c = activeMember(side)
        if c.beast.signatureAbilityIDs.contains("lumina") {
            // heal team 4%
            if side == .player {
                for i in player.members.indices where !player.members[i].isFainted {
                    player.members[i].currentHP = min(player.members[i].maxHP, player.members[i].currentHP + Int(Double(player.members[i].maxHP)*0.04))
                }
            }
        }
    }

    func endOfTurn() {
        tickStatus(side: .player)
        tickStatus(side: .foe)
    }

    func tickStatus(side: BattleSide) {
        var c = activeMember(side)
        if c.isFainted { return }
        // regen ability
        if c.beast.signatureAbilityIDs.contains("regen") {
            healSide(side, amount: Int(Double(c.maxHP) * 0.06))
            c = activeMember(side)
        }
        switch c.status {
        case .poison:
            let d = max(1, Int(Double(c.maxHP) * 0.08))
            applyDamage(to: side, amount: d)
            addLog("\(c.beast.displayName) is hurt by Poison! (\(d))", .status)
        case .burn:
            let d = max(1, Int(Double(c.maxHP) * 0.06))
            applyDamage(to: side, amount: d)
            addLog("\(c.beast.displayName) is hurt by Burn! (\(d))", .status)
        default: break
        }
        // decrement durations
        if side == .player {
            if player.active.statusTurns > 0 {
                player.active.statusTurns -= 1
                if player.active.statusTurns == 0 {
                    player.active.shielded = false
                    if player.active.status != .none { player.active.status = .none }
                }
            }
        } else {
            if foe.active.statusTurns > 0 {
                foe.active.statusTurns -= 1
                if foe.active.statusTurns == 0 {
                    foe.active.shielded = false
                    if foe.active.status != .none { foe.active.status = .none }
                }
            }
        }
    }

    func ensureFoeAlive() {
        if foe.active.isFainted && foe.hasLiving {
            foe.switchToFirstLiving()
            addLog("Rival sent out \(foe.active.beast.displayName)!", .info)
            applySwitchIn(side: .foe)
        }
    }
    func ensurePlayerAlive() {
        // Player chooses replacement in UI; engine only auto-switches foe.
    }

    // MARK: Foe AI — never stalls; always returns a legal action.
    func foeChooseAction() -> PlayerAction {
        let f = foe.active
        if f.isFainted {
            if let idx = foe.members.firstIndex(where: { !$0.isFainted }) { return .switchTo(idx) }
            return .move(0)
        }
        // If badly type-disadvantaged and a better switch exists, sometimes switch.
        let eff = TypeChart.multiplier(attacker: player.active.beast.affinity, defender: f.beast.affinity)
        if eff >= 1.5 && f.currentHP * 2 < f.maxHP && rng.next() < 0.35 {
            if let idx = bestSwitchIndex() { return .switchTo(idx) }
        }
        // Pick the highest expected-damage legal move; fallback to first known move.
        let moves = f.beast.knownMoves
        if moves.isEmpty { return .move(0) }
        var bestIdx = 0
        var bestScore = -1.0
        for (i, mid) in moves.enumerated() {
            guard let m = MoveCatalog.by(id: mid) else { continue }
            var score: Double
            if m.isAttack {
                score = Double(computeDamage(move: m, attacker: f, defender: player.active, roll: 0.95))
                score *= Double(hitChance(move: m, attacker: f, defender: player.active)) / 100.0
            } else {
                // value support moves moderately, more when healthy
                score = Double(player.active.maxHP) * 0.18
                if m.inflicts == .shield && f.shielded { score *= 0.3 }
            }
            if score > bestScore { bestScore = score; bestIdx = i }
        }
        return .move(bestIdx)
    }

    func bestSwitchIndex() -> Int? {
        var best: Int? = nil
        var bestEff = 999.0
        for (i, c) in foe.members.enumerated() where !c.isFainted && i != foe.activeIndex {
            let e = TypeChart.multiplier(attacker: player.active.beast.affinity, defender: c.beast.affinity)
            if e < bestEff { bestEff = e; best = i }
        }
        return best
    }

    func addLog(_ text: String, _ kind: BattleLogEntry.Kind) {
        log.append(BattleLogEntry(text: text, kind: kind))
        if log.count > 60 { log.removeFirst(log.count - 60) }
    }

    var playerWon: Bool { !foe.hasLiving }
    var foeWon: Bool { !player.hasLiving }
    var isOver: Bool { playerWon || foeWon }
}
