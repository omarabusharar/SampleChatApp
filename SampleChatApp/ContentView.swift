//
//  ContentView.swift
//  SampleChatApp
//
//  Created by Omar Abu Sharar on 8/28/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 15) {
                    MessageBubble(text: "Hello", isBot: false)
                    MessageBubble(text: "Hello, how can I help you?", isBot: true)
                }
            }
            .scrollEdgeEffectStyle(.soft, for: .vertical)
            .safeAreaBar(edge: .bottom, content: {
                HStack {
                    TextField("Type a message", text: .constant(""))
                        .padding(10)
                        .glassEffect()
                    Button("Send", systemImage: "arrow.up", action: {})
                        .buttonStyle(.glassProminent)
                        .buttonBorderShape(.circle)
                }
                
            })
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Clear", systemImage: "bubble.and.pencil", action: {
                    })
                }
            }
            
            .padding(.horizontal)
        }
    }
}

#Preview {
    ContentView()
}
