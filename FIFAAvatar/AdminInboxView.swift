//
//  AdminInboxView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 12/4/25.
import SwiftUI

struct AdminInboxView: View {

    @EnvironmentObject var store: CoachAdminMessageStore

    var body: some View {
        List(store.conversations) { convo in
            NavigationLink {
                AdminConversationView(conversationID: convo.id)   // ✅ FIXED
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(convo.coachName)
                        .font(.headline)

                    if let last = convo.messages.last {
                        Text(last.text)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    } else {
                        Text("No messages yet")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("Admin Inbox")
    }
}

#Preview {
    let store = CoachAdminMessageStore()
    let convoID = store.createConversationIfNeeded(coachName: "Coach Alvarez")
    store.sendMessage("What time is warm-up?", from: .coach, in: convoID)

    return NavigationStack {
        AdminInboxView()
    }
    .environmentObject(store)
}
