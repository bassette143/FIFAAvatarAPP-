//
//  FoodVendorsMapView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/25/25.
//


import SwiftUI

// MARK: - Food Categories

private enum FoodCategory {
    case burgers
    case pizza
    case sushi
    case chicken
    case alcohol
    case snacks
    case sweets
    case drinks
}

// MARK: - Vendor model

private struct VendorPin: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let category: String            // text for user
    let categoryType: FoodCategory  // for icon/color
    let gate: String
    let section: String
    let level: Int                  // 100, 200, 300
    let notes: String
}

// MARK: - MAIN VIEW

struct FoodVendorsMapView: View {

    // Vendor coming from list (optional) – we’ll auto-expand that level if present
    let focusedVendorName: String?

    // Which level is currently expanded
    @State private var expandedLevel: Int? = 100

    private let levels: [Int] = [100, 200, 300]

    // MARK: - All vendors

    private let vendors: [VendorPin] = [
        // 300 LEVEL
        VendorPin(
            name: "Skybox Grill",
            category: "Burgers • Fries • Drinks",
            categoryType: .burgers,
            gate: "Gate B",
            section: "300 Level – Skybox",
            level: 300,
            notes: "Above the Skybox area in the main food court."
        ),
        VendorPin(
            name: "Cloud Nine Bar",
            category: "Beer • Cocktails",
            categoryType: .alcohol,
            gate: "Gate C",
            section: "300 Level – Bar Deck",
            level: 300,
            notes: "Overlooks midfield – alcohol sales only with valid ID."
        ),

        // 200 LEVEL
        VendorPin(
            name: "Corner Dogs",
            category: "Hot Dogs • Snacks",
            categoryType: .snacks,
            gate: "Gate A",
            section: "200 Level – Corner",
            level: 200,
            notes: "Quick snacks on the left side concourse."
        ),
        VendorPin(
            name: "Goal Line Pizza",
            category: "Pizza • Combos",
            categoryType: .pizza,
            gate: "Gate D",
            section: "200 Level – Midfield",
            level: 200,
            notes: "Right side concourse, near mid-field."
        ),
        VendorPin(
            name: "Sushi Box",
            category: "Sushi • Rice Bowls",
            categoryType: .sushi,
            gate: "Gate B",
            section: "200 Level – North Concourse",
            level: 200,
            notes: "Grab-and-go sushi and light bowls."
        ),

        // 100 LEVEL
        VendorPin(
            name: "South End Sweets",
            category: "Ice Cream • Treats",
            categoryType: .sweets,
            gate: "Gate C",
            section: "100 Level – South End",
            level: 100,
            notes: "Behind the south end zone near the lower level."
        ),
        VendorPin(
            name: "Tenders & Fries",
            category: "Chicken Tenders • Fries",
            categoryType: .chicken,
            gate: "Gate A",
            section: "100 Level – Sideline",
            level: 100,
            notes: "Family combo meals and kids’ boxes."
        ),
        VendorPin(
            name: "Hydration Hub",
            category: "Water • Soft Drinks",
            categoryType: .drinks,
            gate: "Gate D",
            section: "100 Level – Near Tunnel",
            level: 100,
            notes: "Refill stations and bottled drinks."
        )
    ]

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ZStack {
                // ⭐ FIFA GRADIENT BACKGROUND (same as other FIFA views)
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
                    VStack(alignment: .leading, spacing: 20) {

                        // HEADER
                        VStack(alignment: .leading, spacing: 6) {
                            Text("WELCOME TO FIFA 2026")
                                .font(.title2.bold())
                                .foregroundColor(.white)

                            Text("Food & Beverage Guide")
                                .font(.largeTitle.weight(.heavy))
                                .foregroundColor(.white)

                            Text("Pick your level, then choose a stand. Large text, high contrast, and icons for quick scanning.")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.9))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.top, 12)

                        // QUICK LEGEND
                        legendRow

                        // LEVEL SECTIONS (BIG, ACCESSIBLE)
                        VStack(spacing: 16) {
                            ForEach(levels, id: \.self) { level in
                                levelSection(level)
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Food & Vendors")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            // Auto-expand the level of the focused vendor if we have one
            if let name = focusedVendorName,
               let match = vendors.first(where: { $0.name == name }) {
                expandedLevel = match.level
            }
        }
    }

    // MARK: - Legend

    private var legendRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                legendItem(iconInfo(for: .burgers), label: "Burgers")
                legendItem(iconInfo(for: .pizza), label: "Pizza")
                legendItem(iconInfo(for: .sushi), label: "Sushi / Bowls")
                legendItem(iconInfo(for: .chicken), label: "Chicken")
                legendItem(iconInfo(for: .sweets), label: "Sweets")
                legendItem(iconInfo(for: .drinks), label: "Drinks")
                legendItem(iconInfo(for: .alcohol), label: "Bar")
            }
            .padding(10)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 18))
        }
    }

    private func legendItem(_ info: (name: String, color: Color), label: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: info.name)
                .font(.headline)
                .foregroundColor(info.color)
            Text(label)
                .font(.caption)
                .foregroundColor(.white)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color.white.opacity(0.12))
        .clipShape(Capsule())
    }

    // MARK: - Level Section

    @ViewBuilder
    private func levelSection(_ level: Int) -> some View {
        let levelVendors = vendors.filter { $0.level == level }

        // If no vendors for this level → just render nothing
        if levelVendors.isEmpty {
            EmptyView()
        } else {
            // Safe title
            let titleText: String = {
                switch level {
                case 300: return "300 – Upper Level"
                case 200: return "200 – Middle Level"
                default:  return "100 – Lower Level"
                }
            }()

            // Bind expansion state
            let isExpanded = Binding<Bool>(
                get: { expandedLevel == level },
                set: { newValue in expandedLevel = newValue ? level : nil }
            )

            DisclosureGroup(isExpanded: isExpanded) {
                VStack(spacing: 12) {
                    ForEach(levelVendors) { vendor in
                        vendorCard(vendor)
                    }
                }
                .padding(.top, 8)
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(titleText)
                            .font(.headline)
                            .foregroundColor(.white)
                        Text("Tap to view all food & drink stands on this level.")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.85))
                    }

                    Spacer()

                    Text("Level \(level)")
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.95))
                        .foregroundColor(.blue)
                        .clipShape(Capsule())
                }
            }
            .accentColor(.white)
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.18), lineWidth: 1)
            )
        }
    }

    // MARK: - Vendor Card

    @ViewBuilder
    private func vendorCard(_ vendor: VendorPin) -> some View {
        let info = iconInfo(for: vendor.categoryType)

        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 12) {

                ZStack {
                    Circle()
                        .fill(info.color.opacity(0.2))
                        .frame(width: 48, height: 48)
                    Image(systemName: info.name)
                        .font(.title2)
                        .foregroundColor(info.color)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(vendor.name)
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text(vendor.category)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }

                Spacer()
            }

            HStack(spacing: 12) {
                Label("Level \(vendor.level)", systemImage: "square.3.layers.3d")
                Label(vendor.gate, systemImage: "door.left.hand.open")
                Label(vendor.section, systemImage: "sportscourt")
            }
            .font(.caption)
            .foregroundColor(.secondary)

            VStack(alignment: .leading, spacing: 4) {
                Text("Directions")
                    .font(.caption.bold())
                    .foregroundColor(.primary)

                Text(directionText(for: vendor))
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(12)
        .background(Color.white.opacity(0.96))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.black.opacity(0.25), radius: 4, x: 0, y: 2)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(vendor.name). \(vendor.category). " +
            "Located at \(vendor.section), near \(vendor.gate) on level \(vendor.level). " +
            directionText(for: vendor)
        )
    }

    // MARK: - Icon & Directions Helpers

    private func iconInfo(for category: FoodCategory) -> (name: String, color: Color) {
        switch category {
        case .burgers:
            return ("fork.knife.circle.fill", .orange)
        case .pizza:
            return ("takeoutbag.and.cup.and.straw.fill", .red)
        case .sushi:
            return ("leaf.fill", .green)
        case .chicken:
            return ("drumstick.fill", .yellow)
        case .alcohol:
            return ("wineglass.fill", .purple)
        case .snacks:
            return ("takeoutbag.and.cup.and.straw.fill", .cyan)
        case .sweets:
            return ("birthday.cake.fill", .pink)
        case .drinks:
            return ("takeoutbag.and.cup.and.straw", .blue)
        }
    }

    private func directionText(for vendor: VendorPin) -> String {
        """
        From the concourse, follow signs to \(vendor.gate) on Level \(vendor.level). \
        Walk toward \(vendor.section). The stand is on the concourse side near that section.
        """
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        FoodVendorsMapView(focusedVendorName: nil)
    }
    .previewDevice("iPhone 16 Pro")
}
