//
//  StadiumParsing.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 1/13/26.
//

import Foundation

enum StadiumParsingV2 {

    // MARK: - Gate aliases (flexible input)
    private static let gateAliases: [(keys: [String], gate: String)] = [
        (["gate a", "a gate", "main gate", "main entrance", "family entrance", "family gate"], "Gate A"),
        (["gate b", "b gate", "vip", "vip gate", "vip entrance", "premium", "accessible"], "Gate B"),
        (["gate c", "c gate", "south", "south gate", "south entrance"], "Gate C"),
        (["gate d", "d gate", "north", "north gate", "north entrance"], "Gate D")
    ]

    // MARK: - Public parse: starting point
    static func parseStartingPoint(from text: String) -> SeatLocation? {
        let lower = normalize(text)

        let gate = parseGate(lower) ?? ""
        let level = parseLevel(lower) ?? 0
        let section = parseSection(lower) ?? ""
        let row = parseRow(lower) ?? ""

        // Require at least ONE useful anchor so we can route:
        // gate OR (level + section) OR section alone
        let hasAnchor = !gate.isEmpty || !section.isEmpty || level != 0
        guard hasAnchor else { return nil }

        // Default reasonable fallbacks
        let finalGate = gate.isEmpty ? "Gate A" : gate
        let finalLevel = level == 0 ? 100 : level
        let finalSection = section.isEmpty ? "Main Concourse" : section
        let finalRow = row.isEmpty ? "-" : row

        return SeatLocation(section: finalSection, row: finalRow, level: finalLevel, gate: finalGate)
    }

    // MARK: - Public parse: destination
    static func parseDestination(from text: String, start: SeatLocation?) -> StadiumDestination? {
        let lower = normalize(text)

        // 1) Seat / section requests
        if lower.contains("seat") || lower.contains("section") {
            let section = parseSection(lower) ?? start?.section ?? "your section"
            let row = parseRow(lower) ?? start?.row ?? "-"
            let level = parseLevel(lower) ?? start?.level ?? 100
            let gate = parseGate(lower) ?? start?.gate ?? "Gate A"
            return StadiumDestination(
                name: "Section \(section) Row \(row)",
                gate: gate,
                level: level,
                notes: "Follow section signage and row markers."
            )
        }

        // 2) Bathrooms / restrooms → route to nearest on same side if possible
        if lower.contains("bathroom") || lower.contains("restroom") || lower.contains("toilet") {
            let gate = parseGate(lower) ?? start?.gate ?? "Gate A"
            let level = parseLevel(lower) ?? start?.level ?? 100
            return StadiumDestination(
                name: "Nearest Restroom",
                gate: gate,
                level: level,
                notes: "Look for Restrooms signs on the concourse."
            )
        }

        // 3) First aid / medical
        if lower.contains("first aid") || lower.contains("medical") || lower.contains("trainer") {
            let gate = parseGate(lower) ?? start?.gate ?? "Gate B"
            let level = parseLevel(lower) ?? 100
            return StadiumDestination(
                name: "First Aid / Medical",
                gate: gate,
                level: level,
                notes: "Ask stadium staff if you need immediate help."
            )
        }

        // 4) Water
        if lower.contains("water") || lower.contains("hydration") || lower.contains("refill") {
            let gate = parseGate(lower) ?? start?.gate ?? "Gate D"
            let level = parseLevel(lower) ?? 100
            return StadiumDestination(
                name: "Hydration / Water Station",
                gate: gate,
                level: level,
                notes: "Check refill stations on the concourse."
            )
        }

        // 5) Food mapping (incl. chicken wings)
        let food = foodDestination(lower: lower, start: start)
        if let food { return food }

        // 6) Gates themselves
        if lower.contains("gate") || lower.contains("entrance") || lower.contains("main entrance") || lower.contains("vip") {
            let gate = parseGate(lower) ?? "Gate A"
            let level = parseLevel(lower) ?? 100
            return StadiumDestination(
                name: gate,
                gate: gate,
                level: level,
                notes: "Follow stadium signage for \(gate)."
            )
        }

        return nil
    }

    // MARK: - Food keywords → destination
    private static func foodDestination(lower: String, start: SeatLocation?) -> StadiumDestination? {
        // Chicken wings / tenders (you asked for this)
        if lower.contains("chicken wing") || lower.contains("wings") {
            return StadiumDestination(
                name: "Chicken Wings Stand",
                gate: parseGate(lower) ?? start?.gate ?? "Gate D",
                level: parseLevel(lower) ?? start?.level ?? 100,
                notes: "Ask for the nearest “Wings” vendor on the concourse."
            )
        }

        if lower.contains("tenders") || lower.contains("chicken tenders") {
            return StadiumDestination(
                name: "Chicken Tenders Stand",
                gate: parseGate(lower) ?? start?.gate ?? "Gate D",
                level: parseLevel(lower) ?? start?.level ?? 100,
                notes: "Often near the main lower concourse food area."
            )
        }

        if lower.contains("pizza") {
            return StadiumDestination(
                name: "Pizza Stand",
                gate: parseGate(lower) ?? start?.gate ?? "Gate C",
                level: parseLevel(lower) ?? start?.level ?? 200,
                notes: "Look for pizza signage near the food court."
            )
        }

        if lower.contains("burger") || lower.contains("burgers") {
            return StadiumDestination(
                name: "Burger Stand",
                gate: parseGate(lower) ?? start?.gate ?? "Gate B",
                level: parseLevel(lower) ?? start?.level ?? 200,
                notes: "Look for burgers/fries near main concessions."
            )
        }

        if lower.contains("sushi") {
            return StadiumDestination(
                name: "Sushi Stand",
                gate: parseGate(lower) ?? start?.gate ?? "Gate B",
                level: parseLevel(lower) ?? start?.level ?? 200,
                notes: "Usually in a grab-and-go concourse area."
            )
        }

        if lower.contains("food") || lower.contains("eat") || lower.contains("concession") {
            return StadiumDestination(
                name: "Nearest Food Court",
                gate: parseGate(lower) ?? start?.gate ?? "Gate A",
                level: parseLevel(lower) ?? start?.level ?? 200,
                notes: "Follow Concessions signs on the concourse."
            )
        }

        return nil
    }

    // MARK: - Parsers
    private static func parseGate(_ lower: String) -> String? {
        for alias in gateAliases {
            if alias.keys.contains(where: { lower.contains($0) }) {
                return alias.gate
            }
        }
        return nil
    }

    private static func parseLevel(_ lower: String) -> Int? {
        // numeric levels
        if lower.contains("300") || lower.contains("level 3") || lower.contains("upper") { return 300 }
        if lower.contains("200") || lower.contains("level 2") || lower.contains("middle") { return 200 }
        if lower.contains("100") || lower.contains("level 1") || lower.contains("lower") { return 100 }
        return nil
    }

    private static func parseSection(_ lower: String) -> String? {
        // “section 214”
        if let match = firstRegexMatch(pattern: #"section\s*([0-9]{1,4})"#, in: lower) {
            return match
        }
        // sometimes user just types "214" (optional)
        if let match = firstRegexMatch(pattern: #"\b([0-9]{3})\b"#, in: lower) {
            return match
        }
        return nil
    }

    private static func parseRow(_ lower: String) -> String? {
        // “row h” or “row 12”
        if let match = firstRegexMatch(pattern: #"row\s*([a-z0-9]{1,3})"#, in: lower) {
            return match.uppercased()
        }
        return nil
    }

    private static func normalize(_ text: String) -> String {
        text.lowercased()
            .replacingOccurrences(of: "–", with: "-")
            .replacingOccurrences(of: "—", with: "-")
    }

    private static func firstRegexMatch(pattern: String, in text: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { return nil }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        guard let m = regex.firstMatch(in: text, options: [], range: range),
              m.numberOfRanges >= 2,
              let r = Range(m.range(at: 1), in: text) else { return nil }
        return String(text[r])
    }
}
