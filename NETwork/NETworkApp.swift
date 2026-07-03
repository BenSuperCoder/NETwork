//
//  NETworkApp.swift
//  NETwork
//
//  Created by James Sulak on 6/30/26.
//

import SwiftUI

@main
struct NETworkApp: App {
    @StateObject private var store = DraftStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
