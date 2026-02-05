//
//  ReactionPopup.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 12/4/25.
//

import SwiftUI

struct ReactionPopup: View {
    let onPick: (String) -> Void
    private let emojis = ["👍", "❤️", "😂", "⚽️", "❗️"]

    var body: some View {
        HStack(spacing: 10) {
            ForEach(emojis, id: \.self) { e in
                Button(e) { onPick(e) }
                    .font(.title3)
            }
        }
        .padding(10)
        .background(Color.white.opacity(0.95))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(radius: 4)
    }
}
