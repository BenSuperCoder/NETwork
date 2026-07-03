import XCTest
@testable import NETwork

@MainActor
final class DraftRewardTests: XCTestCase {
    func testIdeaDraftRewardsOnlyNewTwentyWordBlocks() {
        let suiteName = "NETworkTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer {
            defaults.removePersistentDomain(forName: suiteName)
        }

        let store = DraftStore(defaults: defaults, keyPrefix: "test")
        XCTAssertTrue(store.createAccount(username: "writer", displayName: "Writer", email: ""))

        let initial = store.addDraft(
            title: "Idea",
            body: words(19),
            ideaPrompt: "Write from a prompt."
        )

        XCTAssertEqual(initial.tokensAwarded, 0)
        XCTAssertEqual(store.account?.tokenBalance, 0)
        XCTAssertEqual(store.drafts.first?.rewardBlocksEarned, 0)

        XCTAssertEqual(store.updateDraft(id: initial.id, title: "Idea", body: words(20)), 3)
        XCTAssertEqual(store.account?.tokenBalance, 3)
        XCTAssertEqual(store.drafts.first?.rewardBlocksEarned, 1)

        XCTAssertEqual(store.updateDraft(id: initial.id, title: "Idea", body: words(40)), 3)
        XCTAssertEqual(store.account?.tokenBalance, 6)
        XCTAssertEqual(store.drafts.first?.rewardBlocksEarned, 2)

        XCTAssertEqual(store.updateDraft(id: initial.id, title: "Idea", body: words(40)), 0)
        XCTAssertEqual(store.account?.tokenBalance, 6)
        XCTAssertEqual(store.drafts.first?.rewardBlocksEarned, 2)

        XCTAssertEqual(store.updateDraft(id: initial.id, title: "Idea", body: words(10)), 0)
        XCTAssertEqual(store.account?.tokenBalance, 6)
        XCTAssertEqual(store.drafts.first?.rewardBlocksEarned, 2)
    }

    func testIdeaDraftCanEarnMultipleBlocksOnFirstSave() {
        let suiteName = "NETworkTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer {
            defaults.removePersistentDomain(forName: suiteName)
        }

        let store = DraftStore(defaults: defaults, keyPrefix: "test")
        XCTAssertTrue(store.createAccount(username: "writer", displayName: "Writer", email: ""))

        let result = store.addDraft(
            title: "Long Idea",
            body: words(45),
            ideaPrompt: "Write from a prompt."
        )

        XCTAssertEqual(result.tokensAwarded, 6)
        XCTAssertEqual(store.account?.tokenBalance, 6)
        XCTAssertEqual(store.drafts.first?.rewardBlocksEarned, 2)
    }

    func testIdeaDraftsDoNotEarnWithoutAccount() {
        let suiteName = "NETworkTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer {
            defaults.removePersistentDomain(forName: suiteName)
        }

        let store = DraftStore(defaults: defaults, keyPrefix: "test")
        let result = store.addDraft(
            title: "No Account",
            body: words(40),
            ideaPrompt: "Write from a prompt."
        )

        XCTAssertEqual(result.tokensAwarded, 0)
        XCTAssertNil(store.account)
        XCTAssertEqual(store.drafts.first?.rewardBlocksEarned, 0)
    }

    private func words(_ count: Int) -> String {
        (0..<count).map { "word\($0)" }.joined(separator: " ")
    }
}
