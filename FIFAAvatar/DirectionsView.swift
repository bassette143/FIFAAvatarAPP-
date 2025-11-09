//
//  DirectionsView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/4/25.
//

import SwiftUI

struct DirectionsView: View {
    // in real app this would come from API
    let entrances: [Entrance] = [
        Entrance(name: "Gate A", isVip: false, isAccessible: true, crowdLevel: 4),
        Entrance(name: "Gate B (VIP)", isVip: true, isAccessible: true, crowdLevel: 2),
        Entrance(name: "Gate C", isVip: false, isAccessible: false, crowdLevel: 1),
        Entrance(name: "Disabled Entrance D", isVip: false, isAccessible: true, crowdLevel: 3)
    ]
    var body: some View {
        NavigationView {
            VStack(alignment: .leading) {
                Text("Best Entrances Right Now")
                    .font(.headline)
                    .padding(.horizontal)
                
                EntranceSuggestionsView(entrances: entrances)
                
                Spacer()
            }
            .navigationTitle("Directions")
        }
    }
}

#Preview {
    DirectionsView()
}
