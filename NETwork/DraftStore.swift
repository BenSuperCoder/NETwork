import Combine
import Foundation

final class DraftStore: ObservableObject {
    @Published var drafts: [Draft] = [] {
        didSet { saveDrafts() }
    }

    @Published var account: UserAccount? = nil {
        didSet { saveAccount() }
    }

    @Published var settings = AppSettings() {
        didSet { saveSettings() }
    }

    private let defaults: UserDefaults
    private let draftsKey: String
    private let accountKey: String
    private let settingsKey: String

    init(defaults: UserDefaults = .standard, keyPrefix: String = "network") {
        self.defaults = defaults
        draftsKey = "\(keyPrefix)_drafts"
        accountKey = "\(keyPrefix)_account"
        settingsKey = "\(keyPrefix)_settings"

        loadDrafts()
        loadAccount()
        loadSettings()
    }

    func addDraft(title: String, body: String, ideaPrompt: String? = nil) -> (id: UUID, tokensAwarded: Int) {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let fallbackTitle = settings.defaultDraftTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let earnedBlocks = rewardBlocks(for: body, ideaPrompt: ideaPrompt)
        let tokensAwarded = awardTokens(forNewBlocks: earnedBlocks)

        let draft = Draft(
            title: cleanTitle.isEmpty ? (fallbackTitle.isEmpty ? "Untitled Draft" : fallbackTitle) : cleanTitle,
            body: body,
            createdAt: Date(),
            updatedAt: Date(),
            ideaPrompt: ideaPrompt,
            rewardBlocksEarned: earnedBlocks
        )

        drafts.insert(draft, at: 0)
        return (draft.id, tokensAwarded)
    }

    func updateDraft(id: UUID, title: String, body: String) -> Int? {
        guard let index = drafts.firstIndex(where: { $0.id == id }) else {
            return nil
        }

        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let fallbackTitle = settings.defaultDraftTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let currentBlocks = rewardBlocks(for: body, ideaPrompt: drafts[index].ideaPrompt)
        let newBlocks = max(0, currentBlocks - drafts[index].rewardBlocksEarned)
        let tokensAwarded = awardTokens(forNewBlocks: newBlocks)

        drafts[index].title = cleanTitle.isEmpty ? (fallbackTitle.isEmpty ? "Untitled Draft" : fallbackTitle) : cleanTitle
        drafts[index].body = body
        drafts[index].updatedAt = Date()
        if newBlocks > 0 {
            drafts[index].rewardBlocksEarned += newBlocks
        }
        return tokensAwarded
    }

    func deleteDrafts(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) {
            drafts.remove(at: index)
        }
    }

    func deleteDrafts(withIDs ids: [UUID]) {
        drafts.removeAll { draft in
            ids.contains(draft.id)
        }
    }

    func deleteAllDrafts() {
        drafts.removeAll()
    }

    func importDrafts(_ importedDrafts: [Draft]) -> Int {
        guard !importedDrafts.isEmpty else {
            return 0
        }

        var existingIDs = Set(drafts.map(\.id))
        var draftsToImport: [Draft] = []

        for var draft in importedDrafts {
            if existingIDs.contains(draft.id) {
                draft.id = UUID()
            }

            existingIDs.insert(draft.id)
            draftsToImport.append(draft)
        }

        drafts.insert(contentsOf: draftsToImport, at: 0)
        return draftsToImport.count
    }

    func createAccount(username: String, displayName: String, email: String) -> Bool {
        let cleanUsername = username
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        let cleanDisplayName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleanUsername.isEmpty, !cleanDisplayName.isEmpty else {
            return false
        }

        account = UserAccount(
            username: cleanUsername,
            displayName: cleanDisplayName,
            email: cleanEmail,
            createdAt: Date(),
            tokenBalance: 0,
            selectedLogoID: ShopCatalog.defaultLogoID,
            ownedLogoIDs: [ShopCatalog.defaultLogoID],
            selectedTitleID: nil,
            ownedTitleIDs: []
        )

        return true
    }

    func updateAccount(displayName: String, email: String, selectedLogoID: String? = nil, selectedTitleID: String? = nil) -> Bool {
        guard var account else {
            return false
        }

        let cleanDisplayName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleanDisplayName.isEmpty else {
            return false
        }

        account.displayName = cleanDisplayName
        account.email = cleanEmail
        if let selectedLogoID,
           account.ownedLogoIDs.contains(selectedLogoID) {
            account.selectedLogoID = selectedLogoID
        }
        if let selectedTitleID,
           account.ownedTitleIDs.contains(selectedTitleID) {
            account.selectedTitleID = selectedTitleID
        }
        self.account = account
        return true
    }

    func buyLogo(_ logo: ShopLogo) -> Bool {
        guard var account,
              !account.ownedLogoIDs.contains(logo.id),
              account.tokenBalance >= logo.cost else {
            return false
        }

        account.tokenBalance -= logo.cost
        account.ownedLogoIDs.append(logo.id)
        account.selectedLogoID = logo.id
        self.account = account
        return true
    }

    func selectLogo(id: String) -> Bool {
        guard var account,
              account.ownedLogoIDs.contains(id) else {
            return false
        }

        account.selectedLogoID = id
        self.account = account
        return true
    }

    func buyTitle(_ title: ShopTitle) -> Bool {
        guard var account,
              !account.ownedTitleIDs.contains(title.id),
              account.tokenBalance >= title.cost else {
            return false
        }

        account.tokenBalance -= title.cost
        account.ownedTitleIDs.append(title.id)
        account.selectedTitleID = title.id
        self.account = account
        return true
    }

    func selectTitle(id: String?) -> Bool {
        guard var account else {
            return false
        }

        if let id,
           !account.ownedTitleIDs.contains(id) {
            return false
        }

        account.selectedTitleID = id
        self.account = account
        return true
    }

    func deleteAccount() {
        account = nil
    }

    func resetSettings() {
        settings = AppSettings()
    }

    var totalWords: Int {
        drafts.reduce(0) { total, draft in
            total + wordCount(draft.body)
        }
    }

    private func rewardBlocks(for body: String, ideaPrompt: String?) -> Int {
        guard account != nil, ideaPrompt != nil else {
            return 0
        }

        return wordCount(body) / 20
    }

    private func awardTokens(forNewBlocks blocks: Int) -> Int {
        guard blocks > 0,
              var account else {
            return 0
        }

        let tokens = blocks * 3
        account.tokenBalance += tokens
        self.account = account
        return tokens
    }

    private func saveDrafts() {
        if let data = try? JSONEncoder().encode(drafts) {
            defaults.set(data, forKey: draftsKey)
        }
    }

    private func loadDrafts() {
        guard let data = defaults.data(forKey: draftsKey),
              let savedDrafts = try? JSONDecoder().decode([Draft].self, from: data) else {
            return
        }

        drafts = savedDrafts
    }

    private func saveAccount() {
        if let account,
           let data = try? JSONEncoder().encode(account) {
            defaults.set(data, forKey: accountKey)
        } else {
            defaults.removeObject(forKey: accountKey)
        }
    }

    private func loadAccount() {
        guard let data = defaults.data(forKey: accountKey),
              let savedAccount = try? JSONDecoder().decode(UserAccount.self, from: data) else {
            return
        }

        account = savedAccount
    }

    private func saveSettings() {
        if let data = try? JSONEncoder().encode(settings) {
            defaults.set(data, forKey: settingsKey)
        }
    }

    private func loadSettings() {
        guard let data = defaults.data(forKey: settingsKey),
              let savedSettings = try? JSONDecoder().decode(AppSettings.self, from: data) else {
            return
        }

        settings = savedSettings
    }
}
