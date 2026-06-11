import Foundation

// MARK: - Genetics Model (centerpiece)
// Each beast has a genotype: 2 alleles per locus.
// Loci: color, pattern, 6 stats (HP/Atk/Def/Spd/Foc/Will), 4 ability slots.

enum StatKind: String, Codable, CaseIterable, Identifiable {
    case hp = "HP", atk = "Atk", def = "Def", spd = "Spd", foc = "Foc", will = "Will"
    var id: String { rawValue }
    var full: String {
        switch self {
        case .hp: return "Health"
        case .atk: return "Attack"
        case .def: return "Defense"
        case .spd: return "Speed"
        case .foc: return "Focus"
        case .will: return "Will"
        }
    }
}

// A stat allele carries a grade 0...5 (F..S). Higher grades are dominant.
// Phenotype stat value derived from species base + allele grades.
struct StatAllele: Codable, Equatable, Hashable {
    var grade: Int   // 0 (weak) ... 5 (Prime-tier)
    static func random(maxGrade: Int = 4) -> StatAllele {
        StatAllele(grade: Int.random(in: 0...maxGrade))
    }
    var letter: String {
        switch grade {
        case 5: return "S"
        case 4: return "A"
        case 3: return "B"
        case 2: return "C"
        case 1: return "D"
        default: return "F"
        }
    }
}

// Color & pattern alleles each have a dominance rank; higher rank shows.
struct TraitAllele: Codable, Equatable, Hashable {
    var value: Int        // index into palette / pattern table
    var dominance: Int    // higher = dominant
}

// Ability allele: an ability id, with dominance. Recessive abilities can hide.
struct AbilityAllele: Codable, Equatable, Hashable {
    var abilityID: String
    var dominance: Int
}

struct Genotype: Codable, Equatable, Hashable {
    // Two alleles per locus.
    var colorA: TraitAllele
    var colorB: TraitAllele
    var patternA: TraitAllele
    var patternB: TraitAllele

    var stats: [StatKind: [StatAllele]]   // each kind -> [allele1, allele2]
    var abilities: [[AbilityAllele]]       // 4 slots, each [allele1, allele2]

    var isPrime: Bool

    // MARK: Phenotype derivations
    var phenotypeColor: Int {
        colorA.dominance >= colorB.dominance ? colorA.value : colorB.value
    }
    var phenotypePattern: Int {
        patternA.dominance >= patternB.dominance ? patternA.value : patternB.value
    }

    // Expressed stat grade = max of the two alleles (dominant high grade), with
    // a small heterozygous bonus when both alleles are strong.
    func statGrade(_ k: StatKind) -> Int {
        let pair = stats[k] ?? [StatAllele(grade: 1), StatAllele(grade: 1)]
        let hi = max(pair[0].grade, pair[1].grade)
        let lo = min(pair[0].grade, pair[1].grade)
        var g = hi
        if lo >= 3 && hi >= 3 { g = min(5, hi + 1) }  // synergy when both strong
        if isPrime { g = min(5, g + 1) }
        return min(5, max(0, g))
    }

    // Expressed abilities: from each slot, the dominant allele's ability id.
    var expressedAbilityIDs: [String] {
        abilities.map { slot in
            slot[0].dominance >= slot[1].dominance ? slot[0].abilityID : slot[1].abilityID
        }
    }

    // Hidden (recessive) ability ids — the non-expressed allele per slot.
    var recessiveAbilityIDs: [String] {
        abilities.map { slot in
            slot[0].dominance >= slot[1].dominance ? slot[1].abilityID : slot[0].abilityID
        }
    }
}

// MARK: - Breeding engine
enum Breeding {
    // Mendelian: each parent contributes one random allele per locus.
    // Mutation: small chance to bump a stat grade or flip a trait.
    static let mutationChance = 0.06
    static let primeChance = 1.0 / 64.0

    static func pick<T>(_ a: T, _ b: T, rng: inout SeededRNG) -> T {
        rng.next() < 0.5 ? a : b
    }

    static func cross(_ p1: Genotype, _ p2: Genotype, seed: UInt64) -> Genotype {
        var rng = SeededRNG(seed: seed)
        // color
        let cA = pick(p1.colorA, p1.colorB, rng: &rng)
        let cB = pick(p2.colorA, p2.colorB, rng: &rng)
        // pattern
        let pA = pick(p1.patternA, p1.patternB, rng: &rng)
        let pB = pick(p2.patternA, p2.patternB, rng: &rng)
        // stats
        var newStats: [StatKind: [StatAllele]] = [:]
        for k in StatKind.allCases {
            let s1 = p1.stats[k] ?? [StatAllele(grade: 1), StatAllele(grade: 1)]
            let s2 = p2.stats[k] ?? [StatAllele(grade: 1), StatAllele(grade: 1)]
            var a1 = pick(s1[0], s1[1], rng: &rng)
            var a2 = pick(s2[0], s2[1], rng: &rng)
            if rng.next() < mutationChance { a1.grade = min(5, a1.grade + (rng.next() < 0.7 ? 1 : -1)); a1.grade = max(0, a1.grade) }
            if rng.next() < mutationChance { a2.grade = min(5, a2.grade + (rng.next() < 0.7 ? 1 : -1)); a2.grade = max(0, a2.grade) }
            newStats[k] = [a1, a2]
        }
        // abilities (4 slots)
        var newAbilities: [[AbilityAllele]] = []
        for slot in 0..<4 {
            let s1 = slot < p1.abilities.count ? p1.abilities[slot] : [AbilityAllele(abilityID: "strike", dominance: 1), AbilityAllele(abilityID: "strike", dominance: 1)]
            let s2 = slot < p2.abilities.count ? p2.abilities[slot] : [AbilityAllele(abilityID: "strike", dominance: 1), AbilityAllele(abilityID: "strike", dominance: 1)]
            let a1 = pick(s1[0], s1[1], rng: &rng)
            let a2 = pick(s2[0], s2[1], rng: &rng)
            newAbilities.append([a1, a2])
        }
        let prime = rng.next() < primeChance
        return Genotype(colorA: cA, colorB: cB, patternA: pA, patternB: pB,
                        stats: newStats, abilities: newAbilities, isPrime: prime)
    }

    // MARK: Inheritance preview (Punnett-style outcome probabilities, sum to 100%)
    // For a given stat, compute distribution of EXPRESSED grade of offspring,
    // considering the 4 equally-likely allele combinations.
    static func statOutcomeDistribution(_ p1: Genotype, _ p2: Genotype, _ k: StatKind) -> [(grade: Int, prob: Double)] {
        let s1 = p1.stats[k] ?? [StatAllele(grade: 1), StatAllele(grade: 1)]
        let s2 = p2.stats[k] ?? [StatAllele(grade: 1), StatAllele(grade: 1)]
        var counts: [Int: Int] = [:]
        // 2 choices from parent1 x 2 choices from parent2 = 4 combos, each 25%
        for a in s1 {
            for b in s2 {
                let hi = max(a.grade, b.grade)
                let lo = min(a.grade, b.grade)
                var g = hi
                if lo >= 3 && hi >= 3 { g = min(5, hi + 1) }
                counts[g, default: 0] += 1
            }
        }
        let total = 4.0
        return counts.sorted { $0.key > $1.key }.map { (grade: $0.key, prob: Double($0.value)/total) }
    }

    // Color phenotype outcome distribution (sums to 100%).
    static func colorOutcomeDistribution(_ p1: Genotype, _ p2: Genotype) -> [(value: Int, prob: Double)] {
        let opts1 = [p1.colorA, p1.colorB]
        let opts2 = [p2.colorA, p2.colorB]
        var counts: [Int: Int] = [:]
        for a in opts1 {
            for b in opts2 {
                let v = a.dominance >= b.dominance ? a.value : b.value
                counts[v, default: 0] += 1
            }
        }
        return counts.sorted { $0.value > $1.value }.map { (value: $0.key, prob: Double($0.value)/4.0) }
    }

    // Ability outcome per slot: expressed ability id distribution (sums to 100%).
    static func abilityOutcomeDistribution(_ p1: Genotype, _ p2: Genotype, slot: Int) -> [(abilityID: String, prob: Double)] {
        guard slot < p1.abilities.count, slot < p2.abilities.count else { return [] }
        let opts1 = p1.abilities[slot]
        let opts2 = p2.abilities[slot]
        var counts: [String: Int] = [:]
        for a in opts1 {
            for b in opts2 {
                let id = a.dominance >= b.dominance ? a.abilityID : b.abilityID
                counts[id, default: 0] += 1
            }
        }
        return counts.sorted { $0.value > $1.value }.map { (abilityID: $0.key, prob: Double($0.value)/4.0) }
    }

    // Prime probability shown in preview.
    static var primePercent: Double { primeChance }
}

// MARK: - Deterministic RNG
struct SeededRNG {
    private var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 0x9E3779B97F4A7C15 : seed }
    mutating func nextU64() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
    mutating func next() -> Double {
        return Double(nextU64() >> 11) / Double(1 << 53)
    }
    mutating func int(_ range: ClosedRange<Int>) -> Int {
        let span = UInt64(range.upperBound - range.lowerBound + 1)
        return range.lowerBound + Int(nextU64() % span)
    }
}
