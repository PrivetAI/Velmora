import Foundation

// MARK: - Signature ability (passive/active battle trait)
struct SignatureAbility: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let desc: String
}

enum AbilityCatalog {
    static let lookup: [String: SignatureAbility] = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })
    static func by(id: String) -> SignatureAbility {
        lookup[id] ?? SignatureAbility(id: id, name: id.capitalized, desc: "A signature trait.")
    }
    static let all: [SignatureAbility] = [
        // generic / breeding-pool abilities (used as ability alleles)
        SignatureAbility(id: "strike", name: "Strike", desc: "No special effect."),
        SignatureAbility(id: "thickhide", name: "Thick Hide", desc: "Takes 12% less physical damage."),
        SignatureAbility(id: "keeneye", name: "Keen Eye", desc: "+10% accuracy on all moves."),
        SignatureAbility(id: "swift", name: "Swift", desc: "+12% Speed in battle."),
        SignatureAbility(id: "ironwill", name: "Iron Will", desc: "20% chance to resist status effects."),
        SignatureAbility(id: "predator", name: "Predator", desc: "+15% damage when foe is below half HP."),
        SignatureAbility(id: "regen", name: "Regenerate", desc: "Heals 6% HP each turn."),
        SignatureAbility(id: "venomous", name: "Venomous", desc: "+15% chance to inflict status."),
        SignatureAbility(id: "guardian", name: "Guardian", desc: "Shield status lasts an extra turn."),
        SignatureAbility(id: "stormborn", name: "Stormborn", desc: "+15% damage under any field condition."),
        SignatureAbility(id: "vampiric", name: "Vampiric", desc: "Recovers 15% of damage dealt as HP."),
        SignatureAbility(id: "berserk", name: "Berserk", desc: "+20% Attack but takes +10% damage."),
        SignatureAbility(id: "frostcoat", name: "Frost Coat", desc: "Immune to Freeze; resists Aqua."),
        SignatureAbility(id: "emberheart", name: "Ember Heart", desc: "Immune to Burn; +10% Beast damage."),
        SignatureAbility(id: "gale", name: "Galewing", desc: "Priority moves hit 15% harder."),
        SignatureAbility(id: "anchor", name: "Anchor", desc: "Cannot be charmed; +10% Defense."),
        SignatureAbility(id: "lumina", name: "Lumina", desc: "Heals team 4% when switching in."),
        SignatureAbility(id: "umbra", name: "Umbra", desc: "+18% damage in Gloomfog field."),
        SignatureAbility(id: "tactician", name: "Tactician", desc: "First move each battle never misses."),
        SignatureAbility(id: "bulwark", name: "Bulwark", desc: "+18% Defense, -6% Speed."),
    ]
}

// MARK: - Species
struct Species: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let affinity: Affinity
    let bodyShape: BodyShape
    let baseStats: [StatKind: Int]   // base template
    let signatureAbilities: [String] // 2 ids
    let lore: String

    func base(_ k: StatKind) -> Int { baseStats[k] ?? 50 }
    var baseTotal: Int { StatKind.allCases.reduce(0) { $0 + base($1) } }
}

// Distinct silhouette families for custom-Shape portraits.
enum BodyShape: String, Codable, CaseIterable {
    case feline, canine, ursine, raptor, owl, drake
    case serpent, fish, crustacean, frog, turtle, jelly
    case rodent, boar, ram, beetle, mantis, golem
    case sprite, moth, eel, bat, wisp, lynx
    case stag, toad, hawk, slug, imp, hound
}
