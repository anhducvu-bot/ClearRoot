import Foundation

enum GardenChapterID: String, CaseIterable, Codable, Identifiable {
    case daisy
    case tulip
    case berry
    case sunflower
    case sakura
    case oak
    case lantern

    var id: String { rawValue }
}

struct GardenChapter: Identifiable, Equatable, Hashable {
    let id: Int
    let key: GardenChapterID
    let code: String
    let name: String
    let startDay: Double
    let endDay: Double
    let note: String
}

enum GardenCatalog {
    static let chapters: [GardenChapter] = [
        GardenChapter(
            id: 1,
            key: .daisy,
            code: "CH 01",
            name: "Clover & Daisy",
            startDay: 0,
            endDay: 7,
            note: "Your first 7 smoke-free days sprout a fresh tuft of clover and white-gold daisies."
        ),
        GardenChapter(
            id: 2,
            key: .tulip,
            code: "CH 02",
            name: "Tulip & Lavender",
            startDay: 7,
            endDay: 21,
            note: "As taste buds renew, coral tulips and fragrant violet lavender bloom beside your daisies."
        ),
        GardenChapter(
            id: 3,
            key: .berry,
            code: "CH 03",
            name: "Wild Berry Bush",
            startDay: 21,
            endDay: 45,
            note: "Through Month 1, a lush berry shrub fills out with bright ruby and indigo berries."
        ),
        GardenChapter(
            id: 4,
            key: .sunflower,
            code: "CH 04",
            name: "Mammoth Sunflower",
            startDay: 45,
            endDay: 90,
            note: "Matching your 90-day dopamine reset, a tall golden sunflower crowns the garden."
        ),
        GardenChapter(
            id: 5,
            key: .sakura,
            code: "CH 05",
            name: "Sakura Tree",
            startDay: 90,
            endDay: 180,
            note: "Past 3 months, a sculpted cherry blossom tree arches overhead with drifting pink petals."
        ),
        GardenChapter(
            id: 6,
            key: .oak,
            code: "CH 06",
            name: "Ancient Oak & Pond",
            startDay: 180,
            endDay: 365,
            note: "At 1 full year clean, a towering oak and shimmering lily-pad pond anchor your sanctuary."
        ),
        GardenChapter(
            id: 7,
            key: .lantern,
            code: "CH 07",
            name: "Lantern Sanctuary",
            startDay: 365,
            endDay: 730,
            note: "On the road to 2 years, a warm glowing stone lantern and fireflies complete your garden."
        )
    ]

    static func currentChapter(forEffectiveDays days: Double) -> GardenChapter {
        let clamped = max(0, days)
        for chapter in chapters where clamped < chapter.endDay {
            return chapter
        }
        return chapters[chapters.count - 1]
    }

    static func progress(of chapter: GardenChapter, forEffectiveDays days: Double) -> Double {
        let clamped = max(0, days)
        if clamped <= chapter.startDay {
            return 0.0
        }
        if clamped >= chapter.endDay {
            return 1.0
        }
        let span = max(1e-6, chapter.endDay - chapter.startDay)
        return min(1.0, max(0.0, (clamped - chapter.startDay) / span))
    }

    static func completedCount(forEffectiveDays days: Double) -> Int {
        let clamped = max(0, days)
        return chapters.filter { clamped >= $0.endDay }.count
    }

    static func chapter(for key: GardenChapterID) -> GardenChapter {
        chapters.first(where: { $0.key == key }) ?? chapters[0]
    }
}
