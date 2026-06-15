import Foundation

// MARK: - Opponent Catalog Part A (Bronze, Silver, Gold, Platinum)
enum OpponentCatalogA {
    static let bronze: [OpponentTeam] = [
        OpponentTeam(id: "op_b1", trainerName: "Rookie Pell", division: .bronze, theme: "Backyard Beasts", difficulty: 1, level: 8, maxGrade: 2,
                     speciesIDs: ["sp_grizzlon","sp_fangrove","sp_mirefrog","sp_thornstag"], field: .none, rewardLP: 22, rewardCoins: 120),
        OpponentTeam(id: "op_b2", trainerName: "Scout Dara", division: .bronze, theme: "Windrunners", difficulty: 2, level: 9, maxGrade: 2,
                     speciesIDs: ["sp_zephyrus","sp_skiffbat","sp_galehawk","sp_dynamouse"], field: .gale, rewardLP: 24, rewardCoins: 130),
        OpponentTeam(id: "op_b3", trainerName: "Hauler Bex", division: .bronze, theme: "Rock Steady", difficulty: 3, level: 10, maxGrade: 2,
                     speciesIDs: ["sp_boulderram","sp_stonebeetle","sp_golemoss","sp_burrowtoad"], field: .quakeland, rewardLP: 26, rewardCoins: 140),
        OpponentTeam(id: "op_b4", trainerName: "Angler Two", division: .bronze, theme: "Tidepool", difficulty: 4, level: 11, maxGrade: 3,
                     speciesIDs: ["sp_tidewyrm","sp_coralfin","sp_brineclaw","sp_glaciturtle"], field: .floodtide, rewardLP: 28, rewardCoins: 150),
        OpponentTeam(id: "op_b5", trainerName: "Sparker Lio", division: .bronze, theme: "Static Cling", difficulty: 5, level: 12, maxGrade: 3,
                     speciesIDs: ["sp_voltlyx","sp_dynamouse","sp_thundram","sp_glimmerfly"], field: .stormfront, rewardLP: 30, rewardCoins: 160),
        OpponentTeam(id: "op_b6", trainerName: "Warden Cole", division: .bronze, theme: "Bronze Champion", difficulty: 6, level: 13, maxGrade: 3,
                     speciesIDs: ["sp_pridemane","sp_tuskar","sp_arcdrake","sp_shadepaw"], field: .none, rewardLP: 40, rewardCoins: 220),
    ]

    static let silver: [OpponentTeam] = [
        OpponentTeam(id: "op_s1", trainerName: "Hunter Vane", division: .silver, theme: "Twilight Pack", difficulty: 1, level: 15, maxGrade: 3,
                     speciesIDs: ["sp_nightlynx","sp_fangrove","sp_shadepaw","sp_pridemane"], field: .none, rewardLP: 34, rewardCoins: 200),
        OpponentTeam(id: "op_s2", trainerName: "Mistress Ula", division: .silver, theme: "Venom Garden", difficulty: 2, level: 16, maxGrade: 4,
                     speciesIDs: ["sp_mirefrog","sp_thornstag","sp_dreadimp","sp_burrowtoad"], field: .gloomfog, rewardLP: 36, rewardCoins: 210),
        OpponentTeam(id: "op_s3", trainerName: "Skylord Tem", division: .silver, theme: "High Winds", difficulty: 3, level: 17, maxGrade: 4,
                     speciesIDs: ["sp_stratowl","sp_zephyrus","sp_galehawk","sp_duskmoth"], field: .gale, rewardLP: 38, rewardCoins: 220),
        OpponentTeam(id: "op_s4", trainerName: "Tide Caller", division: .silver, theme: "Deep Current", difficulty: 4, level: 18, maxGrade: 4,
                     speciesIDs: ["sp_tidewyrm","sp_glaciturtle","sp_coralfin","sp_brineclaw"], field: .floodtide, rewardLP: 40, rewardCoins: 230),
        OpponentTeam(id: "op_s5", trainerName: "Quarry King", division: .silver, theme: "Stone Wall", difficulty: 5, level: 19, maxGrade: 4,
                     speciesIDs: ["sp_golemoss","sp_stonebeetle","sp_boulderram","sp_thornstag"], field: .quakeland, rewardLP: 42, rewardCoins: 240),
        OpponentTeam(id: "op_s6", trainerName: "Volt Captain", division: .silver, theme: "Live Wire", difficulty: 6, level: 20, maxGrade: 5,
                     speciesIDs: ["sp_arcdrake","sp_voltlyx","sp_thundram","sp_glimmerfly"], field: .stormfront, rewardLP: 56, rewardCoins: 320),
    ]

    static let gold: [OpponentTeam] = [
        OpponentTeam(id: "op_g1", trainerName: "Veteran Roan", division: .gold, theme: "Iron Brawlers", difficulty: 1, level: 22, maxGrade: 4,
                     speciesIDs: ["sp_grizzlon","sp_tuskar","sp_boulderram","sp_brineclaw"], field: .none, rewardLP: 44, rewardCoins: 280),
        OpponentTeam(id: "op_g2", trainerName: "Mystic Sael", division: .gold, theme: "Hex Coven", difficulty: 2, level: 23, maxGrade: 5,
                     speciesIDs: ["sp_wispmaw","sp_dreadimp","sp_umbraeel","sp_shadepaw"], field: .gloomfog, rewardLP: 46, rewardCoins: 290),
        OpponentTeam(id: "op_g3", trainerName: "Gale Marshal", division: .gold, theme: "Storm Front", difficulty: 3, level: 24, maxGrade: 5,
                     speciesIDs: ["sp_galehawk","sp_arcdrake","sp_zephyrus","sp_voltlyx"], field: .stormfront, rewardLP: 48, rewardCoins: 300),
        OpponentTeam(id: "op_g4", trainerName: "Frost Abbot", division: .gold, theme: "Permafrost", difficulty: 4, level: 25, maxGrade: 5,
                     speciesIDs: ["sp_glaciturtle","sp_tidewyrm","sp_coralfin","sp_nightslug"], field: .floodtide, rewardLP: 50, rewardCoins: 310),
        OpponentTeam(id: "op_g5", trainerName: "Beastmaster Ko", division: .gold, theme: "Apex Predators", difficulty: 5, level: 26, maxGrade: 5,
                     speciesIDs: ["sp_pridemane","sp_nightlynx","sp_fangrove","sp_shadepaw"], field: .none, rewardLP: 52, rewardCoins: 320),
        OpponentTeam(id: "op_g6", trainerName: "Gold Sovereign", division: .gold, theme: "Balanced Elite", difficulty: 6, level: 28, maxGrade: 5,
                     speciesIDs: ["sp_arcdrake","sp_glaciturtle","sp_pridemane","sp_wispmaw"], field: .none, rewardLP: 72, rewardCoins: 420),
    ]

    static let platinum: [OpponentTeam] = [
        OpponentTeam(id: "op_p1", trainerName: "Duelist Yara", division: .platinum, theme: "Speed Demons", difficulty: 1, level: 30, maxGrade: 5,
                     speciesIDs: ["sp_dynamouse","sp_voltlyx","sp_nightlynx","sp_zephyrus"], field: .stormfront, rewardLP: 54, rewardCoins: 360),
        OpponentTeam(id: "op_p2", trainerName: "Warlock Dren", division: .platinum, theme: "Status Lock", difficulty: 2, level: 31, maxGrade: 5,
                     speciesIDs: ["sp_dreadimp","sp_mirefrog","sp_umbraeel","sp_burrowtoad"], field: .gloomfog, rewardLP: 56, rewardCoins: 370),
        OpponentTeam(id: "op_p3", trainerName: "Bastion Hale", division: .platinum, theme: "Unbreakable", difficulty: 3, level: 32, maxGrade: 5,
                     speciesIDs: ["sp_golemoss","sp_glaciturtle","sp_stonebeetle","sp_nightslug"], field: .quakeland, rewardLP: 58, rewardCoins: 380),
        OpponentTeam(id: "op_p4", trainerName: "Skybreaker", division: .platinum, theme: "Aerial Assault", difficulty: 4, level: 33, maxGrade: 6,
                     speciesIDs: ["sp_stratowl","sp_galehawk","sp_skiffbat","sp_duskmoth"], field: .gale, rewardLP: 60, rewardCoins: 390),
        OpponentTeam(id: "op_p5", trainerName: "Tide Sovereign", division: .platinum, theme: "Ocean's Wrath", difficulty: 5, level: 34, maxGrade: 6,
                     speciesIDs: ["sp_tidewyrm","sp_brineclaw","sp_coralfin","sp_glaciturtle"], field: .floodtide, rewardLP: 62, rewardCoins: 400),
        OpponentTeam(id: "op_p6", trainerName: "Platinum Regent", division: .platinum, theme: "Meta Standard", difficulty: 6, level: 36, maxGrade: 6,
                     speciesIDs: ["sp_arcdrake","sp_umbraeel","sp_pridemane","sp_glaciturtle"], field: .none, rewardLP: 84, rewardCoins: 520),
    ]

    static let all = bronze + silver + gold + platinum
}
