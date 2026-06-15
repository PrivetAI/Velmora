import Foundation

// MARK: - Cup tournaments (6 single-elimination bracket events)
struct CupRule {
    enum Restriction { case affinityOnly(Affinity), noPrimes, maxLevel(Int), singleAffinityTeam, none }
    let restriction: Restriction
    let text: String
}

struct Cup: Identifiable {
    let id: String
    let name: String
    let theme: String
    let rule: CupRule
    let opponentIDs: [String]   // 3 rounds (quarter is implied as 4 -> handcrafted as 3 sequential)
    let trophyName: String
    let rewardCoins: Int
    let rewardEssence: Int
    let rewardLP: Int

    func eligible(_ beasts: [Beast]) -> Bool {
        switch rule.restriction {
        case .affinityOnly(let a): return beasts.allSatisfy { $0.affinity == a }
        case .noPrimes: return beasts.allSatisfy { !$0.genotype.isPrime }
        case .maxLevel(let l): return beasts.allSatisfy { $0.level <= l }
        case .singleAffinityTeam:
            let affs = Set(beasts.map { $0.affinity })
            return affs.count == 1
        case .none: return true
        }
    }
}

enum CupData {
    static let all: [Cup] = [
        Cup(id: "cup_aqua", name: "Aqua Cup", theme: "Aqua-only bracket", rule: CupRule(restriction: .affinityOnly(.aqua), text: "All four beasts must be Aqua affinity."),
            opponentIDs: ["op_b4","op_s4","op_p5"], trophyName: "Tidecrest Trophy", rewardCoins: 800, rewardEssence: 20, rewardLP: 60),
        Cup(id: "cup_purity", name: "Purity Cup", theme: "No Primes allowed", rule: CupRule(restriction: .noPrimes, text: "No Prime variants permitted."),
            opponentIDs: ["op_g5","op_p1","op_d1"], trophyName: "Common Crown", rewardCoins: 900, rewardEssence: 22, rewardLP: 70),
        Cup(id: "cup_rookie", name: "Rookie Cup", theme: "Level 25 cap", rule: CupRule(restriction: .maxLevel(25), text: "All beasts must be level 25 or below."),
            opponentIDs: ["op_b6","op_s6","op_g1"], trophyName: "Sapling Shield", rewardCoins: 600, rewardEssence: 16, rewardLP: 50),
        Cup(id: "cup_mono", name: "Monotype Cup", theme: "Single affinity team", rule: CupRule(restriction: .singleAffinityTeam, text: "Every beast must share one affinity."),
            opponentIDs: ["op_g3","op_p3","op_d4"], trophyName: "Unity Banner", rewardCoins: 1000, rewardEssence: 24, rewardLP: 80),
        Cup(id: "cup_storm", name: "Stormfront Cup", theme: "Spark showcase", rule: CupRule(restriction: .none, text: "Open bracket under permanent Stormfront."),
            opponentIDs: ["op_s6","op_d2","op_m4"], trophyName: "Voltaic Chalice", rewardCoins: 1100, rewardEssence: 26, rewardLP: 90),
        Cup(id: "cup_grand", name: "Grand Championship", theme: "Open elite gauntlet", rule: CupRule(restriction: .none, text: "The ultimate open bracket of champions."),
            opponentIDs: ["op_d6","op_m5","op_l5"], trophyName: "Grand League Cup", rewardCoins: 2000, rewardEssence: 40, rewardLP: 150),
    ]
    static func by(id: String) -> Cup? { all.first { $0.id == id } }
}

// MARK: - Expedition biomes & encounter tables
struct Encounter {
    let speciesID: String
    let weight: Int        // relative chance
    let isRare: Bool
    let minLevel: Int
    let maxLevel: Int
}

struct Biome: Identifiable {
    let id: String
    let name: String
    let desc: String
    let affinityFocus: Affinity
    let cost: Int                 // coins per expedition
    let unlockDivision: Division  // division needed to unlock
    let encounters: [Encounter]

    // Weighted pick.
    func roll(seed: UInt64) -> Encounter {
        var rng = SeededRNG(seed: seed)
        let total = encounters.reduce(0) { $0 + $1.weight }
        var pick = rng.int(1...max(1,total))
        for e in encounters {
            if pick <= e.weight { return e }
            pick -= e.weight
        }
        return encounters[0]
    }
}

enum BiomeData {
    static let all: [Biome] = [
        Biome(id: "bio_meadow", name: "Sunlit Meadow", desc: "Rolling grasslands where common Beasts roam.", affinityFocus: .beast, cost: 80, unlockDivision: .bronze, encounters: [
            Encounter(speciesID: "sp_fangrove", weight: 35, isRare: false, minLevel: 3, maxLevel: 8),
            Encounter(speciesID: "sp_grizzlon", weight: 25, isRare: false, minLevel: 4, maxLevel: 9),
            Encounter(speciesID: "sp_tuskar", weight: 20, isRare: false, minLevel: 4, maxLevel: 9),
            Encounter(speciesID: "sp_nightlynx", weight: 14, isRare: false, minLevel: 5, maxLevel: 10),
            Encounter(speciesID: "sp_pridemane", weight: 6, isRare: true, minLevel: 6, maxLevel: 11),
        ]),
        Biome(id: "bio_cliffs", name: "Windswept Cliffs", desc: "Sheer cliffs where Aero beasts ride thermals.", affinityFocus: .aero, cost: 90, unlockDivision: .bronze, encounters: [
            Encounter(speciesID: "sp_zephyrus", weight: 32, isRare: false, minLevel: 3, maxLevel: 8),
            Encounter(speciesID: "sp_skiffbat", weight: 26, isRare: false, minLevel: 4, maxLevel: 9),
            Encounter(speciesID: "sp_galehawk", weight: 22, isRare: false, minLevel: 4, maxLevel: 9),
            Encounter(speciesID: "sp_duskmoth", weight: 14, isRare: false, minLevel: 5, maxLevel: 10),
            Encounter(speciesID: "sp_stratowl", weight: 6, isRare: true, minLevel: 6, maxLevel: 11),
        ]),
        Biome(id: "bio_reef", name: "Coral Reef", desc: "Vibrant shallows teeming with Aqua life.", affinityFocus: .aqua, cost: 110, unlockDivision: .silver, encounters: [
            Encounter(speciesID: "sp_coralfin", weight: 32, isRare: false, minLevel: 8, maxLevel: 14),
            Encounter(speciesID: "sp_mirefrog", weight: 26, isRare: false, minLevel: 8, maxLevel: 14),
            Encounter(speciesID: "sp_brineclaw", weight: 22, isRare: false, minLevel: 9, maxLevel: 15),
            Encounter(speciesID: "sp_glaciturtle", weight: 14, isRare: false, minLevel: 10, maxLevel: 16),
            Encounter(speciesID: "sp_tidewyrm", weight: 6, isRare: true, minLevel: 11, maxLevel: 17),
        ]),
        Biome(id: "bio_canyon", name: "Stone Canyon", desc: "Ancient ravines where Terra giants slumber.", affinityFocus: .terra, cost: 130, unlockDivision: .gold, encounters: [
            Encounter(speciesID: "sp_boulderram", weight: 30, isRare: false, minLevel: 14, maxLevel: 20),
            Encounter(speciesID: "sp_stonebeetle", weight: 26, isRare: false, minLevel: 14, maxLevel: 20),
            Encounter(speciesID: "sp_burrowtoad", weight: 22, isRare: false, minLevel: 15, maxLevel: 21),
            Encounter(speciesID: "sp_thornstag", weight: 16, isRare: false, minLevel: 16, maxLevel: 22),
            Encounter(speciesID: "sp_golemoss", weight: 6, isRare: true, minLevel: 17, maxLevel: 23),
        ]),
        Biome(id: "bio_storm", name: "Thunder Plateau", desc: "A charged highland crackling with Spark beasts.", affinityFocus: .spark, cost: 160, unlockDivision: .platinum, encounters: [
            Encounter(speciesID: "sp_dynamouse", weight: 30, isRare: false, minLevel: 22, maxLevel: 28),
            Encounter(speciesID: "sp_voltlyx", weight: 26, isRare: false, minLevel: 22, maxLevel: 28),
            Encounter(speciesID: "sp_glimmerfly", weight: 22, isRare: false, minLevel: 23, maxLevel: 29),
            Encounter(speciesID: "sp_thundram", weight: 16, isRare: false, minLevel: 24, maxLevel: 30),
            Encounter(speciesID: "sp_arcdrake", weight: 6, isRare: true, minLevel: 25, maxLevel: 31),
        ]),
        Biome(id: "bio_void", name: "Gloaming Hollow", desc: "A shadowed vale where rare Gloom beasts gather.", affinityFocus: .gloom, cost: 200, unlockDivision: .diamond, encounters: [
            Encounter(speciesID: "sp_shadepaw", weight: 28, isRare: false, minLevel: 30, maxLevel: 38),
            Encounter(speciesID: "sp_nightslug", weight: 24, isRare: false, minLevel: 30, maxLevel: 38),
            Encounter(speciesID: "sp_dreadimp", weight: 22, isRare: false, minLevel: 31, maxLevel: 39),
            Encounter(speciesID: "sp_wispmaw", weight: 18, isRare: false, minLevel: 32, maxLevel: 40),
            Encounter(speciesID: "sp_umbraeel", weight: 8, isRare: true, minLevel: 33, maxLevel: 42),
        ]),
    ]
    static func by(id: String) -> Biome? { all.first { $0.id == id } }
}
