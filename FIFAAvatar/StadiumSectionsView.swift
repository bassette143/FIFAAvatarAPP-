//
//  StadiumsSectionsView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 12/4/25.
//

import SwiftUI

struct StadiumSectionsView: View {
    var body: some View {
        ZStack {
            // ⭐ FIFA GRADIENT BACKGROUND
            LinearGradient(
                colors: [Color.red, Color.white, Color.blue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Slight dark overlay for readability
            Color.black.opacity(0.35)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Sections & Levels")
                        .font(.title.bold())
                        .foregroundColor(.white)

                    sectionCard(
                        title: "100 Level – Lower Bowl",
                        text: """
Closest to the field. Use the ground-level concourse.

Best for:
• Quick access to benches and tunnels
• Fast route to locker rooms and field
"""
                    )

                    sectionCard(
                        title: "200 Level – Middle Tier",
                        text: """
Second tier above the lower bowl.

Best for:
• Balanced views of the full pitch
• Easy access via ramps / escalators one level up
"""
                    )

                    sectionCard(
                        title: "300 Level – Upper Bowl",
                        text: """
Highest viewing level in the bowl.

Best for:
• Wide-angle view of the full stadium
• Allow extra time to reach seats before kickoff
"""
                    )

                    sectionCard(
                        title: "Finding Your Route",
                        text: """
Tell the avatar or app:
“Section 214, Gate B, 200 level”

You’ll get step-by-step directions from:
• Your gate → correct level
• Level concourse → your section
"""
                    )

                    Text("Tip: If you have mobility needs, choose accessible routes and elevators near your gate. Ask the avatar, “Accessible route to Section ___.”")
                        .font(.footnote)
                        .foregroundColor(.white.opacity(0.9))
                        .padding(.top, 4)

                    Spacer(minLength: 16)
                }
                .padding()
            }
        }
        .navigationTitle("Sections & Levels")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Reusable Card

    private func sectionCard(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)

            Text(text)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(radius: 3, y: 2)
    }
}

#Preview {
    NavigationStack {
        StadiumSectionsView()
    }
}
