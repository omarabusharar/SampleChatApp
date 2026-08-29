//
//  ContentView.swift
//  SampleChatApp
//
//  Created by Omar Abu Sharar on 8/28/26.
//

// Main Interface

import SwiftUI

struct ContentView: View {
    @State private var input: String = ""
   
    @State var messages: [Message] = []
    var body: some View {
        NavigationStack {
            ScrollView {
                // Lazy means content is only loaded when it appears on screen
                // useful for long lists or lists with detailed content, e.g. if you add math equations into the mix and embed Latex
                LazyVStack(spacing: 15) {
                    ForEach(messages) { message in
                        MessageBubble(text: message.text, isBot: message.isBot)
                    }
                }
                .padding(.horizontal)
            }
            .scrollEdgeEffectStyle(.soft, for: .vertical)
            // use instead of overlay so content moves when system elements such as keyboard appear
            .safeAreaBar(edge: .bottom, content: {
                HStack {
                    TextField("Type a message", text: $input)
                        .padding(10)
                        .glassEffect()
                    Button("Send", systemImage: "arrow.up", action: {
                       
                        messages.append(Message(text: input, isBot: false, timestamp: Date()))
                        
                        input = ""
                    })
                        .buttonStyle(.glassProminent)
                        .buttonBorderShape(.circle)
                        .disabled(input.isEmpty)
                }
                .padding()
                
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
    let previewMessages: [Message] = [
        Message(text: "Hello", isBot: false, timestamp: .now),
        Message(text: "Hello, how can I help you?", isBot: true, timestamp: Date()),
        Message(text: "What is a synonym for surge?", isBot: false, timestamp: Date()),
        Message(text: "A synonym for surge is 'increase' or 'rise'.", isBot: true, timestamp: Date()),
        Message(text: "Thanks!", isBot: false, timestamp: Date()),
        Message(text: "You're welcome!", isBot: true, timestamp: Date()),
        Message(text: "In what context would I use the word surge?", isBot: false, timestamp: Date()),
        Message(text: "You can use 'surge' to describe a sudden increase in something, like a surge in demand or a surge of emotions.", isBot: true, timestamp: Date()),
        Message(text: "Can you give me an example sentence using the word surge?", isBot: false, timestamp: Date()),
        Message(text: "Sure! Here's an example: 'There was a surge of excitement in the crowd as the band took the stage.'", isBot: true, timestamp: Date()),
        Message(text: "Thanks for the examples!", isBot: false, timestamp: Date()),
        Message(text: "You're welcome! If you have any more questions, feel free to ask.", isBot: true, timestamp: Date())
    ]
    ContentView(messages: previewMessages)
}
