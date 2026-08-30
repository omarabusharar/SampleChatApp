//
//  HistoryView.swift
//  SampleChatApp
//
//  Created by Omar Abu Sharar on 8/28/26.
//

import SwiftUI
import SwiftData

struct HistoryView: View {
    // this is an enviroment variable
    // we can use this to dismiss the view when we are done with it
    @Environment(\.dismiss) var dismiss
    // modelContext is where you access SwiftData-related operations
    @Environment(\.modelContext) var modelContext
    
    @Query var conversations: [Conversation]
    @Binding var currentConversation: Conversation?
    
    // query doesnt return the conversations in any particular order, so we need to sort them by timestamp
    var sortedConversations: [Conversation] {
        conversations.sorted(by: { $0.timestamp > $1.timestamp })
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(sortedConversations) { conversation in
                    Button(action: {
                        currentConversation = conversation
                        dismiss()
                    }, label: {
                        HistoryConversationCell(conversation: conversation)
                    })
                    .tint(.primary)
                }
                // adds swipe action for deletion
                .onDelete(perform: { indexSet in
                    for index in indexSet {
                        let conversation = sortedConversations[index]
                        modelContext.delete(conversation)
                    }
                    do {
                        try modelContext.save()
                    } catch {
                        print("Error saving deletion: \(error)")
                    }
                })
            } .navigationTitle("Chat History")
                .toolbar {
                    ToolbarItem(placement: .navigation, content: {
                        Button(role: .close, action: {
                            dismiss()
                        })
                    })
                    // triggers edit mode for delete
                    ToolbarItem(placement: .primaryAction, content: {
                        EditButton()
                    })
                }
        }
    }
}

struct HistoryConversationCell: View {
    var conversation: Conversation
    var body: some View {
        HStack {
            Text(conversation.title)
            Spacer()
            Text(conversation.timestamp.formatted(date: .numeric, time: .shortened))
                .foregroundStyle(.secondary)
        }
    }
}


#Preview {
    HistoryView(currentConversation: .constant(nil))
}
