//
//  ContentView.swift
//  SampleChatApp
//
//  Created by Omar Abu Sharar on 8/28/26.
//

// Main Interface

import SwiftUI
import SwiftData
import FoundationModels

fileprivate let SESSION_PROMPT: String =
        """
        You are a friendly and helpful chat assistant. 
        Respond in a conversational tone. 
        Be concise but thorough. 
        """

fileprivate let TITLE_PROMPT: String =
        """
        Generate a title in three words or less that summarizes the user's input. 
        Do not include anything other than the title. 
        Do not include any punctuation.
        """

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    
    @State private var input: String = ""
    
    @State private var conversation: Conversation? = nil
    var sortedMessages: [Message] {
        conversation?.messages.sorted(by: { $0.timestamp < $1.timestamp }) ?? []
    }
    
    @State private var processInput: Bool = false
    @State private var liveResponse: String = ""
    @State private var showHistory: Bool = false
    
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
                    ForEach(sortedMessages) { message in
                        MessageBubble(text: message.text, isBot: message.isBot)
                    }
                    if session.isResponding {
                        MessageBubble(text: liveResponse, isBot: true)
                    }
                }
                .padding(.horizontal)
            }
            .contentMargins(.bottom, 20)
            .defaultScrollAnchor(.bottom)
            .defaultScrollAnchor(.top, for: .alignment)
            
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
                            let userInput = input  // due to async, race conditions happen, input could get wiped before processing
                            processMessage(userInput: userInput)
                            input = ""
                        })
                        .buttonStyle(.glassProminent)
                        .buttonBorderShape(.circle)
                        .disabled(input.isEmpty)
                    }
                }
                .padding()
                
            })
            .navigationTitle(conversation?.title ?? "New Conversation")
            .sheet(isPresented: $showHistory, content: {
                HistoryView(currentConversation: $conversation)
            })
            .toolbar {
                ToolbarItem(placement: .navigation, content: {
                    Button(action: {
                       showHistory = true
                    }, label: {
                        Label("History", systemImage: "clock.arrow.circlepath")
                    })
                })
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Clear Session", systemImage: "bubble.and.pencil", action: {
                       clearSession()
                    })
                }
            }
           
        }
    }
    
    func createNewConversation(userInput: String) async {
        let title_session = LanguageModelSession(instructions: TITLE_PROMPT)
        
        var title: String = "New Conversation"
        
        // try to generate a title
        do {
            title = try await title_session.respond(to: Prompt("User: \(userInput)")).content
        } catch {
            print("Error generating conversation title: \(error)")
            // if we cant generate a title summarizing the conversaation
            if !userInput.isEmpty {
                title = userInput
            }
        }
        
        // add to database
        let newConversation = Conversation(title: title, messages: [])
        conversation = newConversation
        modelContext.insert(newConversation)
    }
    
    func clearSession() {
        conversation = nil
        session = LanguageModelSession(instructions: SESSION_PROMPT)
        input = ""
    }
    
    func processMessage(userInput: String) {
        Task {
            // create new convo if fresh session
            if conversation == nil {
                await createNewConversation(userInput: userInput)
            }
            
            // add user msg to convo
            addMessageToConversation(text: userInput, isBot: false)
            
            // MARK: - Model Response
            do {
                // Build conversation history so the model has context
                var transcript = ""
                if let conversation {
                    for message in conversation.messages {
                        let role = message.isBot ? "Bot" : "User"
                        transcript += "\(role): \(message.text)\n"
                    }
                }

                let stream = session.streamResponse(to: Prompt(transcript))
                
                // wait for each piece as it comes in and stream the live response
                for try await snapshot in stream {
                    liveResponse = snapshot.content
                }

                // add final result to conversation
                let finalResponse = try await stream.collect().content
                addMessageToConversation(text: finalResponse, isBot: true)
                liveResponse = ""
            } catch {
                // if a sensitive point or error is hit, add a message to let model handle error gracefully
                let errorText = "Error processing message: \(error.localizedDescription)"
                addMessageToConversation(text: errorText, isBot: true)
                
                print("Error processing message: \(error)")
            }
        }
    }
    
    
    // helper function to add a message to convo
    func addMessageToConversation(text: String, isBot: Bool) {
        let message = Message(text: text, isBot: isBot, timestamp: Date())
        message.conversation = conversation // set back-reference
        conversation!.messages.append(message)
    }
}

#Preview {
    ContentView()
}
