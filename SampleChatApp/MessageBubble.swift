//
//  MessageBubble.swift
//  SampleChatApp
//
//  Created by Omar Abu Sharar on 8/28/26.
//

import SwiftUI

struct MessageBubble: View {
    var text: String
    
    // with one exposed variable, have other attributes set
    var isBot: Bool = false
    
    var foregroundColor: Color {
        return isBot ? .black : .white
    }
    var tintColor: Color {
        return isBot ? .yellow : .blue
    }
    
    var alignment: Alignment {
        return isBot ? .leading : .trailing
    }
    
    var body: some View {
        // use .init to have markdown support -> useful for the bot
        Text(.init(text))
            .foregroundStyle(foregroundColor)
            .padding(10)
            .glassEffect(.regular.tint(tintColor), in: .rect(cornerRadius: 26))
            .frame(maxWidth: .infinity, alignment: alignment)
    }
}

#Preview {
    MessageBubble(text: "Sample Message Bubble")
    MessageBubble(text: "Sample Robot Bubble", isBot: true)
}
