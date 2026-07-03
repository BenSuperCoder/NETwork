import SwiftUI

enum DraftSaveStatus: Equatable {
    case idle
    case unsaved
    case saving
    case saved(String)
    case failed(String)

    var message: String {
        switch self {
        case .idle:
            return ""
        case .unsaved:
            return "Unsaved changes"
        case .saving:
            return "Saving..."
        case .saved(let message), .failed(let message):
            return message
        }
    }

    var color: Color {
        switch self {
        case .idle, .saved:
            return .secondary
        case .unsaved, .saving:
            return .orange
        case .failed:
            return .red
        }
    }
}

enum DraftSortOption: String, CaseIterable, Identifiable {
    case recentlyUpdated = "Recently Updated"
    case createdDate = "Created Date"
    case title = "Title"
    case wordCount = "Word Count"

    var id: String { rawValue }
}

struct LibraryView: View {
    @EnvironmentObject var store: DraftStore
    @Binding var selectedIdeaPrompt: String?
    @State private var isCreatingDraft = false
    @State private var searchText = ""
    @State private var sortOption = DraftSortOption.recentlyUpdated

    private var visibleDrafts: [Draft] {
        let cleanSearch = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let filteredDrafts: [Draft]

        if cleanSearch.isEmpty {
            filteredDrafts = store.drafts
        } else {
            filteredDrafts = store.drafts.filter { draft in
                draft.title.localizedCaseInsensitiveContains(cleanSearch) ||
                draft.body.localizedCaseInsensitiveContains(cleanSearch) ||
                (draft.ideaPrompt?.localizedCaseInsensitiveContains(cleanSearch) == true)
            }
        }

        switch sortOption {
        case .recentlyUpdated:
            return filteredDrafts.sorted { $0.updatedAt > $1.updatedAt }
        case .createdDate:
            return filteredDrafts.sorted { $0.createdAt > $1.createdAt }
        case .title:
            return filteredDrafts.sorted {
                $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
            }
        case .wordCount:
            return filteredDrafts.sorted { wordCount($0.body) > wordCount($1.body) }
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Sort", selection: $sortOption) {
                    ForEach(DraftSortOption.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .padding([.horizontal, .top])

                List {
                    if store.drafts.isEmpty {
                        Text("No drafts saved yet.")
                            .foregroundStyle(.secondary)
                    } else if visibleDrafts.isEmpty {
                        Text("No drafts match your search.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(visibleDrafts) { draft in
                            NavigationLink {
                                DraftDetailView(draftID: draft.id)
                            } label: {
                                VStack(alignment: .leading) {
                                    Text(draft.title)
                                        .font(.headline)

                                    Text("\(wordCount(draft.body)) words")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .onDelete(perform: deleteVisibleDrafts)
                    }
                }

                Button {
                    isCreatingDraft = true
                } label: {
                    Label("Create New", systemImage: "square.and.pencil")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .padding()
            }
            .navigationTitle("Library")
            .searchable(text: $searchText, prompt: "Search drafts")
            .navigationDestination(isPresented: $isCreatingDraft) {
                WriterView(selectedIdeaPrompt: $selectedIdeaPrompt)
            }
            .onChange(of: selectedIdeaPrompt) { _, prompt in
                if prompt != nil {
                    isCreatingDraft = true
                }
            }
            .onAppear {
                if selectedIdeaPrompt != nil {
                    isCreatingDraft = true
                }
            }
        }
    }

    private func deleteVisibleDrafts(at offsets: IndexSet) {
        let ids = offsets.map { visibleDrafts[$0].id }
        store.deleteDrafts(withIDs: ids)
    }
}

struct WriterView: View {
    @EnvironmentObject var store: DraftStore
    @Binding var selectedIdeaPrompt: String?

    @State private var title = ""
    @State private var bodyText = ""
    @State private var saveStatus = DraftSaveStatus.idle
    @State private var savedDraftID: UUID?
    @State private var draftIdeaPrompt: String?
    @State private var saveTrigger = 0

    private var navigationTitle: String {
        guard savedDraftID != nil else {
            return "New Draft"
        }

        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return cleanTitle.isEmpty ? store.settings.defaultDraftTitle : cleanTitle
    }

    private var rewardProgressMessage: String? {
        let draft = savedDraftID.flatMap { id in
            store.drafts.first { $0.id == id }
        }
        let ideaPrompt = draft?.ideaPrompt ?? draftIdeaPrompt ?? selectedIdeaPrompt

        return tokenRewardProgressText(
            wordCount: wordCount(bodyText),
            rewardBlocksEarned: draft?.rewardBlocksEarned ?? 0,
            ideaPrompt: ideaPrompt
        )
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                if let ideaPrompt = draftIdeaPrompt ?? selectedIdeaPrompt {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Idea Prompt")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text(ideaPrompt)
                            .font(.headline)

                        if let rewardProgressMessage {
                            Text(rewardProgressMessage)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.thinMaterial)
                    .cornerRadius(8)
                }

                if !store.settings.focusMode {
                    TextField(store.settings.defaultDraftTitle, text: $title)
                        .textFieldStyle(.roundedBorder)
                }

                TextEditor(text: $bodyText)
                    .font(.system(size: store.settings.writingFontSize))
                    .border(Color.gray.opacity(0.4))
                    .frame(maxHeight: .infinity)

                HStack {
                    if store.settings.showWordCount {
                        Text("Words: \(wordCount(bodyText))")
                            .foregroundStyle(.secondary)
                    }

                    if store.settings.showCharacterCount {
                        Text("Characters: \(bodyText.count)")
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button("Clear") {
                        title = ""
                        bodyText = ""
                        saveStatus = .idle
                        selectedIdeaPrompt = nil
                        draftIdeaPrompt = nil
                        savedDraftID = nil
                    }

                    Button("Save Now") {
                        saveDraft()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }

                if !saveStatus.message.isEmpty {
                    Text(saveStatus.message)
                        .foregroundStyle(saveStatus.color)
                }
            }
            .padding()
            .navigationTitle(navigationTitle)
            .onAppear {
                draftIdeaPrompt = selectedIdeaPrompt
            }
            .onChange(of: title) { _, _ in
                scheduleAutosave()
            }
            .onChange(of: bodyText) { _, _ in
                scheduleAutosave()
            }
            .task(id: saveTrigger) {
                guard saveTrigger > 0 else {
                    return
                }

                try? await Task.sleep(for: .milliseconds(900))
                guard !Task.isCancelled else {
                    return
                }

                saveDraft()
            }
        }
    }

    private func scheduleAutosave() {
        guard !bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }

        saveStatus = .unsaved
        saveTrigger += 1
    }

    private func saveDraft() {
        guard !bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }

        saveStatus = .saving

        if let savedDraftID,
           let tokensAwarded = store.updateDraft(id: savedDraftID, title: title, body: bodyText) {
            saveStatus = .saved(tokensAwarded > 0 ? "Saved. Earned \(tokensAwarded) tokens." : "Saved")
        } else {
            let ideaPrompt = draftIdeaPrompt ?? selectedIdeaPrompt
            let result = store.addDraft(title: title, body: bodyText, ideaPrompt: ideaPrompt)
            savedDraftID = result.id
            draftIdeaPrompt = ideaPrompt
            selectedIdeaPrompt = nil
            saveStatus = .saved(result.tokensAwarded > 0 ? "Saved. Earned \(result.tokensAwarded) tokens." : "Saved")
        }
    }
}

struct DraftDetailView: View {
    @EnvironmentObject var store: DraftStore

    let draftID: UUID

    @State private var title = ""
    @State private var bodyText = ""
    @State private var saveStatus = DraftSaveStatus.idle
    @State private var saveTrigger = 0
    @State private var isLoadingDraft = false

    private var currentDraft: Draft? {
        store.drafts.first { $0.id == draftID }
    }

    private var rewardProgressMessage: String? {
        tokenRewardProgressText(
            wordCount: wordCount(bodyText),
            rewardBlocksEarned: currentDraft?.rewardBlocksEarned ?? 0,
            ideaPrompt: currentDraft?.ideaPrompt
        )
    }

    var body: some View {
        VStack(spacing: 12) {
            if let draft = currentDraft,
               let ideaPrompt = draft.ideaPrompt {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Idea Prompt")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(ideaPrompt)
                        .font(.headline)

                    if let rewardProgressMessage {
                        Text(rewardProgressMessage)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.thinMaterial)
                .cornerRadius(8)
            }

            if !store.settings.focusMode {
                TextField("Draft title", text: $title)
                    .textFieldStyle(.roundedBorder)
            }

            TextEditor(text: $bodyText)
                .font(.system(size: store.settings.writingFontSize))
                .border(Color.gray.opacity(0.4))

            HStack {
                if store.settings.showWordCount {
                    Text("Words: \(wordCount(bodyText))")
                        .foregroundStyle(.secondary)
                }

                if store.settings.showCharacterCount {
                    Text("Characters: \(bodyText.count)")
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button("Save Now") {
                    saveDraft()
                }
                .buttonStyle(.borderedProminent)
            }

            if !saveStatus.message.isEmpty {
                Text(saveStatus.message)
                    .foregroundStyle(saveStatus.color)
            }
        }
        .padding()
        .navigationTitle("Edit Draft")
        .onAppear {
            loadDraft()
        }
        .onChange(of: title) { _, _ in
            scheduleAutosave()
        }
        .onChange(of: bodyText) { _, _ in
            scheduleAutosave()
        }
        .task(id: saveTrigger) {
            guard saveTrigger > 0 else {
                return
            }

            try? await Task.sleep(for: .milliseconds(900))
            guard !Task.isCancelled else {
                return
            }

            saveDraft()
        }
    }

    private func loadDraft() {
        guard let draft = currentDraft else {
            return
        }

        isLoadingDraft = true
        title = draft.title
        bodyText = draft.body
        saveStatus = .saved("Saved")
        isLoadingDraft = false
    }

    private func scheduleAutosave() {
        guard !isLoadingDraft else {
            return
        }

        saveStatus = .unsaved
        saveTrigger += 1
    }

    private func saveDraft() {
        saveStatus = .saving

        if let tokensAwarded = store.updateDraft(id: draftID, title: title, body: bodyText) {
            saveStatus = .saved(tokensAwarded > 0 ? "Saved. Earned \(tokensAwarded) tokens." : "Saved")
        } else {
            saveStatus = .failed("This draft no longer exists.")
        }
    }
}
