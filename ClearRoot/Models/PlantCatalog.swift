import Foundation

enum PlantSpeciesID: String, CaseIterable, Codable, Identifiable {
    case basil
    case cherryTomato
    case sunflower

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
    static let basil = PlantSpecies(
        id: .basil,
        commonName: "Sweet Basil",
        scientificName: "Ocimum basilicum",
        cycleDays: 30,
        tagline: "Fast, fragrant 30-day sprint to your first clean month.",
        idealGoalLabel: "30-Day Real Cycle",
        stages: [
            PlantStage(
                id: 0,
                name: "Underground Awakening",
                startDay: 0,
                endDay: 5,
                summary: "Seed absorbs warm moisture and splits its outer coat beneath the soil.",
                botanicalNote: "Sweet basil seeds germinate in 5–7 real days. Invisible root work happens first—just like your first days off nicotine."
            ),
            PlantStage(
                id: 1,
                name: "First Sprout",
                startDay: 5,
                endDay: 10,
                summary: "Twin round cotyledons push through the topsoil into clean light.",
                botanicalNote: "These initial seed leaves power the plant until its true aromatic leaves develop."
            ),
            PlantStage(
                id: 2,
                name: "True Leaves Unfurling",
                startDay: 10,
                endDay: 18,
                summary: "Cupped, fragrant basil leaves appear in alternating pairs along the stem.",
                botanicalNote: "Essential oils like linalool begin filling the leaf glands—around the same days your own sense of smell sharpens."
            ),
            PlantStage(
                id: 3,
                name: "Lush Canopy",
                startDay: 18,
                endDay: 25,
                summary: "Side branches multiply and the stem firms up into a full green herb.",
                botanicalNote: "Steady sunlight builds resilient branching stems that bounce back easily from wind."
            ),
            PlantStage(
                id: 4,
                name: "Harvest Ready",
                startDay: 25,
                endDay: 30,
                summary: "A vibrant, full-grown sweet basil plant thriving in clean air.",
                botanicalNote: "In real gardens, 30-day basil is ready for its first harvest—and keeps producing all season long."
            )
        ]
    )

    static let cherryTomato = PlantSpecies(
        id: .cherryTomato,
        commonName: "Cherry Tomato",
        scientificName: "Solanum lycopersicum",
        cycleDays: 60,
        tagline: "Steady 60-day vine from seed to ruby-red harvest.",
        idealGoalLabel: "60-Day Real Cycle",
        stages: [
            PlantStage(
                id: 0,
                name: "Seed Germination",
                startDay: 0,
                endDay: 7,
                summary: "Taproot drives downward into soil while the seed prepares to break ground.",
                botanicalNote: "Real tomato seeds take 5–8 days to sprout. Deep roots anchor everything that grows above."
            ),
            PlantStage(
                id: 1,
                name: "Seedling Rise",
                startDay: 7,
                endDay: 18,
                summary: "Fuzzy green stem lifts feathery, serrated tomato leaves toward the sun.",
                botanicalNote: "Tiny hairs called trichomes coat the stem—nature's built-in defense against pests."
            ),
            PlantStage(
                id: 2,
                name: "Climbing Vine",
                startDay: 18,
                endDay: 32,
                summary: "Compound branches thicken and climb steadily taller each day.",
                botanicalNote: "During weeks 3–5, tomato vines double in height as their vascular system strengthens."
            ),
            PlantStage(
                id: 3,
                name: "Golden Blossoms",
                startDay: 32,
                endDay: 45,
                summary: "Star-shaped yellow flowers open in clusters along the vine.",
                botanicalNote: "Tomato flowers are self-pollinating—a gentle breeze is all it takes to set fruit."
            ),
            PlantStage(
                id: 4,
                name: "Green Fruit Swell",
                startDay: 45,
                endDay: 55,
                summary: "Glossy green cherry tomatoes form and plump up on the truss.",
                botanicalNote: "Sugars and lycopene accumulate inside each fruit as maturity approaches."
            ),
            PlantStage(
                id: 5,
                name: "Ripe Harvest",
                startDay: 55,
                endDay: 60,
                summary: "Clusters of sweet, sun-ripened red cherry tomatoes glow on the vine.",
                botanicalNote: "Fast-maturing cherry varieties reach their first ripe harvest right around Day 55–65."
            )
        ]
    )

    static let sunflower = PlantSpecies(
        id: .sunflower,
        commonName: "Mammoth Sunflower",
        scientificName: "Helianthus annuus",
        cycleDays: 90,
        tagline: "Iconic 90-day bloom matched to your brain's dopamine reset.",
        idealGoalLabel: "90-Day Real Cycle",
        stages: [
            PlantStage(
                id: 0,
                name: "Shell Crack & Root",
                startDay: 0,
                endDay: 7,
                summary: "Striped seed hull splits underground as a bold taproot anchors deep.",
                botanicalNote: "Sunflowers germinate in 7–10 real days, sending roots down far before you see height above."
            ),
            PlantStage(
                id: 1,
                name: "Broad Seedling",
                startDay: 7,
                endDay: 20,
                summary: "Heart-shaped leaves open wide to capture every ray of sunlight.",
                botanicalNote: "Young sunflower buds actually track the sun from east to west each day—called heliotropism."
            ),
            PlantStage(
                id: 2,
                name: "Stalk Surge",
                startDay: 20,
                endDay: 45,
                summary: "A strong fibrous stalk shoots upward with lush layered leaves.",
                botanicalNote: "During mid-growth, real sunflowers can gain over an inch of height in a single day."
            ),
            PlantStage(
                id: 3,
                name: "Star Bud Crown",
                startDay: 45,
                endDay: 65,
                summary: "A tight star-shaped green bud swells at the very top of the stalk.",
                botanicalNote: "Inside that bud, hundreds of tiny disc florets are arranging themselves into a mathematical spiral."
            ),
            PlantStage(
                id: 4,
                name: "Golden Bloom",
                startDay: 65,
                endDay: 80,
                summary: "Radiant golden petals unfurl around a warm Fibonacci seed center.",
                botanicalNote: "A single sunflower head isn't one flower—it's actually up to 1,500 miniature flowers working together."
            ),
            PlantStage(
                id: 5,
                name: "Peak Maturity",
                startDay: 80,
                endDay: 90,
                summary: "Towering in full golden radiance—90 real days of clean growth.",
                botanicalNote: "Right around Day 90, sunflowers finish maturing—the exact window when brain dopamine receptors normalize after quitting nicotine."
            )
        ]
    )

    static let all: [PlantSpecies] = [basil, cherryTomato, sunflower]

    static func species(for id: PlantSpeciesID) -> PlantSpecies {
        switch id {
        case .basil: return basil
        case .cherryTomato: return cherryTomato
        case .sunflower: return sunflower
        }
    }
}
