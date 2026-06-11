import Foundation

// MARK: - Owned beast instance
struct Beast: Identifiable, Codable, Equatable {
    var id: UUID
    var speciesID: String
    var nickname: String
    var genotype: Genotype
    var level: Int
    var xp: Int
    // Training nudges, each within genetic caps (0...maxTrainBonus per stat).
    var trainBonus: [StatKind: Int]
    // Moves the beast currently knows (move ids), up to 4.
    var knownMoves: [String]
    var parentIDs: [UUID]      // up to 2 (empty for foundation/wild)
    var generation: Int
    var isFavorite: Bool
    var acquiredSeason: Int

    var species: Species { Bestiary.by(id: speciesID) }
    var affinity: Affinity { species.affinity }

    static let maxLevel = 50
    static let maxTrainBonus = 20

    // MARK: Genetic stat caps & values
    // Each stat = base + level scaling + grade contribution + training (capped by grade).
    func statCap(_ k: StatKind) -> Int {
        // The higher the gene grade, the higher allowed training nudge headroom.
        let grade = genotype.statGrade(k)
        return min(Beast.maxTrainBonus, 4 + grade * 3)
    }

    func battleStat(_ k: StatKind) -> Int {
        let baseV = Double(species.base(k))
        let grade = Double(genotype.statGrade(k))
        let lvl = Double(level)
        // level grows the stat; grade is a multiplicative quality factor
        let geneFactor = 0.80 + grade * 0.06   // grade 0 -> 0.80, grade 5 -> 1.10
        let leveled = baseV * (1.0 + lvl * 0.020)
        let trained = Double(trainBonus[k] ?? 0)
        var v = leveled * geneFactor + trained
        if genotype.isPrime { v *= 1.08 }
        return max(1, Int(v.rounded()))
    }

    var maxHP: Int { battleStat(.hp) * 3 + 20 }

    var statTotal: Int { StatKind.allCases.reduce(0) { $0 + battleStat($1) } }

    // Power rating used for sorting / ladder matchmaking.
    var powerRating: Int {
        var r = statTotal + level * 4
        if genotype.isPrime { r += 60 }
        return r
    }

    // Expressed signature abilities (from genotype ability slots; first 2 are signature)
    var signatureAbilityIDs: [String] { Array(genotype.expressedAbilityIDs.prefix(4)) }

    // Moves the beast COULD learn at its level.
    var learnableMoves: [Move] {
        MoveCatalog.moves(for: affinity).filter { $0.learnLevel <= level }
    }

    var knownMoveObjects: [Move] { knownMoves.compactMap { MoveCatalog.by(id: $0) } }

    var xpToNext: Int { level >= Beast.maxLevel ? 0 : 40 + level * 18 }

    var displayName: String { nickname.isEmpty ? species.name : nickname }

    // MARK: Variant key (for Beastiary variant counting)
    // A "notable variant" = species + (Prime? / color phenotype band).
    var variantKey: String {
        let band = genotype.phenotypeColor % 3
        return "\(speciesID)_\(genotype.isPrime ? "prime" : "v\(band)")"
    }
}

// MARK: - Beast factory
enum BeastFactory {
    static func randomGenotype(species: Species, maxGrade: Int, seed: UInt64) -> Genotype {
        var rng = SeededRNG(seed: seed)
        // Allele grades live on a 0...5 scale; clamp whatever quality tier callers request.
        let cap = min(5, max(0, maxGrade))
        // High-tier opponents (request > 5) also get a raised floor so their genes skew strong.
        let floor = maxGrade > 5 ? min(cap, maxGrade - 5) : 0
        func trait() -> TraitAllele { TraitAllele(value: rng.int(0...5), dominance: rng.int(0...3)) }
        var stats: [StatKind: [StatAllele]] = [:]
        for k in StatKind.allCases {
            stats[k] = [StatAllele(grade: rng.int(floor...cap)), StatAllele(grade: rng.int(floor...cap))]
        }
        // Ability slots: first two seeded from species signatures, last two from generic pool.
        let sig = species.signatureAbilities
        let pool = ["strike", "swift", "keeneye", "thickhide", "ironwill", "regen", "venomous", "predator"]
        var abilities: [[AbilityAllele]] = []
        for slot in 0..<4 {
            if slot < sig.count {
                abilities.append([
                    AbilityAllele(abilityID: sig[slot], dominance: rng.int(1...3)),
                    AbilityAllele(abilityID: pool[rng.int(0...pool.count-1)], dominance: rng.int(0...2))
                ])
            } else {
                abilities.append([
                    AbilityAllele(abilityID: pool[rng.int(0...pool.count-1)], dominance: rng.int(0...3)),
                    AbilityAllele(abilityID: pool[rng.int(0...pool.count-1)], dominance: rng.int(0...3))
                ])
            }
        }
        let prime = rng.next() < Breeding.primeChance
        return Genotype(colorA: trait(), colorB: trait(), patternA: trait(), patternB: trait(),
                        stats: stats, abilities: abilities, isPrime: prime)
    }

    static func make(speciesID: String, level: Int, maxGrade: Int, season: Int, seed: UInt64) -> Beast {
        let sp = Bestiary.by(id: speciesID)
        let geno = randomGenotype(species: sp, maxGrade: maxGrade, seed: seed)
        var b = Beast(id: UUID(), speciesID: speciesID, nickname: "", genotype: geno,
                      level: level, xp: 0, trainBonus: [:], knownMoves: [],
                      parentIDs: [], generation: 1, isFavorite: false, acquiredSeason: season)
        b.knownMoves = defaultMoves(for: b)
        return b
    }

    static func defaultMoves(for beast: Beast) -> [String] {
        let learn = beast.learnableMoves.sorted { $0.learnLevel > $1.learnLevel }
        return Array(learn.prefix(4).map { $0.id })
    }

    // Offspring from a breeding cross.
    static func offspring(from p1: Beast, _ p2: Beast, season: Int, seed: UInt64) -> Beast {
        // Offspring species: inherit one parent's species (matronly bias via seed).
        var rng = SeededRNG(seed: seed)
        let speciesID = rng.next() < 0.5 ? p1.speciesID : p2.speciesID
        let geno = Breeding.cross(p1.genotype, p2.genotype, seed: seed &+ 7777)
        var b = Beast(id: UUID(), speciesID: speciesID, nickname: "", genotype: geno,
                      level: 1, xp: 0, trainBonus: [:], knownMoves: [],
                      parentIDs: [p1.id, p2.id],
                      generation: max(p1.generation, p2.generation) + 1,
                      isFavorite: false, acquiredSeason: season)
        b.knownMoves = defaultMoves(for: b)
        return b
    }
}
