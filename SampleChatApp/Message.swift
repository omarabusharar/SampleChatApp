//
//  Message.swift
//  SampleChatApp
//
//  Created by Omar Abu Sharar on 8/28/26.
//

import Foundation
import SwiftData

@Model
class Message: Identifiable {
    var id: UUID = UUID()
    var text: String
    var isBot: Bool
    var timestamp: Date
    var conversation: Conversation?
    
    init(id: UUID = UUID(), text: String, isBot: Bool, timestamp: Date, conversation: Conversation? = nil) {
        self.id = id
        self.text = text
        self.isBot = isBot
        self.timestamp = timestamp
        self.conversation = conversation
    }
}
