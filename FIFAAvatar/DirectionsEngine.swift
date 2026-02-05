//
//  DirectionsEngine.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/25/25.
//

import Foundation

// MARK: - Models used by the engine

/// Where the fan (or coach) is currently sitting.
struct SeatLocation {
    let section: String    // e.g. "214"
    let row: String        // e.g. "H"
    let level: Int         // e.g. 100, 200, 300
    let gate: String       // e.g. "Gate B"
}

/// A destination inside or around the stadium.
struct StadiumDestination {
    let name: String       // e.g. "Hydration Hub", "Training Room", "Gate B – VIP"
    let gate: String       // nearest gate/side, e.g. "Gate B"
    let level: Int         // 100, 200, 300
    let notes: String      // e.g. "Near south endzone by tunnel."
}

// MARK: - Step model (for arrows + UI)

enum Maneuver: String, Codable {
    case start
    case straight
    case left
    case right
    case levelChange
    case arrive
}

struct DirectionStep: Identifiable, Codable, Equatable {
    let id = UUID()
    var maneuver: Maneuver
    var instruction: String
}

// MARK: - Directions Engine

struct DirectionsEngine {

    /// ✅ NEW: Builds step-by-step directions as data (best for arrow UI)
    static func directionsSteps(from seat: SeatLocation, to destination: StadiumDestination) -> [DirectionStep] {
        var steps: [DirectionStep] = []

        // 1. From seat to concourse
        steps.append(.init(
            maneuver: .start,
            instruction: "From your seat in section \(seat.section), row \(seat.row), walk up to the main concourse on Level \(seat.level)."
        ))

        // 2. Move toward correct gate (we’ll call it “straight” for now)
        if seat.gate == destination.gate {
            steps.append(.init(
                maneuver: .straight,
                instruction: "Stay near \(seat.gate). You are already on the correct side of the stadium."
            ))
        } else {
            steps.append(.init(
                maneuver: .straight,
                instruction: "On the concourse, follow the signs around the stadium from \(seat.gate) toward \(destination.gate)."
            ))
        }

        // 3. Level change if needed
        if seat.level != destination.level {
            steps.append(.init(
                maneuver: .levelChange,
                instruction: "Use the nearest elevator, escalator, or stairs to go to Level \(destination.level)."
            ))
        }

        // 4. Final approach
        steps.append(.init(
            maneuver: .arrive,
            instruction: "Near \(destination.gate) on Level \(destination.level), look for \(destination.name). \(destination.notes)"
        ))

        return steps
    }

    /// ✅ KEEP: Your old string version (so nothing else breaks)
    static func directions(from seat: SeatLocation, to destination: StadiumDestination) -> String {
        let steps = directionsSteps(from: seat, to: destination)
        return steps.enumerated()
            .map { idx, step in "\(idx + 1). \(step.instruction)" }
            .joined(separator: "\n\n")
    }
}
