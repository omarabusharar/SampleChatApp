//
//  ContentView.swift
//  SampleChatApp
//
//  Created by Omar Abu Sharar on 8/28/26.
//

// Main Interface

import SwiftUI
import FoundationModels

fileprivate let SESSION_PROMPT: String =
        """
        You are a friendly and helpful chat assistant. 
        Respond in a conversational tone. 
        Be concise but thorough. 
        """

struct ContentView: View {
    @State private var input: String = ""
   
    @State var messages: [Message] = []
    
    @State private var processInput: Bool = false
    @State private var liveResponse: String = ""
    // initialize AI, by default if you have no instructions
    // it acts like a text summarizer and confused if asked a
    // question such as "What is a synonym for surge?"
    @State private var session: LanguageModelSession = LanguageModelSession(instructions: SESSION_PROMPT)
    var body: some View {
        NavigationStack {
            ScrollView {
                // Lazy means content is only loaded when it appears on screen
                // useful for long lists or lists with detailed content, e.g. if you add math equations into the mix and embed Latex
                LazyVStack(spacing: 15) {
                    ForEach(messages) { message in
                        MessageBubble(text: message.text, isBot: message.isBot)
                    }
                    if session.isResponding {
                        MessageBubble(text: liveResponse, isBot: true)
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
                    if session.isResponding {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .padding(5)
                            .glassEffect()
                    } else {
                        Button("Send", systemImage: "arrow.up", action: {
                            
                            messages.append(Message(text: input, isBot: false, timestamp: Date()))
                            processMessage()
                            input = ""
                        })
                        .buttonStyle(.glassProminent)
                        .buttonBorderShape(.circle)
                        .disabled(input.isEmpty)
                    }
                }
                .padding()
                
            })
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Clear", systemImage: "bubble.and.pencil", action: {
                       clearSession()
                    })
                }
            }


            
            
          
        }
    }
    func clearSession() {
        messages.removeAll()
        session = LanguageModelSession(instructions: SESSION_PROMPT)
        input = ""
    }
    
    func processMessage() {
        Task {
            do {
                // Build conversation history so the model has context
                var conversation = ""
                for message in messages {
                    let role = message.isBot ? "Bot" : "User"
                    conversation += "\(role): \(message.text)\n"
                }
                conversation += "User: \(input)"

                let stream = session.streamResponse(to: Prompt(conversation))

                // wait for each piece as it comes in and stream the live response
                for try await snapshot in stream {
                    liveResponse = snapshot.content
                }

                // add final result to conversation
                let finalResponse = try await stream.collect().content
                messages.append(Message(text: finalResponse, isBot: true, timestamp: Date()))
                liveResponse = ""
            } catch {
                // if it hits a sensitive point, the model will throw an error and we can handle it gracefully
                let errorMessage = Message(text: "Error processing message: \(error.localizedDescription)", isBot: true, timestamp: Date())
                messages.append(errorMessage)
                print("Error processing message: \(error)")
            }
        }
    }
}

#Preview {
    ContentView()
}

#Preview("Sample Messages") {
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
