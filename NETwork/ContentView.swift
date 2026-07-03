import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: DraftStore
    @State private var selectedTab: AppTab = .home
    @State private var selectedIdeaPrompt: String?

    var colorScheme: ColorScheme? {
        switch store.settings.theme {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house")
                }
                .tag(AppTab.home)

            LibraryView(selectedIdeaPrompt: $selectedIdeaPrompt)
                .tabItem {
                    Label("Library", systemImage: "books.vertical")
                }
                .tag(AppTab.library)

            IdeasView(selectedTab: $selectedTab, selectedIdeaPrompt: $selectedIdeaPrompt)
                .tabItem {
                    Label("Ideas", systemImage: "lightbulb")
                }
                .tag(AppTab.ideas)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(AppTab.settings)
        }
        .preferredColorScheme(colorScheme)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(DraftStore())
    }
}
