import SwiftUI

struct ShopLogo: Identifiable {
    let id: String
    let name: String
    let cost: Int
    let color: Color
}

struct ShopTitle: Identifiable {
    let id: String
    let name: String
    let cost: Int
}

enum ShopCatalog {
    static let defaultLogoID = "person.crop.circle"

    static let logos = [
        ShopLogo(id: "sparkles", name: "Spark", cost: 6, color: .yellow),
        ShopLogo(id: "pencil.tip", name: "Scribe", cost: 12, color: .blue),
        ShopLogo(id: "book.closed", name: "Archivist", cost: 18, color: .green),
        ShopLogo(id: "bolt.circle", name: "Charged", cost: 30, color: .orange)
    ]

    static let titles = [
        ShopTitle(id: "draft-starter", name: "Draft Starter", cost: 9),
        ShopTitle(id: "wordsmith", name: "Wordsmith", cost: 18),
        ShopTitle(id: "idea-hunter", name: "Idea Hunter", cost: 30),
        ShopTitle(id: "story-architect", name: "Story Architect", cost: 45)
    ]

    static func logoName(for id: String) -> String {
        if id == defaultLogoID {
            return "Default"
        }

        return logos.first { $0.id == id }?.name ?? "Custom"
    }

    static func logoColor(for id: String) -> Color {
        logos.first { $0.id == id }?.color ?? .accentColor
    }

    static func titleName(for id: String?) -> String? {
        guard let id else {
            return nil
        }

        return titles.first { $0.id == id }?.name
    }
}
