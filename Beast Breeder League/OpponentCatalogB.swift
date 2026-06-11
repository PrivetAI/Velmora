import Foundation

// MARK: - Opponent Catalog Part B (Diamond, Master, Legend) + Cups
enum OpponentCatalogB {
    static let diamond: [OpponentTeam] = [
        OpponentTeam(id: "op_d1", trainerName: "Champion Ist", division: .diamond, theme: "Prime Hunters", difficulty: 1, level: 38, maxGrade: 6,
                     speciesIDs: ["sp_umbraeel","sp_arcdrake","sp_pridemane","sp_voltlyx"], field: .none, rewardLP: 64, rewardCoins: 460),
        OpponentTeam(id: "op_d2", trainerName: "Stormlord Vey", division: .diamond, theme: "Eye of the Storm", difficulty: 2, level: 39, maxGrade: 6,
                     speciesIDs: ["sp_arcdrake","sp_galehawk","sp_glimmerfly","sp_thundram"], field: .stormfront, rewardLP: 66, rewardCoins: 470),
        OpponentTeam(id: "op_d3", trainerName: "Void Priestess", division: .diamond, theme: "Eternal Night", difficulty: 3, level: 40, maxGrade: 6,
                     speciesIDs: ["sp_umbraeel","sp_wispmaw","sp_dreadimp","sp_nightslug"], field: .gloomfog, rewardLP: 68, rewardCoins: 480),
        OpponentTeam(id: "op_d4", trainerName: "Earthshaker", division: .diamond, theme: "Continental", difficulty: 4, level: 41, maxGrade: 7,
                     speciesIDs: ["sp_golemoss","sp_boulderram","sp_stonebeetle","sp_thornstag"], field: .quakeland, rewardLP: 70, rewardCoins: 490),
        OpponentTeam(id: "op_d5", trainerName: "Leviathan Ren", division: .diamond, theme: "Abyssal", difficulty: 5, level: 42, maxGrade: 7,
                     speciesIDs: ["sp_tidewyrm","sp_glaciturtle","sp_brineclaw","sp_coralfin"], field: .floodtide, rewardLP: 72, rewardCoins: 500),
        OpponentTeam(id: "op_d6", trainerName: "Diamond Apex", division: .diamond, theme: "Tournament Killer", difficulty: 6, level: 44, maxGrade: 7,
                     speciesIDs: ["sp_pridemane","sp_arcdrake","sp_umbraeel","sp_glaciturtle"], field: .none, rewardLP: 96, rewardCoins: 640),
    ]

    static let master: [OpponentTeam] = [
        OpponentTeam(id: "op_m1", trainerName: "Grandmaster Sol", division: .master, theme: "Sun Dynasty", difficulty: 1, level: 45, maxGrade: 7,
                     speciesIDs: ["sp_pridemane","sp_arcdrake","sp_galehawk","sp_thundram"], field: .stormfront, rewardLP: 74, rewardCoins: 560),
        OpponentTeam(id: "op_m2", trainerName: "Mistress Noct", division: .master, theme: "Moon Dynasty", difficulty: 2, level: 46, maxGrade: 7,
                     speciesIDs: ["sp_umbraeel","sp_shadepaw","sp_wispmaw","sp_dreadimp"], field: .gloomfog, rewardLP: 76, rewardCoins: 580),
        OpponentTeam(id: "op_m3", trainerName: "Titan Warden", division: .master, theme: "Living Fortress", difficulty: 3, level: 47, maxGrade: 8,
                     speciesIDs: ["sp_golemoss","sp_glaciturtle","sp_brineclaw","sp_nightslug"], field: .none, rewardLP: 78, rewardCoins: 600),
        OpponentTeam(id: "op_m4", trainerName: "Tempest Sage", division: .master, theme: "Perfect Storm", difficulty: 4, level: 48, maxGrade: 8,
                     speciesIDs: ["sp_arcdrake","sp_voltlyx","sp_glimmerfly","sp_zephyrus"], field: .stormfront, rewardLP: 80, rewardCoins: 620),
        OpponentTeam(id: "op_m5", trainerName: "Master Apex", division: .master, theme: "Hall of Champions", difficulty: 5, level: 49, maxGrade: 8,
                     speciesIDs: ["sp_pridemane","sp_umbraeel","sp_arcdrake","sp_tidewyrm"], field: .none, rewardLP: 110, rewardCoins: 760),
    ]

    static let legend: [OpponentTeam] = [
        OpponentTeam(id: "op_l1", trainerName: "The Untamed", division: .legend, theme: "Wild Royalty", difficulty: 1, level: 50, maxGrade: 8,
                     speciesIDs: ["sp_pridemane","sp_nightlynx","sp_fangrove","sp_grizzlon"], field: .none, rewardLP: 90, rewardCoins: 800),
        OpponentTeam(id: "op_l2", trainerName: "Stormcrown", division: .legend, theme: "Lord of Lightning", difficulty: 2, level: 50, maxGrade: 9,
                     speciesIDs: ["sp_arcdrake","sp_thundram","sp_voltlyx","sp_glimmerfly"], field: .stormfront, rewardLP: 95, rewardCoins: 850),
        OpponentTeam(id: "op_l3", trainerName: "Nightsovereign", division: .legend, theme: "King of the Void", difficulty: 3, level: 50, maxGrade: 9,
                     speciesIDs: ["sp_umbraeel","sp_wispmaw","sp_dreadimp","sp_shadepaw"], field: .gloomfog, rewardLP: 100, rewardCoins: 900),
        OpponentTeam(id: "op_l4", trainerName: "The Worldroot", division: .legend, theme: "Heart of the Earth", difficulty: 4, level: 50, maxGrade: 9,
                     speciesIDs: ["sp_golemoss","sp_boulderram","sp_stonebeetle","sp_thornstag"], field: .quakeland, rewardLP: 105, rewardCoins: 950),
        OpponentTeam(id: "op_l5", trainerName: "League Legend", division: .legend, theme: "Undefeated", difficulty: 5, level: 50, maxGrade: 9,
                     speciesIDs: ["sp_pridemane","sp_arcdrake","sp_umbraeel","sp_glaciturtle"], field: .none, rewardLP: 140, rewardCoins: 1200),
        OpponentTeam(id: "op_l6", trainerName: "The Primeval", division: .legend, theme: "All Primes", difficulty: 6, level: 50, maxGrade: 9,
                     speciesIDs: ["sp_umbraeel","sp_pridemane","sp_arcdrake","sp_tidewyrm"], field: .none, rewardLP: 160, rewardCoins: 1500),
    ]

    static let all = diamond + master + legend
}

// MARK: - Full league registry
enum LeagueData {
    static let allOpponents: [OpponentTeam] = OpponentCatalogA.all + OpponentCatalogB.all
    static func opponents(in division: Division) -> [OpponentTeam] {
        allOpponents.filter { $0.division == division }.sorted { $0.difficulty < $1.difficulty }
    }
    static func by(id: String) -> OpponentTeam? { allOpponents.first { $0.id == id } }
}
