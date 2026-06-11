import Foundation

// MARK: - Status effects
enum StatusEffect: String, Codable, CaseIterable {
    case poison, burn, freeze, charm, shield, rally, none

    var label: String {
        switch self {
        case .poison: return "Poison"
        case .burn: return "Burn"
        case .freeze: return "Freeze"
        case .charm: return "Charm"
        case .shield: return "Shield"
        case .rally: return "Rally"
        case .none: return "None"
        }
    }
    var isDebuff: Bool {
        switch self {
        case .poison, .burn, .freeze, .charm: return true
        default: return false
        }
    }
}

enum MoveCategory: String, Codable { case physical, focus, support }

struct Move: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let affinity: Affinity
    let category: MoveCategory
    let power: Int          // 0 for pure status/support
    let accuracy: Int       // percent
    let learnLevel: Int     // level at which a beast can learn it
    let inflicts: StatusEffect
    let inflictChance: Int  // percent
    let priority: Int       // higher goes first (ties broken by Spd)
    let desc: String

    var isAttack: Bool { power > 0 }
}

// MARK: - Field conditions
enum FieldCondition: String, Codable, CaseIterable {
    case none, stormfront, floodtide, quakeland, emberveil, gloomfog, gale

    var label: String {
        switch self {
        case .none: return "Clear Field"
        case .stormfront: return "Stormfront"
        case .floodtide: return "Floodtide"
        case .quakeland: return "Quakeland"
        case .emberveil: return "Emberveil"
        case .gloomfog: return "Gloomfog"
        case .gale: return "Gale"
        }
    }
    // Boosts moves of a given affinity by 20%.
    var boostedAffinity: Affinity? {
        switch self {
        case .stormfront: return .spark
        case .floodtide: return .aqua
        case .quakeland: return .terra
        case .emberveil: return .beast
        case .gloomfog: return .gloom
        case .gale: return .aero
        case .none: return nil
        }
    }
}
