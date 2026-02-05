//
//  StadiumInfoView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/25/25.
//
import SwiftUI

struct StadiumInfoView: View {
    var body: some View {
        ZStack {
            // ✅ FIFA palette gradient background
            LinearGradient(
                colors: [
                    Color("FIFA_PrimaryBlue").opacity(0.95),
                    Color("FIFA_Background"),
                    Color("FIFA_Red").opacity(0.85)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            List {
                // STADIUM MAP SECTION ✅ goes to StadiumHubView
                Section(header: Text("Stadium Map")) {
                    NavigationLink {
                        StadiumHubView()
                    } label: {
                        Text("View Stadium Map")
                    }
                }

                // AMENITIES SECTION
                Section(header: Text("General Amenities")) {
                    NavigationLink {
                        AmenitiesView()
                    } label: {
                        Text("Bathrooms, Food, Parking, Water, Medical")
                    }
                }

                // COACH FOCUS
                Section(header: Text("For Coaches – Training Room & Hydration")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Training Room Location")
                            .font(.headline)
                        Text("""
• Training room is located near the home tunnel on the lower level.
• Follow signs for “Medical / Training Room”.
• Only credentialed staff and players are allowed inside.
""")
                        .font(.subheadline)
                        .foregroundColor(Color("FIFA_TextSecondary"))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Water & Hydration Stations")
                            .font(.headline)
                        Text("""
• Refill stations are located behind each bench and along the main concourse.
• Team coolers must stay in the technical area.
• For extra ice or supplies, contact the on-field training staff.
""")
                        .font(.subheadline)
                        .foregroundColor(Color("FIFA_TextSecondary"))
                    }
                }

                // EMERGENCY & HOSPITAL
                Section(header: Text("Emergency Protocol – Player Injury")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("On-Field Emergency Steps")
                            .font(.headline)
                        Text("""
1. Signal immediately to the 4th official and referee.
2. Medical staff enters the field only when signaled by the referee.
3. Clear non-essential staff and players from the area.
4. Follow FIFA concussion and cervical spine guidelines.
5. If transport is needed, use the designated tunnel or ambulance entrance.
""")
                        .font(.subheadline)
                        .foregroundColor(Color("FIFA_TextSecondary"))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Nearest Hospital")
                            .font(.headline)
                        Text("""
• Primary Receiving Hospital: [Set stadium-specific hospital here]
• Distance: ~[X] minutes by ambulance from the stadium.
• On-site EMS coordinates route and transport.
""")
                        .font(.subheadline)
                        .foregroundColor(Color("FIFA_TextSecondary"))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Who Makes the Call?")
                            .font(.headline)
                        Text("""
• The lead team physician, with venue medical and EMS, decides if a player is transported.
• Coaches focus on the team while medical staff lead the response.
""")
                        .font(.subheadline)
                        .foregroundColor(Color("FIFA_TextSecondary"))
                    }
                }

                // GAME DAY FLOW
                Section(header: Text("Game Day Flow")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Arrival & Check-In")
                            .font(.headline)
                        Text("""
• Use assigned team bus/transport routes.
• Follow signage and staff to the team entrance.
• Have credentials visible at all checkpoints.
""")
                        .font(.subheadline)
                        .foregroundColor(Color("FIFA_TextSecondary"))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Field & Bench Area")
                            .font(.headline)
                        Text("""
• Only credentialed staff and players allowed in technical area.
• Stay inside your technical area except for brief coaching instructions.
• Follow 4th official instructions at all times.
""")
                        .font(.subheadline)
                        .foregroundColor(Color("FIFA_TextSecondary"))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Post-Game Timing")
                            .font(.headline)
                        Text("""
• Teams have a limited window on the field after full-time (set by the host venue).
• Clear players and staff from the field within the posted time to avoid penalties.
• Exact timing is listed in the Admin Game Updates screen.
""")
                        .font(.subheadline)
                        .foregroundColor(Color("FIFA_TextSecondary"))
                    }
                }

                // EMERGENCY / CONTACT INFO
                Section(header: Text("Emergency & Contacts")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Medical & First Aid")
                            .font(.headline)
                        Text("""
• On-site medical team is located near the main tunnel.
• AED and emergency bags at designated first aid stations.
• For serious incidents, alert the 4th official immediately.
""")
                        .font(.subheadline)
                        .foregroundColor(Color("FIFA_TextSecondary"))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Who to Contact")
                            .font(.headline)
                        Text("""
If the AI avatar or app does not answer your question, contact venue operations
using the contact listed in the Admin Game Updates screen.
""")
                        .font(.subheadline)
                        .foregroundColor(Color("FIFA_TextSecondary"))
                    }
                }
            }
            .scrollContentBackground(.hidden) // ✅ show gradient behind list
        }
        .navigationTitle("Stadium Info")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        StadiumInfoView()
    }
    .previewDevice("iPhone 16 Pro")
}
