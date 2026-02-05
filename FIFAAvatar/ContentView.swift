//
//  ContentView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/3/25.
//
import SwiftUI

struct ContentView: View {

    @State private var selectedAvatar: String = "playeravatar"
    @State private var showingAvatarPicker = false   // you can use this later if you want a sheet

    var body: some View {
        ZStack {
            // Background gradient behind everything
            GradientBackgroundView()
                .ignoresSafeArea()
           
            VStack {
                // Title at the top
                Text("Welcome to FIFA Avatar Assistant")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.top, 16)
               
                // Tabs
                TabView {
                    // ✅ PASS THE BINDING HERE
                    AvatarPickerView(selectedAvatar: $selectedAvatar)
                        .tabItem {
                            Label("Pick Avatar", systemImage: "person.2.circle")
                        }
                   
                    AvatarAssistantView()
                        .tabItem {
                            Label("Assistant", systemImage: "person.circle")
                        }

                    DirectionsView()
                        .tabItem {
                            Label("Directions", systemImage: "map")
                        }
                   
                    AmenitiesView()
                        .tabItem {
                            Label("Amenities", systemImage: "list.bullet")
                        }
                    
                    //New: Stadium info tab
                    
                    StadiumInfoView()
                        .tabItem {
                            Label("Stadium Info", systemImage: "info.circle")
                        }
                }
            }
        }
    }
}

