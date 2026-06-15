import Foundation

// MARK: - Divisions
enum Division: Int, Codable, CaseIterable, Identifiable {
    case bronze, silver, gold, platinum, diamond, master, legend
    var id: Int { rawValue }
    var name: String {
        switch self {
        case .bronze: return "Bronze"
        case .silver: return "Silver"
        case .gold: return "Gold"
        case .platinum: return "Platinum"
        case .diamond: return "Diamond"
        case .master: return "Master"
        case .legend: return "Legend"
        }
    }
    // LP required to be promoted out of this division (entry threshold of next).
    var promoteAt: Int {
        switch self {
        case .bronze: return 100
        case .silver: return 250
        case .gold: return 450
        case .platinum: return 700
        case .diamond: return 1000
        case .master: return 1400
        case .legend: return 99999
        }
    }
    var entryThreshold: Int {
        switch self {
        case .bronze: return 0
        case .silver: return 100
        case .gold: return 250
        case .platinum: return 450
        case .diamond: return 700
        case .master: return 1000
        case .legend: return 1400
        }
    }
    static func forLP(_ lp: Int) -> Division {
        var result: Division = .bronze
        for d in Division.allCases where lp >= d.entryThreshold { result = d }
        return result
    }
    var seasonRewardCoins: Int { (rawValue + 1) * 500 }
    var seasonRewardEssence: Int { (rawValue + 1) * 8 }
}

// MARK: - Opponent definition (handcrafted)
struct OpponentTeam: Identifiable {
    let id: String
    let trainerName: String
    let division: Division
    let theme: String
    let difficulty: Int            // 1...10 within division ordering
    let level: Int                 // beast level for this opponent
    let maxGrade: Int              // gene quality of their beasts
    let speciesIDs: [String]       // exactly 4
    let field: FieldCondition
    let rewardLP: Int
    let rewardCoins: Int

    func buildTeam(seed: UInt64) -> BattleTeam {
        var members: [Combatant] = []
        for (i, sid) in speciesIDs.prefix(4).enumerated() {
            let beast = BeastFactory.make(speciesID: sid, level: level, maxGrade: maxGrade, season: 0, seed: seed &+ UInt64(i*131))
            members.append(Combatant(beast: beast))
        }
        var t = BattleTeam(name: trainerName, members: members)
        t.field = field
        return t
    }
}
