//
//  Conversation.swift
//  SampleChatApp
//
//  Created by Omar Abu Sharar on 8/28/26.
//

import Foundation
import SwiftData

@Model
class Conversation: Identifiable {
    var id: UUID
    var title: String
    var messages: [Message]
    
    var timestamp: Date {
        // messages are inserted in chronological order, so the last message should be the most recent one
        return messages.last?.timestamp ?? .now
    }
    
    init(id: UUID = UUID(), title: String, messages: [Message] = []) {
        self.id = id
        self.title = title
        self.messages = messages
    }
}
