import Foundation

struct Draft: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var body: String
    var createdAt: Date
    var updatedAt: Date
    var ideaPrompt: String?
    var rewardBlocksEarned: Int

    init(
        id: UUID = UUID(),
        title: String,
        body: String,
        createdAt: Date,
        updatedAt: Date,
        ideaPrompt: String? = nil,
        rewardBlocksEarned: Int = 0
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.ideaPrompt = ideaPrompt
        self.rewardBlocksEarned = rewardBlocksEarned
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case title
        case body
        case createdAt
        case updatedAt
        case ideaPrompt
        case rewardBlocksEarned
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        title = try container.decode(String.self, forKey: .title)
        body = try container.decode(String.self, forKey: .body)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        ideaPrompt = try container.decodeIfPresent(String.self, forKey: .ideaPrompt)
        rewardBlocksEarned = try container.decodeIfPresent(Int.self, forKey: .rewardBlocksEarned) ?? 0
    }
}

struct UserAccount: Codable, Equatable {
    var username: String
    var displayName: String
    var email: String
    var createdAt: Date
    var tokenBalance: Int
    var selectedLogoID: String
    var ownedLogoIDs: [String]
    var selectedTitleID: String?
    var ownedTitleIDs: [String]

    init(
        username: String,
        displayName: String,
        email: String,
        createdAt: Date,
        tokenBalance: Int = 0,
        selectedLogoID: String = ShopCatalog.defaultLogoID,
        ownedLogoIDs: [String] = [ShopCatalog.defaultLogoID],
        selectedTitleID: String? = nil,
        ownedTitleIDs: [String] = []
    ) {
        self.username = username
        self.displayName = displayName
        self.email = email
        self.createdAt = createdAt
        self.tokenBalance = tokenBalance
        self.selectedLogoID = selectedLogoID
        self.ownedLogoIDs = Array(Set(ownedLogoIDs + [selectedLogoID, ShopCatalog.defaultLogoID]))
        self.selectedTitleID = selectedTitleID
        self.ownedTitleIDs = ownedTitleIDs
    }

    private enum CodingKeys: String, CodingKey {
        case username
        case displayName
        case email
        case createdAt
        case tokenBalance
        case selectedLogoID
        case ownedLogoIDs
        case selectedTitleID
        case ownedTitleIDs
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        username = try container.decode(String.self, forKey: .username)
        displayName = try container.decode(String.self, forKey: .displayName)
        email = try container.decode(String.self, forKey: .email)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        tokenBalance = try container.decodeIfPresent(Int.self, forKey: .tokenBalance) ?? 0
        selectedLogoID = try container.decodeIfPresent(String.self, forKey: .selectedLogoID) ?? ShopCatalog.defaultLogoID
        let savedLogoIDs = try container.decodeIfPresent([String].self, forKey: .ownedLogoIDs) ?? [ShopCatalog.defaultLogoID]
        ownedLogoIDs = Array(Set(savedLogoIDs + [selectedLogoID, ShopCatalog.defaultLogoID]))
        selectedTitleID = try container.decodeIfPresent(String.self, forKey: .selectedTitleID)
        ownedTitleIDs = try container.decodeIfPresent([String].self, forKey: .ownedTitleIDs) ?? []
    }
}

enum AppTab: Hashable {
    case home
    case library
    case ideas
    case settings
}

enum AppTheme: String, Codable, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
}

struct AppSettings: Codable, Equatable {
    var theme: AppTheme = .system
    var writingFontSize: Double = 17
    var showWordCount: Bool = true
    var showCharacterCount: Bool = false
    var focusMode: Bool = false
    var defaultDraftTitle: String = "Untitled Draft"
}

func wordCount(_ text: String) -> Int {
    text.split { character in
        character.isWhitespace
    }.count
}

func tokenRewardProgressText(wordCount: Int, rewardBlocksEarned: Int, ideaPrompt: String?) -> String? {
    guard ideaPrompt != nil else {
        return nil
    }

    let nextRewardWordCount = (rewardBlocksEarned + 1) * 20
    let wordsRemaining = max(0, nextRewardWordCount - wordCount)

    if wordsRemaining == 0 {
        return "Next autosave earns 3 tokens."
    }

    return "Next reward in \(wordsRemaining) \(wordsRemaining == 1 ? "word" : "words")."
}
