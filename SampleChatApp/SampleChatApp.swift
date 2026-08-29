//
//  SampleChatAppApp.swift
//  SampleChatApp
//
//  Created by Omar Abu Sharar on 8/28/26.
//

import SwiftUI
import SwiftData

@main
struct SampleChatAppApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Conversation.self])
    }
}
