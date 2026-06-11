import Foundation

// MARK: - Species Catalog Part A (Beast, Aero, Aqua — 15 species)
enum SpeciesCatalogA {
    static func st(_ hp: Int,_ atk: Int,_ def: Int,_ spd: Int,_ foc: Int,_ will: Int) -> [StatKind: Int] {
        [.hp: hp, .atk: atk, .def: def, .spd: spd, .foc: foc, .will: will]
    }

    // ---- BEAST ----
    static let beast: [Species] = [
        Species(id: "sp_grizzlon", name: "Grizzlon", affinity: .beast, bodyShape: .ursine,
                baseStats: st(95, 88, 80, 45, 40, 62),
                signatureAbilities: ["thickhide", "berserk"],
                lore: "A mountain bruiser whose roar echoes across valleys. Slow but punishing, Grizzlon anchors many Bronze-tier brawler teams."),
        Species(id: "sp_fangrove", name: "Fangrove", affinity: .beast, bodyShape: .canine,
                baseStats: st(70, 82, 58, 88, 50, 55),
                signatureAbilities: ["predator", "swift"],
                lore: "A pack hunter that thrives on momentum. Fangrove's lineage is prized for its blistering Speed alleles."),
        Species(id: "sp_pridemane", name: "Pridemane", affinity: .beast, bodyShape: .feline,
                baseStats: st(78, 92, 64, 72, 48, 60),
                signatureAbilities: ["predator", "emberheart"],
                lore: "The arena's classic apex feline. Pridemane breeders chase high Attack and Will lines for ladder dominance."),
        Species(id: "sp_tuskar", name: "Tuskar", affinity: .beast, bodyShape: .boar,
                baseStats: st(90, 80, 86, 50, 38, 58),
                signatureAbilities: ["bulwark", "berserk"],
                lore: "A charging tusked brute. Its dense hide makes it a wall that hits back hard."),
        Species(id: "sp_nightlynx", name: "Nightlynx", affinity: .beast, bodyShape: .lynx,
                baseStats: st(66, 84, 56, 94, 58, 50),
                signatureAbilities: ["swift", "keeneye"],
                lore: "A twilight stalker. Fastest of the Beast line and a staple lead in aggro compositions."),
    ]

    // ---- AERO ----
    static let aero: [Species] = [
        Species(id: "sp_zephyrus", name: "Zephyrus", affinity: .aero, bodyShape: .raptor,
                baseStats: st(64, 70, 52, 96, 78, 50),
                signatureAbilities: ["gale", "swift"],
                lore: "A wind-rider falcon that opens matches with brutal priority dives."),
        Species(id: "sp_stratowl", name: "Stratowl", affinity: .aero, bodyShape: .owl,
                baseStats: st(72, 58, 60, 74, 90, 66),
                signatureAbilities: ["keeneye", "tactician"],
                lore: "A high-altitude owl prized for Focus. Stratowl lines define the Aero control archetype."),
        Species(id: "sp_galehawk", name: "Galehawk", affinity: .aero, bodyShape: .hawk,
                baseStats: st(60, 78, 50, 92, 72, 48),
                signatureAbilities: ["gale", "stormborn"],
                lore: "A storm-chaser hawk that grows stronger as the field turns wild."),
        Species(id: "sp_duskmoth", name: "Duskmoth", affinity: .aero, bodyShape: .moth,
                baseStats: st(68, 50, 56, 80, 84, 70),
                signatureAbilities: ["lumina", "venomous"],
                lore: "A dusk-winged moth whose scales soothe allies and bewitch foes."),
        Species(id: "sp_skiffbat", name: "Skiffbat", affinity: .aero, bodyShape: .bat,
                baseStats: st(62, 66, 48, 90, 80, 52),
                signatureAbilities: ["vampiric", "swift"],
                lore: "A nimble cave-flier that drains stamina mid-air. A meta pick for sustain teams."),
    ]

    // ---- AQUA ----
    static let aqua: [Species] = [
        Species(id: "sp_tidewyrm", name: "Tidewyrm", affinity: .aqua, bodyShape: .serpent,
                baseStats: st(82, 72, 70, 64, 86, 60),
                signatureAbilities: ["frostcoat", "regen"],
                lore: "A coiling sea-serpent that recycles tide energy to mend its wounds."),
        Species(id: "sp_coralfin", name: "Coralfin", affinity: .aqua, bodyShape: .fish,
                baseStats: st(74, 60, 78, 70, 80, 64),
                signatureAbilities: ["guardian", "frostcoat"],
                lore: "A reef guardian fish whose mist heals the whole stable. A Diamond-tier support staple."),
        Species(id: "sp_brineclaw", name: "Brineclaw", affinity: .aqua, bodyShape: .crustacean,
                baseStats: st(80, 82, 90, 40, 56, 58),
                signatureAbilities: ["bulwark", "anchor"],
                lore: "An armored crab-beast. Nearly immovable, it stalls enemy offense for days."),
        Species(id: "sp_mirefrog", name: "Mirefrog", affinity: .aqua, bodyShape: .frog,
                baseStats: st(78, 64, 60, 78, 76, 66),
                signatureAbilities: ["venomous", "regen"],
                lore: "A bog-dwelling frog whose toxins are bred for status-stack teams."),
        Species(id: "sp_glaciturtle", name: "Glaciturtle", affinity: .aqua, bodyShape: .turtle,
                baseStats: st(96, 56, 96, 32, 64, 70),
                signatureAbilities: ["frostcoat", "guardian"],
                lore: "An ancient ice-shelled tortoise. The bulkiest beast in the league by raw HP and Defense."),
    ]

    static let all: [Species] = beast + aero + aqua
}
