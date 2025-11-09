//
//  EntranceSuggestionsView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/3/25.
//

import SwiftUI

struct EntranceSuggestionsView: View {

    let entrances: [Entrance]
    
    var bestEntrances: [Entrance] {
        entrances
            .filter { $0.crowdLevel <= 3 }
            .sorted { $0.crowdLevel < $1.crowdLevel}
    }
    
    var body: some View {
        List(bestEntrances) { entrance in
            VStack {
                Text(entrance.name)
                    .font(.headline)
                
                HStack {
                    if entrance.isVip {
                        Label("VIP", systemImage: "star.fill")
                            .font(.caption)
                    }
                    if entrance.isAccessible {
                        Label("Accessible", systemImage: "figure.roll")
                            .font(.caption)
                    }
                    Text("Crowd: \(entrance.crowdLevel)/5")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                
            }
            .padding()
        }
    }
}

#Preview {
    EntranceSuggestionsView(entrances: [
        Entrance(name: "Gate A", isVip: false, isAccessible: true, crowdLevel: 2),
        Entrance(name: "Gate B (VIP)", isVip: true, isAccessible: true, crowdLevel: 3),
        Entrance(name: "Gate C", isVip: false, isAccessible: false, crowdLevel: 1)
    ])
}
