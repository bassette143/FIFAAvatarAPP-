//
//  EntranceModel.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/3/25.
//

import Foundation


struct Entrance: Identifiable {
    let id = UUID()
    let name: String
    let isVip: Bool
    let isAccessible: Bool
    let crowdLevel: Int
}
