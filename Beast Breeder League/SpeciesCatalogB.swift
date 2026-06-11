import Foundation

// MARK: - Species Catalog Part B (Terra, Spark, Gloom — 15 species)
enum SpeciesCatalogB {
    static func st(_ hp: Int,_ atk: Int,_ def: Int,_ spd: Int,_ foc: Int,_ will: Int) -> [StatKind: Int] {
        [.hp: hp, .atk: atk, .def: def, .spd: spd, .foc: foc, .will: will]
    }

    // ---- TERRA ----
    static let terra: [Species] = [
        Species(id: "sp_boulderram", name: "Boulderram", affinity: .terra, bodyShape: .ram,
                baseStats: st(92, 84, 88, 48, 40, 56),
                signatureAbilities: ["bulwark", "berserk"],
                lore: "A mountain ram that headbutts boulders to dust. A textbook Terra bruiser."),
        Species(id: "sp_stonebeetle", name: "Stonebeetle", affinity: .terra, bodyShape: .beetle,
                baseStats: st(84, 70, 98, 44, 50, 60),
                signatureAbilities: ["thickhide", "anchor"],
                lore: "A boulder-shelled beetle. Its Defense alleles are the most sought-after in the wall meta."),
        Species(id: "sp_thornstag", name: "Thornstag", affinity: .terra, bodyShape: .stag,
                baseStats: st(80, 78, 72, 70, 66, 62),
                signatureAbilities: ["venomous", "regen"],
                lore: "A bramble-antlered stag. Balanced and breedable into countless competitive lines."),
        Species(id: "sp_golemoss", name: "Golemoss", affinity: .terra, bodyShape: .golem,
                baseStats: st(100, 76, 94, 30, 48, 72),
                signatureAbilities: ["guardian", "bulwark"],
                lore: "A moss-clad earth golem, slow as bedrock and just as unyielding."),
        Species(id: "sp_burrowtoad", name: "Burrowtoad", affinity: .terra, bodyShape: .toad,
                baseStats: st(86, 72, 70, 60, 64, 68),
                signatureAbilities: ["regen", "venomous"],
                lore: "A digging toad that ambushes from below. Popular for poison-pivot teams."),
    ]

    // ---- SPARK ----
    static let spark: [Species] = [
        Species(id: "sp_voltlyx", name: "Voltlyx", affinity: .spark, bodyShape: .lynx,
                baseStats: st(64, 74, 52, 96, 86, 50),
                signatureAbilities: ["swift", "stormborn"],
                lore: "A crackling lynx that streaks across the arena trailing sparks. A premier Spark lead."),
        Species(id: "sp_dynamouse", name: "Dynamouse", affinity: .spark, bodyShape: .rodent,
                baseStats: st(56, 66, 46, 98, 88, 48),
                signatureAbilities: ["swift", "keeneye"],
                lore: "A hyper rodent generating static at a touch. The fastest beast in the entire league."),
        Species(id: "sp_arcdrake", name: "Arcdrake", affinity: .spark, bodyShape: .drake,
                baseStats: st(78, 80, 64, 76, 92, 58),
                signatureAbilities: ["stormborn", "berserk"],
                lore: "A young storm-drake whose breath is raw voltage. A Master-tier offensive cornerstone."),
        Species(id: "sp_glimmerfly", name: "Glimmerfly", affinity: .spark, bodyShape: .moth,
                baseStats: st(60, 56, 50, 88, 94, 62),
                signatureAbilities: ["keeneye", "lumina"],
                lore: "A luminous insect that bends current into light. A glass-cannon special attacker."),
        Species(id: "sp_thundram", name: "Thundram", affinity: .spark, bodyShape: .ram,
                baseStats: st(82, 84, 70, 66, 78, 56),
                signatureAbilities: ["stormborn", "ironwill"],
                lore: "A charged ram whose horns conduct lightning. Bulky enough to abuse field conditions."),
    ]

    // ---- GLOOM ----
    static let gloom: [Species] = [
        Species(id: "sp_shadepaw", name: "Shadepaw", affinity: .gloom, bodyShape: .hound,
                baseStats: st(70, 82, 58, 84, 74, 54),
                signatureAbilities: ["vampiric", "umbra"],
                lore: "A shadow-hound that hunts at the edge of sight. The signature Gloom aggressor."),
        Species(id: "sp_wispmaw", name: "Wispmaw", affinity: .gloom, bodyShape: .wisp,
                baseStats: st(66, 60, 56, 80, 92, 70),
                signatureAbilities: ["umbra", "lumina"],
                lore: "A drifting maw of cold flame. Its Focus lines are the heart of Gloom control."),
        Species(id: "sp_dreadimp", name: "Dreadimp", affinity: .gloom, bodyShape: .imp,
                baseStats: st(62, 78, 54, 86, 84, 58),
                signatureAbilities: ["venomous", "vampiric"],
                lore: "A cackling imp that thrives on inflicted misery. The premier status-stacker."),
        Species(id: "sp_nightslug", name: "Nightslug", affinity: .gloom, bodyShape: .slug,
                baseStats: st(94, 58, 84, 36, 70, 78),
                signatureAbilities: ["regen", "ironwill"],
                lore: "A patient void-slug that simply outlasts. A defensive Gloom pivot."),
        Species(id: "sp_umbraeel", name: "Umbraeel", affinity: .gloom, bodyShape: .eel,
                baseStats: st(74, 84, 60, 82, 86, 52),
                signatureAbilities: ["vampiric", "umbra"],
                lore: "A serpentine eel of living darkness. A Legend-tier sweeper when bred for Prime."),
    ]

    static let all: [Species] = terra + spark + gloom
}

// MARK: - Master species registry
enum Bestiary {
    static let species: [Species] = SpeciesCatalogA.all + SpeciesCatalogB.all
    static let lookup: [String: Species] = Dictionary(uniqueKeysWithValues: species.map { ($0.id, $0) })
    static func by(id: String) -> Species { lookup[id] ?? species[0] }
    static func species(for affinity: Affinity) -> [Species] { species.filter { $0.affinity == affinity } }
}
