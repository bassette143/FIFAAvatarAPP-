//
//  RouteStepsView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 1/12/26.
//
import SwiftUI

struct RouteStepsView: View {
    let title: String
    let steps: [DirectionStep]

    private func icon(for maneuver: Maneuver) -> String {
        switch maneuver {
        case .start: return "location.fill"
        case .straight: return "arrow.up"
        case .left: return "arrow.turn.up.left"
        case .right: return "arrow.turn.up.right"
        case .levelChange: return "arrow.up.and.down"
        case .arrive: return "checkered.flag"
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [.red, .white, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(title)
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)
                        .padding(.top, 18)

                    ForEach(Array(steps.enumerated()), id: \.offset) { idx, step in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: icon(for: step.maneuver))
                                .font(.title2)
                                .foregroundColor(.white)
                                .frame(width: 28)

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Step \(idx + 1)")
                                    .font(.headline)
                                    .foregroundColor(.white.opacity(0.95))

                                Text(step.instruction)
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.9))
                            }

                            Spacer()
                        }
                        .padding()
                        .background(Color.black.opacity(0.35))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    Spacer(minLength: 24)
                }
                .padding(.horizontal)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
