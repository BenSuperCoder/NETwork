import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: DraftStore

    var latestDraft: Draft? {
        store.drafts.sorted { $0.updatedAt > $1.updatedAt }.first
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                Text("NETwork")
                    .font(.largeTitle)
                    .bold()

                if let account = store.account {
                    AccountProfileSummary(account: account)
                    StatCard(title: "Tokens", value: "\(account.tokenBalance)")
                } else {
                    Text("No account yet. Create one in Settings.")
                        .foregroundStyle(.secondary)
                }

                HStack {
                    StatCard(title: "Drafts", value: "\(store.drafts.count)")
                    StatCard(title: "Words", value: "\(store.totalWords)")
                }

                if let latestDraft {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Latest Draft")
                            .font(.headline)

                        Text(latestDraft.title)
                            .font(.title2)
                            .bold()

                        Text("\(wordCount(latestDraft.body)) words")
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.thinMaterial)
                    .cornerRadius(12)
                } else {
                    Text("No drafts yet. Create one in Library.")
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Home")
        }
    }
}

struct AccountProfileSummary: View {
    let account: UserAccount

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: account.selectedLogoID)
                .font(.title2)
                .foregroundStyle(ShopCatalog.logoColor(for: account.selectedLogoID))
                .frame(width: 36, height: 36)
                .background(.thinMaterial)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(account.displayName)
                    .font(.headline)

                HStack(spacing: 6) {
                    Text("@\(account.username)")

                    if let title = ShopCatalog.titleName(for: account.selectedTitleID) {
                        Text(title)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading) {
            Text(value)
                .font(.largeTitle)
                .bold()

            Text(title)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial)
        .cornerRadius(12)
    }
}
