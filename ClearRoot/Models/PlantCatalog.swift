import Foundation

enum PlantSpeciesID: String, CaseIterable, Codable, Identifiable {
    case oakTree
    case sunflower
    case cherryTomato
    case basil

    var id: String { rawValue }
}

struct PlantStage: Identifiable, Equatable {
    let id: Int
    let name: String
    let startDay: Double
    let endDay: Double
    let summary: String
    let botanicalNote: String
}

struct PlantSpecies: Identifiable, Equatable {
    let id: PlantSpeciesID
    let commonName: String
    let codeName: String
    let scientificName: String
    let cycleDays: Double
    let tagline: String
    let idealGoalLabel: String
    let stages: [PlantStage]

    func stage(forPlantDay day: Double) -> PlantStage {
        let clamped = max(0, day)
        for stage in stages.reversed() {
            if clamped >= stage.startDay {
                return stage
            }
        }
        return stages[0]
    }

    func progress(forPlantDay day: Double) -> Double {
        min(1.0, max(0.0, day / cycleDays))
    }

    func isHarvestReady(forPlantDay day: Double) -> Bool {
        day >= cycleDays
    }
}

enum PlantCatalog {
    static let oakTree = PlantSpecies(
        id: .oakTree,
        commonName: "Oak Tree",
        codeName: "QUERCUS",
        scientificName: "Quercus alba",
        cycleDays: 90,
        tagline: "Pixel oak growing from acorn to full canopy across your 90-day reset.",
        idealGoalLabel: "90-Day Cycle",
        stages: [
            PlantStage(
                id: 1,
                name: "Acorn",
                startDay: 0,
                endDay: 3,
                summary: "Underground taproot anchors quietly before the first green tip emerges.",
                botanicalNote: "Roots grow deep first—invisible early progress powers every branch later."
            ),
            PlantStage(
                id: 2,
                name: "Sprout",
                startDay: 3,
                endDay: 10,
                summary: "First green shoot breaks the soil right as nicotine clears your blood.",
                botanicalNote: "Getting past Day 3 clears physical withdrawal—your sapling is officially above ground."
            ),
            PlantStage(
                id: 3,
                name: "Sapling",
                startDay: 10,
                endDay: 28,
                summary: "Fresh leaves open steadily while your taste buds regenerate.",
                botanicalNote: "Steady daily light thickens the young stem and builds resilience."
            ),
            PlantStage(
                id: 4,
                name: "Young Trunk",
                startDay: 28,
                endDay: 60,
                summary: "Bark firms up and side limbs reach outward into clean air.",
                botanicalNote: "Around Day 28, your outer skin layer has fully renewed alongside the growing trunk."
            ),
            PlantStage(
                id: 5,
                name: "Full Canopy",
                startDay: 60,
                endDay: 85,
                summary: "Lush pixel foliage spreads wide as lung cilia recover.",
                botanicalNote: "Deep roots and wide leaves handle passing storms without breaking."
            ),
            PlantStage(
                id: 6,
                name: "Ancient Oak",
                startDay: 85,
                endDay: 90,
                summary: "90 days rooted—matching your brain's dopamine receptor reset.",
                botanicalNote: "Full 90-day maturity. Harvest to your Greenhouse or keep growing stronger."
            )
        ]
    )

    static let sunflower = PlantSpecies(
        id: .sunflower,
        commonName: "Sunflower",
        codeName: "HELIANTHUS",
        scientificName: "Helianthus annuus",
        cycleDays: 90,
        tagline: "90-day golden bloom matched 1:1 to your brain's dopamine reset.",
        idealGoalLabel: "90-Day Real Cycle",
        stages: [
            PlantStage(
                id: 1,
                name: "Seed",
                startDay: 0,
                endDay: 7,
                summary: "Striped seed hull splits underground as a bold taproot anchors deep.",
                botanicalNote: "Sunflowers germinate in 7–10 real days, sending roots deep before height."
            ),
            PlantStage(
                id: 2,
                name: "Seedling",
                startDay: 7,
                endDay: 20,
                summary: "Broad leaves open wide to capture sunlight.",
                botanicalNote: "Young sunflower buds track the sun from east to west each day."
            ),
            PlantStage(
                id: 3,
                name: "Stalk Surge",
                startDay: 20,
                endDay: 45,
                summary: "A sturdy fibrous stalk climbs higher each smoke-free day.",
                botanicalNote: "Real sunflowers can gain over an inch of height in a single day."
            ),
            PlantStage(
                id: 4,
                name: "Star Bud",
                startDay: 45,
                endDay: 65,
                summary: "A tight star-shaped green bud swells at the crown.",
                botanicalNote: "Hundreds of tiny disc florets arrange into a Fibonacci spiral inside."
            ),
            PlantStage(
                id: 5,
                name: "Golden Bloom",
                startDay: 65,
                endDay: 90,
                summary: "Radiant golden petals unfurl around a warm seed disc.",
                botanicalNote: "Day 90 maturity aligns closely with brain dopamine receptor normalization."
            )
        ]
    )

    static let cherryTomato = PlantSpecies(
        id: .cherryTomato,
        commonName: "Cherry Tomato",
        codeName: "SOLANUM",
        scientificName: "Solanum lycopersicum",
        cycleDays: 60,
        tagline: "Steady 60-day vine from seed to sun-ripened ruby harvest.",
        idealGoalLabel: "60-Day Real Cycle",
        stages: [
            PlantStage(
                id: 1,
                name: "Seed",
                startDay: 0,
                endDay: 7,
                summary: "Warm soil wakes the taproot underground.",
                botanicalNote: "Real tomato seeds germinate in 5–8 days."
            ),
            PlantStage(
                id: 2,
                name: "Sprout",
                startDay: 7,
                endDay: 18,
                summary: "Fuzzy green stem lifts feathery leaves toward the light.",
                botanicalNote: "Microscopic trichomes protect the climbing vine."
            ),
            PlantStage(
                id: 3,
                name: "Climbing Vine",
                startDay: 18,
                endDay: 32,
                summary: "Branches thicken and climb steadily taller each day.",
                botanicalNote: "During weeks 3–5 tomato vines rapidly expand."
            ),
            PlantStage(
                id: 4,
                name: "Blossoms",
                startDay: 32,
                endDay: 45,
                summary: "Star-shaped yellow flowers open along the branches.",
                botanicalNote: "A gentle breeze pollinates each blossom into fruit."
            ),
            PlantStage(
                id: 5,
                name: "Ripe Harvest",
                startDay: 45,
                endDay: 60,
                summary: "Clusters of ruby-red cherry tomatoes ripen right around Day 60.",
                botanicalNote: "Fast cherry varieties reach real harvest maturity around Day 55–65."
            )
        ]
    )

    static let basil = PlantSpecies(
        id: .basil,
        commonName: "Sweet Basil",
        codeName: "OCIMUM",
        scientificName: "Ocimum basilicum",
        cycleDays: 30,
        tagline: "Fast, fragrant 30-day sprint to your first clean month.",
        idealGoalLabel: "30-Day Real Cycle",
        stages: [
            PlantStage(
                id: 1,
                name: "Seed",
                startDay: 0,
                endDay: 5,
                summary: "Seed absorbs warm moisture and splits beneath the soil.",
                botanicalNote: "Sweet basil germinates in 5–7 real days."
            ),
            PlantStage(
                id: 2,
                name: "Sprout",
                startDay: 5,
                endDay: 10,
                summary: "Twin round cotyledons break into clean air.",
                botanicalNote: "Seed leaves fuel the sprout until aromatic true leaves form."
            ),
            PlantStage(
                id: 3,
                name: "True Leaves",
                startDay: 10,
                endDay: 20,
                summary: "Cupped aromatic basil leaves unfurl in alternating pairs.",
                botanicalNote: "Essential oils fill the leaves right as your sense of smell returns."
            ),
            PlantStage(
                id: 4,
                name: "Harvest Ready",
                startDay: 20,
                endDay: 30,
                summary: "Lush fragrant sweet basil thriving at Day 30.",
                botanicalNote: "Real 30-day basil harvest—plant Tomato or Oak Tree next!"
            )
        ]
    )

    static let all: [PlantSpecies] = [oakTree, sunflower, cherryTomato, basil]

    static func species(for id: PlantSpeciesID) -> PlantSpecies {
        switch id {
        case .oakTree: return oakTree
        case .sunflower: return sunflower
        case .cherryTomato: return cherryTomato
        case .basil: return basil
        }
    }
}
