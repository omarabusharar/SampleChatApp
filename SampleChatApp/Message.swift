//
//  Message.swift
//  SampleChatApp
//
//  Created by Omar Abu Sharar on 8/28/26.
//

import Foundation

// will be useful later to turn into a model for msg history
struct Message: Identifiable {
    let id: UUID = UUID()
    let text: String
    let isBot: Bool
    let timestamp: Date
}
