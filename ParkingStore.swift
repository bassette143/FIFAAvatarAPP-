//
//  ParkingStore.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 1/12/26.
//

import Foundation

final class ParkingStore: ObservableObject {
    private let key = "saved_parking_spot"

    @Published var savedSpot: String = UserDefaults.standard.string(forKey: "saved_parking_spot") ?? ""

    func save(_ spot: String) {
        let trimmed = spot.trimmingCharacters(in: .whitespacesAndNewlines)
        savedSpot = trimmed
        UserDefaults.standard.set(trimmed, forKey: key)
    }

    func clear() {
        savedSpot = ""
        UserDefaults.standard.removeObject(forKey: key)
    }
}
