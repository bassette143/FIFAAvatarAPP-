//
//  ContentView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/3/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack {
            GradientBackgroundView()
            VStack {
                Text("Welcome to FIFA Avatar Assistant")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
        }
        TabView {
            AvatarAssistantView()
                .tabItem {
                    Label("Avatar", systemImage: "person.circle")
                }
            DirectionsView()
                .tabItem {
                    Label("Directions", systemImage: "map")
                }
            AmenitiesView()
                .tabItem {
                    Label("Amenities", systemImage: "list.bullet")
                }
        }
    }
}

#Preview {
    ContentView()
}
