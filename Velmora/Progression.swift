import Foundation

// MARK: - Quests
enum QuestGoalKind: String, Codable {
    case winBattles, breedBeasts, hatchEggs, reachDivision, expeditions
    case trainStat, ownSpecies, winCup, reachSeason, catchRare, ownPrime, beastiaryCount
}

struct Quest: Identifiable {
    let id: String
    let storyline: String
    let order: Int
    let title: String
    let detail: String
    let goalKind: QuestGoalKind
    let target: Int
    let rewardCoins: Int
    let rewardEssence: Int
    let rewardLP: Int
}

enum QuestData {
    static let all: [Quest] = [
        // Storyline 1: First Steps (5)
        Quest(id: "q1_1", storyline: "First Steps", order: 1, title: "Welcome to the League", detail: "Win your first ranked battle.", goalKind: .winBattles, target: 1, rewardCoins: 150, rewardEssence: 4, rewardLP: 0),
        Quest(id: "q1_2", storyline: "First Steps", order: 2, title: "Go Exploring", detail: "Complete 2 expeditions.", goalKind: .expeditions, target: 2, rewardCoins: 120, rewardEssence: 3, rewardLP: 0),
        Quest(id: "q1_3", storyline: "First Steps", order: 3, title: "The First Pairing", detail: "Breed your first beast.", goalKind: .breedBeasts, target: 1, rewardCoins: 200, rewardEssence: 6, rewardLP: 0),
        Quest(id: "q1_4", storyline: "First Steps", order: 4, title: "New Life", detail: "Hatch an egg.", goalKind: .hatchEggs, target: 1, rewardCoins: 150, rewardEssence: 5, rewardLP: 0),
        Quest(id: "q1_5", storyline: "First Steps", order: 5, title: "Climbing", detail: "Reach the Silver division.", goalKind: .reachDivision, target: Division.silver.rawValue, rewardCoins: 300, rewardEssence: 8, rewardLP: 20),

        // Storyline 2: The Breeder's Path (5)
        Quest(id: "q2_1", storyline: "The Breeder's Path", order: 1, title: "Selective Breeding", detail: "Breed 5 beasts.", goalKind: .breedBeasts, target: 5, rewardCoins: 300, rewardEssence: 10, rewardLP: 0),
        Quest(id: "q2_2", storyline: "The Breeder's Path", order: 2, title: "Stable Variety", detail: "Own 8 different species.", goalKind: .ownSpecies, target: 8, rewardCoins: 350, rewardEssence: 10, rewardLP: 0),
        Quest(id: "q2_3", storyline: "The Breeder's Path", order: 3, title: "Train Hard", detail: "Apply 10 training nudges.", goalKind: .trainStat, target: 10, rewardCoins: 250, rewardEssence: 8, rewardLP: 0),
        Quest(id: "q2_4", storyline: "The Breeder's Path", order: 4, title: "Rare Find", detail: "Catch a rare beast on expedition.", goalKind: .catchRare, target: 1, rewardCoins: 400, rewardEssence: 12, rewardLP: 0),
        Quest(id: "q2_5", storyline: "The Breeder's Path", order: 5, title: "Engineer a Prime", detail: "Own a Prime variant.", goalKind: .ownPrime, target: 1, rewardCoins: 600, rewardEssence: 20, rewardLP: 30),

        // Storyline 3: Rise Through Gold (5)
        Quest(id: "q3_1", storyline: "Rise Through Gold", order: 1, title: "Proven Fighter", detail: "Win 15 ranked battles.", goalKind: .winBattles, target: 15, rewardCoins: 400, rewardEssence: 10, rewardLP: 20),
        Quest(id: "q3_2", storyline: "Rise Through Gold", order: 2, title: "Gold Standard", detail: "Reach the Gold division.", goalKind: .reachDivision, target: Division.gold.rawValue, rewardCoins: 500, rewardEssence: 12, rewardLP: 40),
        Quest(id: "q3_3", storyline: "Rise Through Gold", order: 3, title: "Field Researcher", detail: "Complete 10 expeditions.", goalKind: .expeditions, target: 10, rewardCoins: 350, rewardEssence: 10, rewardLP: 0),
        Quest(id: "q3_4", storyline: "Rise Through Gold", order: 4, title: "First Trophy", detail: "Win a Cup tournament.", goalKind: .winCup, target: 1, rewardCoins: 600, rewardEssence: 16, rewardLP: 40),
        Quest(id: "q3_5", storyline: "Rise Through Gold", order: 5, title: "Codex Scholar", detail: "Discover 30 Beastiary entries.", goalKind: .beastiaryCount, target: 30, rewardCoins: 450, rewardEssence: 14, rewardLP: 0),

        // Storyline 4: Diamond Ambitions (5)
        Quest(id: "q4_1", storyline: "Diamond Ambitions", order: 1, title: "Platinum Climb", detail: "Reach the Platinum division.", goalKind: .reachDivision, target: Division.platinum.rawValue, rewardCoins: 700, rewardEssence: 16, rewardLP: 60),
        Quest(id: "q4_2", storyline: "Diamond Ambitions", order: 2, title: "Master Breeder", detail: "Breed 20 beasts.", goalKind: .breedBeasts, target: 20, rewardCoins: 600, rewardEssence: 20, rewardLP: 0),
        Quest(id: "q4_3", storyline: "Diamond Ambitions", order: 3, title: "Two Trophies", detail: "Win 2 Cup tournaments.", goalKind: .winCup, target: 2, rewardCoins: 800, rewardEssence: 22, rewardLP: 50),
        Quest(id: "q4_4", storyline: "Diamond Ambitions", order: 4, title: "Diamond Tier", detail: "Reach the Diamond division.", goalKind: .reachDivision, target: Division.diamond.rawValue, rewardCoins: 1000, rewardEssence: 26, rewardLP: 80),
        Quest(id: "q4_5", storyline: "Diamond Ambitions", order: 5, title: "Prime Collector", detail: "Own 3 Prime variants.", goalKind: .ownPrime, target: 3, rewardCoins: 1200, rewardEssence: 36, rewardLP: 60),

        // Storyline 5: The Long Season (5)
        Quest(id: "q5_1", storyline: "The Long Season", order: 1, title: "Seasoned", detail: "Reach Season 2.", goalKind: .reachSeason, target: 2, rewardCoins: 500, rewardEssence: 14, rewardLP: 0),
        Quest(id: "q5_2", storyline: "The Long Season", order: 2, title: "Veteran Climber", detail: "Win 40 ranked battles.", goalKind: .winBattles, target: 40, rewardCoins: 800, rewardEssence: 20, rewardLP: 40),
        Quest(id: "q5_3", storyline: "The Long Season", order: 3, title: "Full Stable", detail: "Own 15 different species.", goalKind: .ownSpecies, target: 15, rewardCoins: 700, rewardEssence: 18, rewardLP: 0),
        Quest(id: "q5_4", storyline: "The Long Season", order: 4, title: "Tireless Trainer", detail: "Apply 40 training nudges.", goalKind: .trainStat, target: 40, rewardCoins: 600, rewardEssence: 16, rewardLP: 0),
        Quest(id: "q5_5", storyline: "The Long Season", order: 5, title: "Three Seasons", detail: "Reach Season 3.", goalKind: .reachSeason, target: 3, rewardCoins: 900, rewardEssence: 22, rewardLP: 60),

        // Storyline 6: Master's Trials (5)
        Quest(id: "q6_1", storyline: "Master's Trials", order: 1, title: "Master Ascension", detail: "Reach the Master division.", goalKind: .reachDivision, target: Division.master.rawValue, rewardCoins: 1500, rewardEssence: 30, rewardLP: 100),
        Quest(id: "q6_2", storyline: "Master's Trials", order: 2, title: "Trophy Hall", detail: "Win 4 Cup tournaments.", goalKind: .winCup, target: 4, rewardCoins: 1400, rewardEssence: 34, rewardLP: 80),
        Quest(id: "q6_3", storyline: "Master's Trials", order: 3, title: "Living Codex", detail: "Discover 60 Beastiary entries.", goalKind: .beastiaryCount, target: 60, rewardCoins: 1200, rewardEssence: 30, rewardLP: 0),
        Quest(id: "q6_4", storyline: "Master's Trials", order: 4, title: "Prime Dynasty", detail: "Own 6 Prime variants.", goalKind: .ownPrime, target: 6, rewardCoins: 1800, rewardEssence: 48, rewardLP: 80),
        Quest(id: "q6_5", storyline: "Master's Trials", order: 5, title: "Century of Wins", detail: "Win 100 ranked battles.", goalKind: .winBattles, target: 100, rewardCoins: 2000, rewardEssence: 40, rewardLP: 120),

        // Storyline 7: The Naturalist (5)
        Quest(id: "q7_1", storyline: "The Naturalist", order: 1, title: "Cartographer", detail: "Complete 25 expeditions.", goalKind: .expeditions, target: 25, rewardCoins: 900, rewardEssence: 22, rewardLP: 0),
        Quest(id: "q7_2", storyline: "The Naturalist", order: 2, title: "Rare Collector", detail: "Catch 5 rare beasts.", goalKind: .catchRare, target: 5, rewardCoins: 1100, rewardEssence: 28, rewardLP: 0),
        Quest(id: "q7_3", storyline: "The Naturalist", order: 3, title: "Complete the Survey", detail: "Discover 90 Beastiary entries.", goalKind: .beastiaryCount, target: 90, rewardCoins: 1600, rewardEssence: 36, rewardLP: 0),
        Quest(id: "q7_4", storyline: "The Naturalist", order: 4, title: "Every Affinity", detail: "Own all 30 species.", goalKind: .ownSpecies, target: 30, rewardCoins: 2000, rewardEssence: 50, rewardLP: 100),
        Quest(id: "q7_5", storyline: "The Naturalist", order: 5, title: "Encyclopedist", detail: "Discover 110 Beastiary entries.", goalKind: .beastiaryCount, target: 110, rewardCoins: 2500, rewardEssence: 60, rewardLP: 0),

        // Storyline 8: Legend (5)
        Quest(id: "q8_1", storyline: "Legend", order: 1, title: "Knocking on Legend", detail: "Reach the Diamond division.", goalKind: .reachDivision, target: Division.diamond.rawValue, rewardCoins: 1500, rewardEssence: 30, rewardLP: 60),
        Quest(id: "q8_2", storyline: "Legend", order: 2, title: "Grand Champion", detail: "Win the Grand Championship cup.", goalKind: .winCup, target: 6, rewardCoins: 3000, rewardEssence: 60, rewardLP: 120),
        Quest(id: "q8_3", storyline: "Legend", order: 3, title: "Legendary Ascension", detail: "Reach the Legend division.", goalKind: .reachDivision, target: Division.legend.rawValue, rewardCoins: 4000, rewardEssence: 80, rewardLP: 200),
        Quest(id: "q8_4", storyline: "Legend", order: 4, title: "Master of Seasons", detail: "Reach Season 5.", goalKind: .reachSeason, target: 5, rewardCoins: 3000, rewardEssence: 60, rewardLP: 100),
        Quest(id: "q8_5", storyline: "Legend", order: 5, title: "Immortal Breeder", detail: "Win 200 ranked battles.", goalKind: .winBattles, target: 200, rewardCoins: 5000, rewardEssence: 100, rewardLP: 250),
    ]

    static func storylines() -> [String] {
        var seen: [String] = []
        for q in all where !seen.contains(q.storyline) { seen.append(q.storyline) }
        return seen
    }
}

// MARK: - Achievements (~26)
struct Achievement: Identifiable {
    let id: String
    let name: String
    let detail: String
    let goalKind: QuestGoalKind
    let target: Int
}

enum AchievementData {
    static let all: [Achievement] = [
        Achievement(id: "a_win1", name: "First Blood", detail: "Win 1 ranked battle.", goalKind: .winBattles, target: 1),
        Achievement(id: "a_win10", name: "Contender", detail: "Win 10 ranked battles.", goalKind: .winBattles, target: 10),
        Achievement(id: "a_win50", name: "Veteran", detail: "Win 50 ranked battles.", goalKind: .winBattles, target: 50),
        Achievement(id: "a_win100", name: "Centurion", detail: "Win 100 ranked battles.", goalKind: .winBattles, target: 100),
        Achievement(id: "a_win250", name: "Living Legend", detail: "Win 250 ranked battles.", goalKind: .winBattles, target: 250),
        Achievement(id: "a_breed1", name: "Matchmaker", detail: "Breed 1 beast.", goalKind: .breedBeasts, target: 1),
        Achievement(id: "a_breed25", name: "Breeder", detail: "Breed 25 beasts.", goalKind: .breedBeasts, target: 25),
        Achievement(id: "a_breed100", name: "Geneticist", detail: "Breed 100 beasts.", goalKind: .breedBeasts, target: 100),
        Achievement(id: "a_hatch10", name: "Hatchery", detail: "Hatch 10 eggs.", goalKind: .hatchEggs, target: 10),
        Achievement(id: "a_hatch50", name: "Incubator Master", detail: "Hatch 50 eggs.", goalKind: .hatchEggs, target: 50),
        Achievement(id: "a_exp10", name: "Explorer", detail: "Complete 10 expeditions.", goalKind: .expeditions, target: 10),
        Achievement(id: "a_exp50", name: "Pathfinder", detail: "Complete 50 expeditions.", goalKind: .expeditions, target: 50),
        Achievement(id: "a_rare1", name: "Lucky Find", detail: "Catch a rare beast.", goalKind: .catchRare, target: 1),
        Achievement(id: "a_rare10", name: "Rare Hunter", detail: "Catch 10 rare beasts.", goalKind: .catchRare, target: 10),
        Achievement(id: "a_prime1", name: "Prime Time", detail: "Own a Prime variant.", goalKind: .ownPrime, target: 1),
        Achievement(id: "a_prime5", name: "Prime Stable", detail: "Own 5 Prime variants.", goalKind: .ownPrime, target: 5),
        Achievement(id: "a_train25", name: "Coach", detail: "Apply 25 training nudges.", goalKind: .trainStat, target: 25),
        Achievement(id: "a_train100", name: "Drill Sergeant", detail: "Apply 100 training nudges.", goalKind: .trainStat, target: 100),
        Achievement(id: "a_species10", name: "Collector", detail: "Own 10 species.", goalKind: .ownSpecies, target: 10),
        Achievement(id: "a_species30", name: "Completionist", detail: "Own all 30 species.", goalKind: .ownSpecies, target: 30),
        Achievement(id: "a_cup1", name: "Trophy Winner", detail: "Win a Cup.", goalKind: .winCup, target: 1),
        Achievement(id: "a_cup6", name: "Grand Slam", detail: "Win all 6 Cups.", goalKind: .winCup, target: 6),
        Achievement(id: "a_div_gold", name: "Golden", detail: "Reach Gold division.", goalKind: .reachDivision, target: Division.gold.rawValue),
        Achievement(id: "a_div_diamond", name: "Brilliant", detail: "Reach Diamond division.", goalKind: .reachDivision, target: Division.diamond.rawValue),
        Achievement(id: "a_div_legend", name: "Legendary", detail: "Reach Legend division.", goalKind: .reachDivision, target: Division.legend.rawValue),
        Achievement(id: "a_codex60", name: "Scholar", detail: "Discover 60 Beastiary entries.", goalKind: .beastiaryCount, target: 60),
        Achievement(id: "a_codex_full", name: "Master Naturalist", detail: "Discover 100 Beastiary entries.", goalKind: .beastiaryCount, target: 100),
        Achievement(id: "a_season5", name: "Old Timer", detail: "Reach Season 5.", goalKind: .reachSeason, target: 5),
    ]
}

// MARK: - Shop: charms (battle stat buffs) & stable upgrades
struct Charm: Identifiable {
    let id: String
    let name: String
    let detail: String
    let stat: StatKind
    let bonusPercent: Int   // applied to equipped beast
    let cost: Int
}

enum ShopData {
    static let charms: [Charm] = [
        Charm(id: "ch_hp1", name: "Vital Band", detail: "+8% Health.", stat: .hp, bonusPercent: 8, cost: 400),
        Charm(id: "ch_hp2", name: "Heartstone", detail: "+15% Health.", stat: .hp, bonusPercent: 15, cost: 1200),
        Charm(id: "ch_atk1", name: "Fang Charm", detail: "+8% Attack.", stat: .atk, bonusPercent: 8, cost: 400),
        Charm(id: "ch_atk2", name: "Predator Sigil", detail: "+15% Attack.", stat: .atk, bonusPercent: 15, cost: 1200),
        Charm(id: "ch_def1", name: "Scale Plate", detail: "+8% Defense.", stat: .def, bonusPercent: 8, cost: 400),
        Charm(id: "ch_def2", name: "Bulwark Crest", detail: "+15% Defense.", stat: .def, bonusPercent: 15, cost: 1200),
        Charm(id: "ch_spd1", name: "Swift Feather", detail: "+8% Speed.", stat: .spd, bonusPercent: 8, cost: 400),
        Charm(id: "ch_spd2", name: "Galewing Charm", detail: "+15% Speed.", stat: .spd, bonusPercent: 15, cost: 1200),
        Charm(id: "ch_foc1", name: "Focus Lens", detail: "+8% Focus.", stat: .foc, bonusPercent: 8, cost: 400),
        Charm(id: "ch_foc2", name: "Mind Prism", detail: "+15% Focus.", stat: .foc, bonusPercent: 15, cost: 1200),
        Charm(id: "ch_will1", name: "Iron Token", detail: "+8% Will.", stat: .will, bonusPercent: 8, cost: 400),
        Charm(id: "ch_will2", name: "Resolve Idol", detail: "+15% Will.", stat: .will, bonusPercent: 15, cost: 1200),
    ]
    static func charm(id: String) -> Charm? { charms.first { $0.id == id } }
}
