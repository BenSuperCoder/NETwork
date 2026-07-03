import Foundation
import SwiftUI
import UniformTypeIdentifiers

struct LogoShopRow: View {
    @EnvironmentObject var store: DraftStore
    let logo: ShopLogo
    @Binding var message: String

    private var isOwned: Bool {
        store.account?.ownedLogoIDs.contains(logo.id) == true
    }

    private var isSelected: Bool {
        store.account?.selectedLogoID == logo.id
    }

    private var canBuy: Bool {
        (store.account?.tokenBalance ?? 0) >= logo.cost
    }

    var body: some View {
        HStack {
            Image(systemName: logo.id)
                .foregroundStyle(logo.color)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(logo.name)
                Text("\(logo.cost) tokens")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }

            if isOwned {
                Button(isSelected ? "Selected" : "Select") {
                    if store.selectLogo(id: logo.id) {
                        message = "\(logo.name) selected."
                    }
                }
                .disabled(isSelected)
            } else {
                Button(canBuy ? "Buy" : "\(logo.cost) tokens") {
                    if store.buyLogo(logo) {
                        message = "\(logo.name) unlocked."
                    } else {
                        message = "Not enough tokens."
                    }
                }
                .disabled(!canBuy)
            }
        }
    }
}

struct DefaultLogoRow: View {
    @EnvironmentObject var store: DraftStore
    @Binding var message: String

    private var isSelected: Bool {
        store.account?.selectedLogoID == ShopCatalog.defaultLogoID
    }

    var body: some View {
        HStack {
            Image(systemName: ShopCatalog.defaultLogoID)
                .foregroundStyle(Color.accentColor)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text("Default")
                Text("Owned")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }

            Button(isSelected ? "Selected" : "Select") {
                if store.selectLogo(id: ShopCatalog.defaultLogoID) {
                    message = "Default logo selected."
                }
            }
            .disabled(isSelected)
        }
    }
}

struct TitleShopRow: View {
    @EnvironmentObject var store: DraftStore
    let title: ShopTitle
    @Binding var message: String

    private var isOwned: Bool {
        store.account?.ownedTitleIDs.contains(title.id) == true
    }

    private var isSelected: Bool {
        store.account?.selectedTitleID == title.id
    }

    private var canBuy: Bool {
        (store.account?.tokenBalance ?? 0) >= title.cost
    }

    var body: some View {
        HStack {
            Image(systemName: "text.badge.star")
                .foregroundStyle(.purple)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(title.name)
                Text("\(title.cost) tokens")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }

            if isOwned {
                Button(isSelected ? "Selected" : "Select") {
                    if store.selectTitle(id: title.id) {
                        message = "\(title.name) selected."
                    }
                }
                .disabled(isSelected)
            } else {
                Button(canBuy ? "Buy" : "\(title.cost) tokens") {
                    if store.buyTitle(title) {
                        message = "\(title.name) unlocked."
                    } else {
                        message = "Not enough tokens."
                    }
                }
                .disabled(!canBuy)
            }
        }
    }
}

struct NoTitleRow: View {
    @EnvironmentObject var store: DraftStore
    @Binding var message: String

    private var isSelected: Bool {
        store.account?.selectedTitleID == nil
    }

    var body: some View {
        HStack {
            Image(systemName: "textformat")
                .foregroundStyle(.secondary)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text("No Title")
                Text("Owned")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }

            Button(isSelected ? "Selected" : "Select") {
                if store.selectTitle(id: nil) {
                    message = "Title hidden."
                }
            }
            .disabled(isSelected)
        }
    }
}

struct ProfilePreview: View {
    let account: UserAccount

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: account.selectedLogoID)
                .font(.largeTitle)
                .foregroundStyle(ShopCatalog.logoColor(for: account.selectedLogoID))
                .frame(width: 52, height: 52)
                .background(.thinMaterial)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(account.displayName)
                    .font(.title3)
                    .bold()

                Text("@\(account.username)")
                    .foregroundStyle(.secondary)

                if let title = ShopCatalog.titleName(for: account.selectedTitleID) {
                    Label(title, systemImage: "text.badge.star")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct SettingsView: View {
    @EnvironmentObject var store: DraftStore

    @State private var username = ""
    @State private var displayName = ""
    @State private var email = ""

    @State private var accountMessage = ""
    @State private var backupMessage = ""
    @State private var showingExportDrafts = false
    @State private var showingImportDrafts = false
    @State private var showingDeleteDraftsWarning = false
    @State private var showingDeleteAccountWarning = false
    @State private var showingResetSettingsWarning = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Account") {
                    if let account = store.account {
                        AccountProfileSummary(account: account)
                        Text("Token Balance: \(account.tokenBalance)")
                            .font(.headline)
                        Text("@\(account.username)")
                            .foregroundStyle(.secondary)

                        if !account.email.isEmpty {
                            Text(account.email)
                                .foregroundStyle(.secondary)
                        }

                        TextField("Display name", text: $displayName)
                        TextField("Email", text: $email)

                        Button("Save Account Changes") {
                            if store.updateAccount(displayName: displayName, email: email) {
                                loadAccountFields()
                                accountMessage = "Account saved."
                            } else {
                                accountMessage = "Display name is required."
                            }
                        }

                        Button("Delete Account", role: .destructive) {
                            showingDeleteAccountWarning = true
                        }
                    } else {
                        Text("Create a local NETwork account.")

                        TextField("Username", text: $username)

                        TextField("Display name", text: $displayName)

                        TextField("Email optional", text: $email)

                        Button("Create Account") {
                            let created = store.createAccount(
                                username: username,
                                displayName: displayName,
                                email: email
                            )

                            if created {
                                username = ""
                                accountMessage = "Account created and saved."
                            } else {
                                accountMessage = "Add a username and display name."
                            }
                        }
                    }

                    if !accountMessage.isEmpty {
                        Text(accountMessage)
                            .foregroundStyle(.secondary)
                    }
                }

                if let account = store.account {
                    Section("Profile Preview") {
                        ProfilePreview(account: account)
                    }

                    Section("Logo Shop") {
                        DefaultLogoRow(message: $accountMessage)
                        ForEach(ShopCatalog.logos) { logo in
                            LogoShopRow(logo: logo, message: $accountMessage)
                        }
                    }

                    Section("Title Shop") {
                        NoTitleRow(message: $accountMessage)
                        ForEach(ShopCatalog.titles) { title in
                            TitleShopRow(title: title, message: $accountMessage)
                        }
                    }
                }

                Section("Appearance") {
                    Picker("Theme", selection: Binding(
                        get: { store.settings.theme },
                        set: { store.settings.theme = $0 }
                    )) {
                        ForEach(AppTheme.allCases) { theme in
                            Text(theme.displayName).tag(theme)
                        }
                    }

                    VStack(alignment: .leading) {
                        Text("Writing Font Size: \(Int(store.settings.writingFontSize))")

                        Slider(value: Binding(
                            get: { store.settings.writingFontSize },
                            set: { store.settings.writingFontSize = $0 }
                        ), in: 14...28, step: 1)
                    }
                }

                Section("Writing") {
                    Toggle("Show Word Count", isOn: Binding(
                        get: { store.settings.showWordCount },
                        set: { store.settings.showWordCount = $0 }
                    ))

                    Toggle("Show Character Count", isOn: Binding(
                        get: { store.settings.showCharacterCount },
                        set: { store.settings.showCharacterCount = $0 }
                    ))

                    Toggle("Focus Mode", isOn: Binding(
                        get: { store.settings.focusMode },
                        set: { store.settings.focusMode = $0 }
                    ))

                    TextField("Default Draft Title", text: Binding(
                        get: { store.settings.defaultDraftTitle },
                        set: { store.settings.defaultDraftTitle = $0 }
                    ))
                }

                Section("Storage") {
                    Text("Saved drafts: \(store.drafts.count)")
                    Text("Total words: \(store.totalWords)")

                    Button("Export Draft Backup") {
                        showingExportDrafts = true
                    }
                    .disabled(store.drafts.isEmpty)

                    Button("Import Draft Backup") {
                        showingImportDrafts = true
                    }

                    if !backupMessage.isEmpty {
                        Text(backupMessage)
                            .foregroundStyle(.secondary)
                    }

                    Button("Delete All Drafts", role: .destructive) {
                        showingDeleteDraftsWarning = true
                    }
                }

                Section("Reset") {
                    Button("Reset Settings", role: .destructive) {
                        showingResetSettingsWarning = true
                    }
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                loadAccountFields()
            }
            .fileExporter(
                isPresented: $showingExportDrafts,
                document: DraftBackupDocument(drafts: store.drafts),
                contentType: .json,
                defaultFilename: "NETwork Drafts"
            ) { result in
                switch result {
                case .success:
                    backupMessage = "Draft backup exported."
                case .failure(let error):
                    backupMessage = "Export failed: \(error.localizedDescription)"
                }
            }
            .fileImporter(
                isPresented: $showingImportDrafts,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                importDraftBackup(from: result)
            }
            .alert("Delete all drafts?", isPresented: $showingDeleteDraftsWarning) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    store.deleteAllDrafts()
                }
            } message: {
                Text("This cannot be undone.")
            }
            .alert("Delete account?", isPresented: $showingDeleteAccountWarning) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    store.deleteAccount()
                    username = ""
                    displayName = ""
                    email = ""
                    accountMessage = "Account deleted."
                }
            } message: {
                Text("This removes the saved local account. Your drafts will stay.")
            }
            .alert("Reset settings?", isPresented: $showingResetSettingsWarning) {
                Button("Cancel", role: .cancel) { }
                Button("Reset", role: .destructive) {
                    store.resetSettings()
                }
            } message: {
                Text("This resets the theme, font size, word count, and writing options.")
            }
        }
    }

    private func loadAccountFields() {
        guard let account = store.account else {
            return
        }

        displayName = account.displayName
        email = account.email
    }

    private func importDraftBackup(from result: Result<[URL], Error>) {
        do {
            guard let url = try result.get().first else {
                backupMessage = "No backup selected."
                return
            }

            let canAccess = url.startAccessingSecurityScopedResource()
            defer {
                if canAccess {
                    url.stopAccessingSecurityScopedResource()
                }
            }

            let data = try Data(contentsOf: url)
            let importedDrafts = try JSONDecoder().decode([Draft].self, from: data)
            let count = store.importDrafts(importedDrafts)
            backupMessage = "Imported \(count) \(count == 1 ? "draft" : "drafts")."
        } catch {
            backupMessage = "Import failed: \(error.localizedDescription)"
        }
    }
}
