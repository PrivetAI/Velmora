import Foundation

// MARK: - 48-move pool (8 per affinity), learned by level.
enum MoveCatalog {
    static let all: [Move] = beast + aero + aqua + terra + spark + gloom

    static func by(id: String) -> Move? { lookup[id] }
    static let lookup: [String: Move] = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    static func moves(for affinity: Affinity) -> [Move] {
        all.filter { $0.affinity == affinity }.sorted { $0.learnLevel < $1.learnLevel }
    }

    // MARK: Beast
    static let beast: [Move] = [
        Move(id: "b_rake", name: "Rake", affinity: .beast, category: .physical, power: 40, accuracy: 100, learnLevel: 1, inflicts: .none, inflictChance: 0, priority: 0, desc: "A quick clawing strike."),
        Move(id: "b_pounce", name: "Pounce", affinity: .beast, category: .physical, power: 55, accuracy: 95, learnLevel: 4, inflicts: .none, inflictChance: 0, priority: 1, desc: "Leaps first; high priority."),
        Move(id: "b_maul", name: "Maul", affinity: .beast, category: .physical, power: 75, accuracy: 90, learnLevel: 9, inflicts: .none, inflictChance: 0, priority: 0, desc: "A heavy bite."),
        Move(id: "b_roar", name: "Battle Roar", affinity: .beast, category: .support, power: 0, accuracy: 100, learnLevel: 12, inflicts: .rally, inflictChance: 100, priority: 0, desc: "Rallies self, raising Attack."),
        Move(id: "b_savage", name: "Savage Lunge", affinity: .beast, category: .physical, power: 90, accuracy: 85, learnLevel: 18, inflicts: .none, inflictChance: 0, priority: 0, desc: "A reckless powerful lunge."),
        Move(id: "b_rend", name: "Rend", affinity: .beast, category: .physical, power: 65, accuracy: 100, learnLevel: 22, inflicts: .poison, inflictChance: 30, priority: 0, desc: "Wounds may fester (Poison)."),
        Move(id: "b_frenzy", name: "Frenzy", affinity: .beast, category: .physical, power: 95, accuracy: 90, learnLevel: 30, inflicts: .rally, inflictChance: 40, priority: 0, desc: "Wild attack that can rally."),
        Move(id: "b_apex", name: "Apex Fang", affinity: .beast, category: .physical, power: 120, accuracy: 90, learnLevel: 40, inflicts: .none, inflictChance: 0, priority: 0, desc: "The strike of an apex predator."),
    ]

    // MARK: Aero
    static let aero: [Move] = [
        Move(id: "a_gust", name: "Gust", affinity: .aero, category: .focus, power: 38, accuracy: 100, learnLevel: 1, inflicts: .none, inflictChance: 0, priority: 0, desc: "A sharp burst of wind."),
        Move(id: "a_dive", name: "Sky Dive", affinity: .aero, category: .physical, power: 60, accuracy: 95, learnLevel: 5, inflicts: .none, inflictChance: 0, priority: 1, desc: "Dives in fast; high priority."),
        Move(id: "a_cyclone", name: "Cyclone", affinity: .aero, category: .focus, power: 70, accuracy: 90, learnLevel: 10, inflicts: .none, inflictChance: 0, priority: 0, desc: "A spinning vortex."),
        Move(id: "a_updraft", name: "Updraft", affinity: .aero, category: .support, power: 0, accuracy: 100, learnLevel: 13, inflicts: .shield, inflictChance: 100, priority: 0, desc: "Raises wind shield (Shield)."),
        Move(id: "a_shear", name: "Wind Shear", affinity: .aero, category: .focus, power: 80, accuracy: 90, learnLevel: 19, inflicts: .none, inflictChance: 0, priority: 0, desc: "Slicing crosswinds."),
        Move(id: "a_lull", name: "Lulling Breeze", affinity: .aero, category: .support, power: 0, accuracy: 90, learnLevel: 24, inflicts: .charm, inflictChance: 100, priority: 0, desc: "Soothes the foe (Charm)."),
        Move(id: "a_tempest", name: "Tempest", affinity: .aero, category: .focus, power: 100, accuracy: 80, learnLevel: 31, inflicts: .none, inflictChance: 0, priority: 0, desc: "A raging storm strike."),
        Move(id: "a_skyfall", name: "Skyfall", affinity: .aero, category: .physical, power: 118, accuracy: 90, learnLevel: 40, inflicts: .none, inflictChance: 0, priority: 0, desc: "A devastating aerial slam."),
    ]

    // MARK: Aqua
    static let aqua: [Move] = [
        Move(id: "q_splash", name: "Splash Jet", affinity: .aqua, category: .focus, power: 40, accuracy: 100, learnLevel: 1, inflicts: .none, inflictChance: 0, priority: 0, desc: "A pressurized water jet."),
        Move(id: "q_chill", name: "Chill Spray", affinity: .aqua, category: .focus, power: 45, accuracy: 100, learnLevel: 6, inflicts: .freeze, inflictChance: 20, priority: 0, desc: "May freeze the foe."),
        Move(id: "q_wave", name: "Wave Crash", affinity: .aqua, category: .physical, power: 72, accuracy: 95, learnLevel: 11, inflicts: .none, inflictChance: 0, priority: 0, desc: "Crashes like a breaker."),
        Move(id: "q_mist", name: "Healing Mist", affinity: .aqua, category: .support, power: 0, accuracy: 100, learnLevel: 14, inflicts: .shield, inflictChance: 100, priority: 0, desc: "Restores some HP and shields."),
        Move(id: "q_torrent", name: "Torrent", affinity: .aqua, category: .focus, power: 82, accuracy: 90, learnLevel: 20, inflicts: .none, inflictChance: 0, priority: 0, desc: "A surging torrent."),
        Move(id: "q_glacier", name: "Glacier Spike", affinity: .aqua, category: .focus, power: 70, accuracy: 95, learnLevel: 25, inflicts: .freeze, inflictChance: 35, priority: 0, desc: "Ice spike; may freeze."),
        Move(id: "q_maelstrom", name: "Maelstrom", affinity: .aqua, category: .focus, power: 100, accuracy: 85, learnLevel: 32, inflicts: .none, inflictChance: 0, priority: 0, desc: "A churning whirlpool."),
        Move(id: "q_tsunami", name: "Tsunami", affinity: .aqua, category: .focus, power: 120, accuracy: 85, learnLevel: 40, inflicts: .none, inflictChance: 0, priority: 0, desc: "An overwhelming wall of water."),
    ]

    // MARK: Terra
    static let terra: [Move] = [
        Move(id: "t_pebble", name: "Pebble Toss", affinity: .terra, category: .physical, power: 40, accuracy: 100, learnLevel: 1, inflicts: .none, inflictChance: 0, priority: 0, desc: "Hurls sharp stones."),
        Move(id: "t_root", name: "Rooting Grip", affinity: .terra, category: .support, power: 0, accuracy: 95, learnLevel: 5, inflicts: .charm, inflictChance: 100, priority: 0, desc: "Roots ensnare the foe (Charm)."),
        Move(id: "t_boulder", name: "Boulder Smash", affinity: .terra, category: .physical, power: 75, accuracy: 90, learnLevel: 10, inflicts: .none, inflictChance: 0, priority: 0, desc: "Smashes with a boulder."),
        Move(id: "t_bulwark", name: "Bulwark", affinity: .terra, category: .support, power: 0, accuracy: 100, learnLevel: 13, inflicts: .shield, inflictChance: 100, priority: 0, desc: "Raises a stone shield (Shield)."),
        Move(id: "t_quake", name: "Tremor", affinity: .terra, category: .physical, power: 85, accuracy: 90, learnLevel: 19, inflicts: .none, inflictChance: 0, priority: 0, desc: "A ground-shaking blow."),
        Move(id: "t_thorn", name: "Thorn Volley", affinity: .terra, category: .focus, power: 60, accuracy: 100, learnLevel: 23, inflicts: .poison, inflictChance: 30, priority: 0, desc: "Poisonous thorns."),
        Move(id: "t_avalanche", name: "Avalanche", affinity: .terra, category: .physical, power: 100, accuracy: 85, learnLevel: 31, inflicts: .none, inflictChance: 0, priority: 0, desc: "A crushing landslide."),
        Move(id: "t_titan", name: "Titanfall", affinity: .terra, category: .physical, power: 120, accuracy: 85, learnLevel: 40, inflicts: .none, inflictChance: 0, priority: 0, desc: "The fall of a mountain."),
    ]

    // MARK: Spark
    static let spark: [Move] = [
        Move(id: "s_spark", name: "Spark", affinity: .spark, category: .focus, power: 40, accuracy: 100, learnLevel: 1, inflicts: .none, inflictChance: 0, priority: 0, desc: "A jolt of static."),
        Move(id: "s_zap", name: "Quick Zap", affinity: .spark, category: .focus, power: 50, accuracy: 100, learnLevel: 5, inflicts: .none, inflictChance: 0, priority: 1, desc: "Strikes fast; high priority."),
        Move(id: "s_bolt", name: "Bolt", affinity: .spark, category: .focus, power: 72, accuracy: 95, learnLevel: 10, inflicts: .burn, inflictChance: 20, priority: 0, desc: "A searing bolt; may burn."),
        Move(id: "s_charge", name: "Overcharge", affinity: .spark, category: .support, power: 0, accuracy: 100, learnLevel: 13, inflicts: .rally, inflictChance: 100, priority: 0, desc: "Charges up (Rally, +Focus)."),
        Move(id: "s_arc", name: "Arc Lash", affinity: .spark, category: .focus, power: 82, accuracy: 90, learnLevel: 20, inflicts: .burn, inflictChance: 25, priority: 0, desc: "Arcing lash; may burn."),
        Move(id: "s_static", name: "Static Snare", affinity: .spark, category: .support, power: 0, accuracy: 95, learnLevel: 24, inflicts: .freeze, inflictChance: 100, priority: 0, desc: "Locks the foe (Freeze)."),
        Move(id: "s_storm", name: "Thunderstorm", affinity: .spark, category: .focus, power: 100, accuracy: 80, learnLevel: 31, inflicts: .burn, inflictChance: 20, priority: 0, desc: "A storm of lightning."),
        Move(id: "s_judgment", name: "Voltaic Judgment", affinity: .spark, category: .focus, power: 120, accuracy: 85, learnLevel: 40, inflicts: .none, inflictChance: 0, priority: 0, desc: "A judgment of pure voltage."),
    ]

    // MARK: Gloom
    static let gloom: [Move] = [
        Move(id: "g_hex", name: "Hex Bolt", affinity: .gloom, category: .focus, power: 40, accuracy: 100, learnLevel: 1, inflicts: .none, inflictChance: 0, priority: 0, desc: "A bolt of dark energy."),
        Move(id: "g_drain", name: "Life Drain", affinity: .gloom, category: .focus, power: 50, accuracy: 100, learnLevel: 6, inflicts: .none, inflictChance: 0, priority: 0, desc: "Drains HP from the foe."),
        Move(id: "g_curse", name: "Curse", affinity: .gloom, category: .support, power: 0, accuracy: 95, learnLevel: 11, inflicts: .poison, inflictChance: 100, priority: 0, desc: "Curses the foe (Poison)."),
        Move(id: "g_veil", name: "Shadow Veil", affinity: .gloom, category: .support, power: 0, accuracy: 100, learnLevel: 14, inflicts: .shield, inflictChance: 100, priority: 0, desc: "Cloaks in shadow (Shield)."),
        Move(id: "g_lash", name: "Umbral Lash", affinity: .gloom, category: .focus, power: 80, accuracy: 90, learnLevel: 20, inflicts: .none, inflictChance: 0, priority: 0, desc: "A whip of darkness."),
        Move(id: "g_charm", name: "Enthrall", affinity: .gloom, category: .support, power: 0, accuracy: 90, learnLevel: 25, inflicts: .charm, inflictChance: 100, priority: 0, desc: "Enthralls the foe (Charm)."),
        Move(id: "g_void", name: "Voidblast", affinity: .gloom, category: .focus, power: 100, accuracy: 85, learnLevel: 32, inflicts: .none, inflictChance: 0, priority: 0, desc: "A blast of pure void."),
        Move(id: "g_eclipse", name: "Eclipse", affinity: .gloom, category: .focus, power: 120, accuracy: 85, learnLevel: 40, inflicts: .poison, inflictChance: 20, priority: 0, desc: "Darkness swallows all."),
    ]
}
