//
//  StadiumDirectionsHelpers.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 1/12/26.
//

import Foundation

// MARK: - Stadium Catalog (edit to match your stadium)

enum DestinationKind {
    case bathroom
    case food
    case water
    case medical
    case trainingRoom
    case gate
    case seat
}

struct StadiumPOI {
    let kind: DestinationKind
    let keywords: [String]          // words that should match user input
    let destination: StadiumDestination
}

struct StadiumCatalog {
    // ✅ Add/adjust these to match your stadium layout
    static let pois: [StadiumPOI] = [
        // Bathrooms
        StadiumPOI(
            kind: .bathroom,
            keywords: ["bathroom", "restroom", "toilet", "washroom"],
            destination: StadiumDestination(
                name: "Restrooms",
                gate: "Gate A",
                level: 100,
                notes: "Nearest restroom bank on the main concourse near Section 102."
            )
        ),

        // Food examples (add more)
        StadiumPOI(
            kind: .food,
            keywords: ["chicken wings", "wings"],
            destination: StadiumDestination(
                name: "Wing Stand",
                gate: "Gate D",
                level: 100,
                notes: "Look for the Wing Stand near Section 128 on the lower concourse."
            )
        ),
        StadiumPOI(
            kind: .food,
            keywords: ["chicken tenders", "tenders"],
            destination: StadiumDestination(
                name: "Chicken Tenders Stand",
                gate: "Gate D",
                level: 100,
                notes: "Near the Hydration Hub / concessions cluster."
            )
        ),
        StadiumPOI(
            kind: .food,
            keywords: ["pizza"],
            destination: StadiumDestination(
                name: "Pizza Stand",
                gate: "Gate C",
                level: 200,
                notes: "Concourse food court near Section 218."
            )
        ),
        StadiumPOI(
            kind: .food,
            keywords: ["burger", "burgers"],
            destination: StadiumDestination(
                name: "Burger Grill",
                gate: "Gate B",
                level: 300,
                notes: "Upper concourse food court near the Skybox area."
            )
        ),

        // Water
        StadiumPOI(
            kind: .water,
            keywords: ["water", "hydration", "refill", "water fountain"],
            destination: StadiumDestination(
                name: "Hydration Hub",
                gate: "Gate D",
                level: 100,
                notes: "Refill stations and bottled drinks near the tunnel."
            )
        ),

        // Medical / first aid
        StadiumPOI(
            kind: .medical,
            keywords: ["first aid", "medical", "trainer", "ems", "aed"],
            destination: StadiumDestination(
                name: "First Aid / Medical",
                gate: "Gate B",
                level: 100,
                notes: "Medical room near the main tunnel access."
            )
        ),

        // Training room (coach use)
        StadiumPOI(
            kind: .trainingRoom,
            keywords: ["training room", "athletic training", "ice", "tape"],
            destination: StadiumDestination(
                name: "Training Room",
                gate: "Gate B",
                level: 100,
                notes: "Home tunnel side. Credentialed staff only."
            )
        )
    ]

    // Gates (used when user says “take me to Gate C”)
    static func gateDestination(_ gate: String) -> StadiumDestination {
        StadiumDestination(
            name: gate,
            gate: gate,
            level: 100,
            notes: "Follow stadium signage to \(gate)."
        )
    }
}

// MARK: - Parsing “Where am I?”

struct StadiumParsing {

    static func normalizeGate(from text: String) -> String? {
        let s = text.lowercased()

        // direct letters
        if s.contains("gate a") || s.contains("a gate") || s.contains("entrance a") || s.contains("door a") { return "Gate A" }
        if s.contains("gate b") || s.contains("b gate") || s.contains("entrance b") || s.contains("door b") { return "Gate B" }
        if s.contains("gate c") || s.contains("c gate") || s.contains("entrance c") || s.contains("door c") { return "Gate C" }
        if s.contains("gate d") || s.contains("d gate") || s.contains("entrance d") || s.contains("door d") { return "Gate D" }

        // synonyms
        if s.contains("main entrance") || s.contains("main gate") || s.contains("family entrance") || s.contains("family gate") { return "Gate A" }
        if s.contains("vip") || s.contains("suite") || s.contains("club entrance") || s.contains("premium") { return "Gate B" }
        if s.contains("south") || s.contains("south entrance") || s.contains("south gate") { return "Gate C" }
        if s.contains("north") || s.contains("north entrance") || s.contains("north gate") { return "Gate D" }

        return nil
    }

    /// Parses Level from text like "level 200", "200 level", "upper level", etc.
    static func parseLevel(from text: String) -> Int? {
        let s = text.lowercased()

        if s.contains("level 100") || s.contains("100 level") || s.contains("lower level") || s.contains("lower bowl") { return 100 }
        if s.contains("level 200") || s.contains("200 level") || s.contains("middle level") { return 200 }
        if s.contains("level 300") || s.contains("300 level") || s.contains("upper level") || s.contains("upper bowl") { return 300 }

        // quick/loose matches
        if s.contains(" 100") { return 100 }
        if s.contains(" 200") { return 200 }
        if s.contains(" 300") { return 300 }

        return nil
    }

    /// Parses section like "Section 214" or just "214"
    static func parseSection(from text: String) -> String? {
        let s = text.lowercased()

        // "section 214"
        if let range = s.range(of: "section ") {
            let after = s[range.upperBound...]
            let digits = after.prefix { $0.isNumber }
            if !digits.isEmpty { return String(digits) }
        }

        // standalone 3-digit section (basic)
        let digits = s.filter { $0.isNumber }
        if digits.count >= 3 {
            // take first 3 digits as section guess
            return String(digits.prefix(3))
        }

        return nil
    }

    /// Parses row letter like "Row H"
    static func parseRow(from text: String) -> String? {
        let s = text.lowercased()
        if let r = s.range(of: "row ") {
            let after = s[r.upperBound...]
            if let first = after.first, first.isLetter {
                return String(first).uppercased()
            }
        }
        return nil
    }

    /// ✅ BEST: builds a SeatLocation from *any* reasonable input
    static func parseStartingPoint(from text: String) -> SeatLocation? {
        let gate = normalizeGate(from: text)
        let level = parseLevel(from: text) ?? 100
        let section = parseSection(from: text) ?? "CONCOURSE"
        let row = parseRow(from: text) ?? "?"

        // If they gave *something* usable, return it
        if gate != nil || section != "CONCOURSE" || text.lowercased().contains("concourse") {
            return SeatLocation(
                section: section,
                row: row,
                level: level,
                gate: gate ?? "Gate B" // default side if unknown
            )
        }

        return nil
    }

    // MARK: - Destination parsing

    static func parseDestination(from text: String) -> StadiumDestination? {
        let lower = text.lowercased()

        // direct “Gate X”
        if let g = normalizeGate(from: lower) {
            return StadiumCatalog.gateDestination(g)
        }

        // match POIs by keywords
        for poi in StadiumCatalog.pois {
            if poi.keywords.contains(where: { lower.contains($0) }) {
                return poi.destination
            }
        }

        // generic fallback: if user says “food”
        if lower.contains("food") || lower.contains("eat") || lower.contains("concessions") {
            return StadiumDestination(name: "Concessions", gate: "Gate B", level: 200, notes: "Main concessions clusters are on the concourse.")
        }

        return nil
    }
}
