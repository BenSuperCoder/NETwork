import SwiftUI

struct IdeasView: View {
    @EnvironmentObject var store: DraftStore
    @Binding var selectedTab: AppTab
    @Binding var selectedIdeaPrompt: String?
    @State private var ideaMessage = ""

    let prompts = [
        "Write about a secret door that appears in your house.",
        "Describe a city where nobody sleeps.",
        "Write a letter from the future.",
        "Create a character who collects impossible objects.",
        "Start a story with: The map was wrong.",
        "Write about a machine that remembers dreams.",
        "Describe the first page of a mysterious book."
    ]

    var body: some View {
        NavigationStack {
            List {
                if !ideaMessage.isEmpty {
                    Text(ideaMessage)
                        .foregroundStyle(.secondary)
                }

                ForEach(prompts, id: \.self) { prompt in
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(prompt)
                                .font(.headline)

                            Text("Use this as a starting point for a new draft.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Button("Use") {
                            guard store.account != nil else {
                                ideaMessage = "Create an account in Settings before using ideas to earn tokens."
                                return
                            }

                            selectedIdeaPrompt = prompt
                            selectedTab = .library
                            ideaMessage = ""
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Ideas")
        }
    }
}
