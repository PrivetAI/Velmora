import Foundation
import SwiftUI

// MARK: - Egg (incubating, hatches via care actions, no real-time timers)
struct BeastEgg: Identifiable, Codable, Equatable {
    var id: UUID
    var pendingBeast: Beast    // the beast that will emerge
    var careProgress: Int      // 0...careNeeded
    var careNeeded: Int
    var ready: Bool { careProgress >= careNeeded }
}

// MARK: - Persistent save model
struct SaveState: Codable {
    var coins: Int = 600
    var essence: Int = 30
    var leaguePoints: Int = 0
    var peakLP: Int = 0
    var season: Int = 1
    var beasts: [Beast] = []
    var eggs: [BeastEgg] = []
    var teamIDs: [UUID] = []           // selected battle team (up to 4)
    var ownedCharmIDs: [String] = []
    var equippedCharms: [String: String] = [:]   // beastID -> charmID
    var stableCapacity: Int = 12
    var incubatorSlots: Int = 2
    var discoveredVariants: [String] = []
    var defeatedOpponentIDs: [String] = []
    var wonCupIDs: [String] = []
    var claimedQuestIDs: [String] = []
    var unlockedAchievementIDs: [String] = []
    var cupProgress: [String: Int] = [:]   // cupID -> next round index (0-based)
    var onboardingDone: Bool = false
    var soundOn: Bool = true
    var hapticsOn: Bool = true

    // Statistics
    var totalWins: Int = 0
    var totalLosses: Int = 0
    var totalBred: Int = 0
    var totalHatched: Int = 0
    var totalExpeditions: Int = 0
    var totalRareCaught: Int = 0
    var totalTrainNudges: Int = 0
    var seedCounter: UInt64 = 1
}

final class GameStore: ObservableObject {
    @Published var s: SaveState
    private let key = "bbl.save.v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode(SaveState.self, from: data) {
            s = decoded
        } else {
            s = SaveState()
        }
        if s.beasts.isEmpty && !s.onboardingDone {
            seedStarter()
        }
    }

    // MARK: Persistence
    func save() {
        if let data = try? JSONEncoder().encode(s) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func nextSeed() -> UInt64 {
        s.seedCounter = s.seedCounter &* 6364136223846793005 &+ 1442695040888963407
        return s.seedCounter ^ UInt64(Date().timeIntervalSince1970.bitPattern)
    }

    // MARK: Starter
    func seedStarter() {
        // Give the player two foundation beasts (a Beast and an Aqua) to begin.
        let starters = ["sp_grizzlon", "sp_coralfin"]
        for (i, sid) in starters.enumerated() {
            var b = BeastFactory.make(speciesID: sid, level: 5, maxGrade: 3, season: s.season, seed: nextSeed() &+ UInt64(i))
            b.nickname = ""
            s.beasts.append(b)
            recordDiscovery(b)
        }
        s.teamIDs = Array(s.beasts.prefix(4).map { $0.id })
        save()
    }

    // MARK: Derived
    var division: Division { Division.forLP(s.leaguePoints) }
    var teamBeasts: [Beast] { s.teamIDs.compactMap { id in s.beasts.first { $0.id == id } } }

    func beast(_ id: UUID) -> Beast? { s.beasts.first { $0.id == id } }

    var ownedSpeciesCount: Int { Set(s.beasts.map { $0.speciesID }).count }
    var primeCount: Int { s.beasts.filter { $0.genotype.isPrime }.count }
    var isStableFull: Bool { s.beasts.count >= s.stableCapacity }

    // MARK: Discovery / Beastiary
    func recordDiscovery(_ b: Beast) {
        let key = b.variantKey
        if !s.discoveredVariants.contains(key) {
            s.discoveredVariants.append(key)
        }
        // Also record base species discovery key.
        let baseKey = "\(b.speciesID)_base"
        if !s.discoveredVariants.contains(baseKey) {
            s.discoveredVariants.append(baseKey)
        }
    }
    var beastiaryDiscoveredCount: Int { s.discoveredVariants.count }

    // MARK: Beast management
    func addBeast(_ b: Beast) {
        guard !isStableFull else { return }
        s.beasts.append(b)
        recordDiscovery(b)
        if s.teamIDs.count < 4 && s.beasts.count <= 4 {
            s.teamIDs.append(b.id)
        }
        checkAchievements()
        save()
    }

    func releaseBeast(_ id: UUID) {
        guard s.beasts.count > 1 else { return }  // never release last beast
        s.beasts.removeAll { $0.id == id }
        s.teamIDs.removeAll { $0 == id }
        s.equippedCharms[id.uuidString] = nil
        if s.teamIDs.isEmpty, let first = s.beasts.first { s.teamIDs = [first.id] }
        save()
    }

    func updateBeast(_ b: Beast) {
        if let idx = s.beasts.firstIndex(where: { $0.id == b.id }) {
            s.beasts[idx] = b
            save()
        }
    }

    func toggleTeam(_ id: UUID) {
        if s.teamIDs.contains(id) {
            if s.teamIDs.count > 1 { s.teamIDs.removeAll { $0 == id } }
        } else if s.teamIDs.count < 4 {
            s.teamIDs.append(id)
        }
        save()
    }

    func toggleFavorite(_ id: UUID) {
        if let idx = s.beasts.firstIndex(where: { $0.id == id }) {
            s.beasts[idx].isFavorite.toggle()
            save()
        }
    }

    // MARK: XP / leveling
    func grantXP(to id: UUID, amount: Int) {
        guard let idx = s.beasts.firstIndex(where: { $0.id == id }) else { return }
        var b = s.beasts[idx]
        b.xp += amount
        while b.level < Beast.maxLevel && b.xp >= b.xpToNext {
            b.xp -= b.xpToNext
            b.level += 1
            // auto-learn newly available top moves if slots are default-ish
            let newDefaults = BeastFactory.defaultMoves(for: b)
            if b.knownMoves.count < 4 {
                for m in newDefaults where !b.knownMoves.contains(m) && b.knownMoves.count < 4 {
                    b.knownMoves.append(m)
                }
            }
        }
        s.beasts[idx] = b
        save()
    }

    // MARK: Training
    func train(_ id: UUID, stat: StatKind) -> Bool {
        guard let idx = s.beasts.firstIndex(where: { $0.id == id }) else { return false }
        var b = s.beasts[idx]
        let cap = b.statCap(stat)
        let current = b.trainBonus[stat] ?? 0
        guard current < cap else { return false }
        let cost = 60 + current * 12
        guard s.coins >= cost else { return false }
        s.coins -= cost
        b.trainBonus[stat] = current + 1
        s.beasts[idx] = b
        s.totalTrainNudges += 1
        checkAchievements()
        save()
        return true
    }

    func teach(_ id: UUID, move: Move, replacing: Int?) {
        guard let idx = s.beasts.firstIndex(where: { $0.id == id }) else { return }
        var b = s.beasts[idx]
        if let r = replacing, r >= 0, r < b.knownMoves.count {
            b.knownMoves[r] = move.id
        } else if b.knownMoves.count < 4 {
            b.knownMoves.append(move.id)
        }
        s.beasts[idx] = b
        save()
    }

    // MARK: Breeding
    func canBreed(_ a: Beast, _ b: Beast) -> Bool {
        a.id != b.id && !isIncubatorFull && !isStableFull && s.essence >= breedCost
    }
    var breedCost: Int { 15 }
    var isIncubatorFull: Bool { s.eggs.count >= s.incubatorSlots }

    func breed(_ a: Beast, _ b: Beast) {
        guard canBreed(a, b) else { return }
        s.essence -= breedCost
        let child = BeastFactory.offspring(from: a, b, season: s.season, seed: nextSeed())
        let needed = 4 + child.generation   // care actions to hatch
        let egg = BeastEgg(id: UUID(), pendingBeast: child, careProgress: 0, careNeeded: needed)
        s.eggs.append(egg)
        s.totalBred += 1
        checkAchievements()
        save()
    }

    // MARK: Incubation (care actions, no timers)
    func careForEgg(_ eggID: UUID) {
        guard let idx = s.eggs.firstIndex(where: { $0.id == eggID }) else { return }
        if s.coins >= 20 {
            s.coins -= 20
            s.eggs[idx].careProgress += 1
            save()
        }
    }

    func hatchEgg(_ eggID: UUID) {
        guard let idx = s.eggs.firstIndex(where: { $0.id == eggID }) else { return }
        let egg = s.eggs[idx]
        guard egg.ready, !isStableFull else { return }
        s.eggs.remove(at: idx)
        var child = egg.pendingBeast
        child.acquiredSeason = s.season
        s.beasts.append(child)
        recordDiscovery(child)
        s.totalHatched += 1
        checkAchievements()
        save()
    }

    // MARK: Expeditions
    func canExpedition(_ biome: Biome) -> Bool {
        s.coins >= biome.cost && division.rawValue >= biome.unlockDivision.rawValue
    }

    func runExpedition(_ biome: Biome) -> (Beast, Bool)? {
        guard canExpedition(biome) else { return nil }
        s.coins -= biome.cost
        s.totalExpeditions += 1
        let seed = nextSeed()
        let enc = biome.roll(seed: seed)
        var rng = SeededRNG(seed: seed &+ 99)
        let lvl = rng.int(enc.minLevel...enc.maxLevel)
        let grade = enc.isRare ? rng.int(3...6) : rng.int(1...4)
        let beast = BeastFactory.make(speciesID: enc.speciesID, level: lvl, maxGrade: grade, season: s.season, seed: seed &+ 17)
        if enc.isRare { s.totalRareCaught += 1 }
        // Always record discovery even if stable full.
        recordDiscovery(beast)
        if !isStableFull {
            s.beasts.append(beast)
        }
        checkAchievements()
        save()
        return (beast, enc.isRare)
    }

    // MARK: Battle resolution / rewards
    func applyRankedResult(opponent: OpponentTeam, won: Bool) {
        if won {
            s.totalWins += 1
            s.leaguePoints += opponent.rewardLP
            s.coins += opponent.rewardCoins
            s.peakLP = max(s.peakLP, s.leaguePoints)
            if !s.defeatedOpponentIDs.contains(opponent.id) {
                s.defeatedOpponentIDs.append(opponent.id)
            }
            // grant XP to team
            for id in s.teamIDs { grantXP(to: id, amount: 30 + opponent.level) }
        } else {
            s.totalLosses += 1
            s.leaguePoints = max(0, s.leaguePoints - 8)
        }
        checkAchievements()
        save()
    }

    // MARK: Cup brackets
    func cupRound(_ cup: Cup) -> Int { s.cupProgress[cup.id] ?? 0 }

    func applyCupBattleResult(cup: Cup, round: Int, won: Bool) {
        if won {
            if round >= cup.opponentIDs.count - 1 {
                s.cupProgress[cup.id] = 0
                applyCupWin(cup)        // trophy + rewards + save
                return
            } else {
                s.cupProgress[cup.id] = round + 1
                s.coins += 120          // small advance bonus per bracket round
                for id in s.teamIDs { grantXP(to: id, amount: 40) }
            }
        } else {
            s.cupProgress[cup.id] = 0   // bracket reset on a loss
        }
        checkAchievements()
        save()
    }

    func applyCupWin(_ cup: Cup) {
        if !s.wonCupIDs.contains(cup.id) {
            s.wonCupIDs.append(cup.id)
        }
        s.coins += cup.rewardCoins
        s.essence += cup.rewardEssence
        s.leaguePoints += cup.rewardLP
        s.peakLP = max(s.peakLP, s.leaguePoints)
        for id in s.teamIDs { grantXP(to: id, amount: 80) }
        checkAchievements()
        save()
    }

    // MARK: Season reset
    func endSeason() -> (coins: Int, essence: Int) {
        let peak = Division.forLP(s.peakLP)
        let rc = peak.seasonRewardCoins
        let re = peak.seasonRewardEssence
        s.coins += rc
        s.essence += re
        s.season += 1
        // Soft reset LP (keep a fraction to reflect skill).
        s.leaguePoints = max(0, s.leaguePoints / 4)
        s.peakLP = s.leaguePoints
        s.defeatedOpponentIDs.removeAll()
        checkAchievements()
        save()
        return (rc, re)
    }

    // MARK: Shop
    func buyCharm(_ charm: Charm) -> Bool {
        guard s.coins >= charm.cost, !s.ownedCharmIDs.contains(charm.id) else { return false }
        s.coins -= charm.cost
        s.ownedCharmIDs.append(charm.id)
        save()
        return true
    }
    func equipCharm(_ charmID: String, to beastID: UUID) {
        s.equippedCharms[beastID.uuidString] = charmID
        save()
    }
    func unequipCharm(from beastID: UUID) {
        s.equippedCharms[beastID.uuidString] = nil
        save()
    }
    func equippedCharm(for beastID: UUID) -> Charm? {
        guard let cid = s.equippedCharms[beastID.uuidString] else { return nil }
        return ShopData.charm(id: cid)
    }

    func buyStableUpgrade() -> Bool {
        let cost = stableUpgradeCost
        guard s.coins >= cost else { return false }
        s.coins -= cost
        s.stableCapacity += 4
        save()
        return true
    }
    var stableUpgradeCost: Int { (s.stableCapacity / 4) * 600 }

    func buyIncubatorUpgrade() -> Bool {
        let cost = incubatorUpgradeCost
        guard s.coins >= cost, s.incubatorSlots < 6 else { return false }
        s.coins -= cost
        s.incubatorSlots += 1
        save()
        return true
    }
    var incubatorUpgradeCost: Int { s.incubatorSlots * 500 }

    // MARK: Quests
    func questProgress(_ q: Quest) -> Int { progressFor(q.goalKind, target: q.target) }
    func questClaimable(_ q: Quest) -> Bool {
        !s.claimedQuestIDs.contains(q.id) && questProgress(q) >= q.target
    }
    func claimQuest(_ q: Quest) {
        guard questClaimable(q) else { return }
        s.claimedQuestIDs.append(q.id)
        s.coins += q.rewardCoins
        s.essence += q.rewardEssence
        s.leaguePoints += q.rewardLP
        s.peakLP = max(s.peakLP, s.leaguePoints)
        save()
    }

    func progressFor(_ kind: QuestGoalKind, target: Int) -> Int {
        switch kind {
        case .winBattles: return s.totalWins
        case .breedBeasts: return s.totalBred
        case .hatchEggs: return s.totalHatched
        case .reachDivision: return Division.forLP(s.peakLP).rawValue
        case .expeditions: return s.totalExpeditions
        case .trainStat: return s.totalTrainNudges
        case .ownSpecies: return ownedSpeciesCount
        case .winCup: return s.wonCupIDs.count
        case .reachSeason: return s.season
        case .catchRare: return s.totalRareCaught
        case .ownPrime: return primeCount
        case .beastiaryCount: return beastiaryDiscoveredCount
        }
    }

    // MARK: Achievements
    func checkAchievements() {
        for a in AchievementData.all {
            if !s.unlockedAchievementIDs.contains(a.id) {
                if progressFor(a.goalKind, target: a.target) >= a.target {
                    s.unlockedAchievementIDs.append(a.id)
                }
            }
        }
    }
    func achievementUnlocked(_ a: Achievement) -> Bool { s.unlockedAchievementIDs.contains(a.id) }
    func achievementProgress(_ a: Achievement) -> Int { progressFor(a.goalKind, target: a.target) }

    // MARK: Reset
    func resetProgress() {
        s = SaveState()
        seedStarter()
        save()
    }

    // MARK: Build live team for battle
    func makePlayerBattleTeam(field: FieldCondition = .none) -> BattleTeam? {
        let team = teamBeasts
        guard !team.isEmpty else { return nil }
        let members = team.map { beast -> Combatant in
            var b = beast
            // ensure has at least one move
            if b.knownMoves.isEmpty {
                b.knownMoves = BeastFactory.defaultMoves(for: b)
                if b.knownMoves.isEmpty { b.knownMoves = [MoveCatalog.moves(for: b.affinity).first?.id ?? "b_rake"] }
            }
            // apply equipped charm as a temporary stat boost for this battle instance
            return Combatant(beast: applyCharm(b))
        }
        if members.isEmpty { return nil }
        var t = BattleTeam(name: "Your Stable", members: members)
        t.field = field
        return t
    }

    // Apply equipped charm as a permanent-feeling stat boost for this battle instance.
    func applyCharm(_ beast: Beast) -> Beast {
        guard let charm = equippedCharm(for: beast.id) else { return beast }
        var b = beast
        let baseVal = b.battleStat(charm.stat)
        let bonus = Int(Double(baseVal) * Double(charm.bonusPercent) / 100.0)
        b.trainBonus[charm.stat] = (b.trainBonus[charm.stat] ?? 0) + bonus
        return b
    }
}
