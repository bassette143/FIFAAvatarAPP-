//
//  AvatarMessage.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/25/25.
//

import Foundation

struct AvatarMessage: Identifiable, Equatable {
    let id = UUID()
    let isUser: Bool
    let text: String
}
