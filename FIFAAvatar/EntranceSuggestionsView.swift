//
//  EntranceSuggestionsView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/3/25.
//
import SwiftUI

struct EntranceSuggestionsView: View {

    let entrances: [Entrance]

    @State private var selectedEntrance: Entrance? = nil
    @State private var showRoute: Bool = false

    // MARK: - Distance calculator (simple stadium geometry)
    private func estimatedDistance(to entrance: Entrance) -> Int {
        var distance = 80 + (entrance.crowdLevel * 15)
        if entrance.isVip { distance -= 20 }
        if entrance.isAccessible { distance += 15 }
        return max(40, min(distance, 220))
    }

    // MARK: - Filter best entrances
    private var bestEntrances: [Entrance] {
        entrances
            .filter { $0.crowdLevel <= 3 }
            .sorted { $0.crowdLevel < $1.crowdLevel }
    }

    private func crowdColor(_ level: Int) -> Color {
        switch level {
        case 1: return .green
        case 2: return .yellow
        default: return .orange
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [.red, .white, .blue],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(alignment: .leading, spacing: 12) {

                    Text("Best Entrances Right Now")
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal)

                    ScrollView {
                        VStack(spacing: 18) {
                            ForEach(bestEntrances) { entrance in
                                EntranceCardView(
                                    entrance: entrance,
                                    crowdColor: crowdColor(entrance.crowdLevel),
                                    distanceMeters: estimatedDistance(to: entrance),
                                    onShowRoute: {
                                        selectedEntrance = entrance
                                        showRoute = true
                                    }
                                )
                            }
                        }
                        .padding(.vertical, 12)
                    }

                    Spacer()
                }
            }
            // ✅ Better than hidden NavigationLink (avoids compiler headaches)
            .navigationDestination(isPresented: $showRoute) {
                RouteAnimationView(entrance: selectedEntrance)
            }
        }
    }
}

// MARK: - Extracted row view (fixes “type-check in reasonable time”)
private struct EntranceCardView: View {
    let entrance: Entrance
    let crowdColor: Color
    let distanceMeters: Int
    let onShowRoute: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            Text(entrance.name)
                .font(.title3.bold())
                .foregroundColor(.white)

            HStack(spacing: 12) {

                if entrance.isVip {
                    Label("VIP", systemImage: "star.fill")
                        .font(.caption.bold())
                        .padding(6)
                        .background(Color.yellow.opacity(0.9))
                        .foregroundColor(.black)
                        .clipShape(Capsule())
                }

                if entrance.isAccessible {
                    Label("Accessible", systemImage: "figure.roll")
                        .font(.caption.bold())
                        .padding(6)
                        .background(Color.blue.opacity(0.9))
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                }

                Label("Crowd: \(entrance.crowdLevel)/5", systemImage: "person.3.sequence")
                    .font(.caption)
                    .foregroundColor(crowdColor)
            }

            HStack {
                Image(systemName: "figure.walk")
                Text("Approx. Distance: \(distanceMeters) meters")
            }
            .font(.subheadline)
            .foregroundColor(.white.opacity(0.9))

            Button(action: onShowRoute) {
                HStack {
                    Image(systemName: "arrow.triangle.turn.up.right.circle.fill")
                    Text("Show Me How to Get There").fontWeight(.bold)
                    Spacer()
                }
                .padding()
                .background(Color.white.opacity(0.9))
                .foregroundColor(.blue)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.black.opacity(0.35))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
        )
        .padding(.horizontal)
    }
}

// MARK: - If you already have RouteAnimationView elsewhere, DELETE this placeholder.
struct RouteAnimationView: View {
    let entrance: Entrance?

    var body: some View {
        ZStack {
            LinearGradient(colors: [.red, .white, .blue],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
            .ignoresSafeArea()

            VStack(spacing: 16) {
                Text("Route")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)

                Text("Routing to: \(entrance?.name ?? "Selected Gate")")
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.9))

                Text("Replace this with your animated route path.")
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                Spacer()
            }
            .padding(.top, 40)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    EntranceSuggestionsView(entrances: [
        Entrance(name: "Gate A", isVip: false, isAccessible: true, crowdLevel: 2),
        Entrance(name: "Gate B (VIP)", isVip: true, isAccessible: true, crowdLevel: 3),
        Entrance(name: "Gate C", isVip: false, isAccessible: false, crowdLevel: 1)
    ])
}
