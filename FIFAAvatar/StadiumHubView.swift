//
//  StadiumMapView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 12/4/25.
//
import SwiftUI

struct StadiumHubView: View {

    // Uses your existing Entrance struct
    private let entrances: [Entrance] = [
        Entrance(name: "Gate A – Main",  isVip: false, isAccessible: true,  crowdLevel: 3),
        Entrance(name: "Gate B – VIP",   isVip: true,  isAccessible: true,  crowdLevel: 2),
        Entrance(name: "Gate C – South", isVip: false, isAccessible: true,  crowdLevel: 4),
        Entrance(name: "Gate D – North", isVip: false, isAccessible: false, crowdLevel: 1)
    ]

    // ✅ Interactive state
    @State private var selectedEntrance: Entrance? = nil
    @State private var showEntranceSheet: Bool = false

    // ✅ zoom/pan state
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero

    var body: some View {
        ZStack {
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

            Color.black.opacity(0.25).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {

                    // HEADER
                    VStack(spacing: 6) {
                        Text("FIFA 2026 Stadium Hub")
                            .font(.largeTitle.bold())
                            .foregroundColor(Color("FIFA_Background"))
                            .multilineTextAlignment(.center)

                        Text("Entrances • Sections • Food • Amenities • Emergency Info")
                            .font(.subheadline)
                            .foregroundColor(Color("FIFA_Background").opacity(0.9))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 16)
                    .padding(.horizontal)

                    // ✅ INTERACTIVE MAP (ONE GeometryReader ONLY)
                    ZStack {
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color("FIFA_Card").opacity(0.12))

                        GeometryReader { geo in
                            ZStack {
                                Image("stadium")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geo.size.width, height: geo.size.height)
                                    .clipShape(RoundedRectangle(cornerRadius: 18))

                                // ✅ Gate pins (normalized positions)
                                GatePin(label: "A", crowd: 3) { tapEntrance(named: "Gate A – Main") }
                                    .position(x: geo.size.width * 0.20, y: geo.size.height * 0.55)

                                GatePin(label: "B", crowd: 2) { tapEntrance(named: "Gate B – VIP") }
                                    .position(x: geo.size.width * 0.52, y: geo.size.height * 0.34)

                                GatePin(label: "C", crowd: 4) { tapEntrance(named: "Gate C – South") }
                                    .position(x: geo.size.width * 0.60, y: geo.size.height * 0.76)

                                GatePin(label: "D", crowd: 1) { tapEntrance(named: "Gate D – North") }
                                    .position(x: geo.size.width * 0.77, y: geo.size.height * 0.40)
                            }
                            .padding(10)
                            .scaleEffect(scale)
                            .offset(offset)
                            .gesture(
                                MagnificationGesture()
                                    .onChanged { value in
                                        scale = lastScale * value
                                    }
                                    .onEnded { _ in
                                        scale = min(max(scale, 1.0), 3.0)
                                        lastScale = scale
                                    }
                            )
                            .simultaneousGesture(
                                DragGesture()
                                    .onChanged { value in
                                        offset = CGSize(
                                            width: lastOffset.width + value.translation.width,
                                            height: lastOffset.height + value.translation.height
                                        )
                                    }
                                    .onEnded { _ in
                                        lastOffset = offset
                                    }
                            )
                        }
                        .frame(height: 260)

                        VStack {
                            Spacer()
                            Text("Pinch to zoom • Drag to pan • Tap a Gate pin")
                                .font(.caption)
                                .foregroundColor(Color("FIFA_Background").opacity(0.9))
                                .padding(.bottom, 10)
                        }
                    }
                    .padding(.horizontal)
                    .sheet(isPresented: $showEntranceSheet) {
                        if let e = selectedEntrance {
                            EntranceDetailSheet(
                                entrance: e,
                                onClose: { showEntranceSheet = false }
                            )
                        }
                    }

                    // FEATURE BUTTONS
                    VStack(spacing: 16) {

                        NavigationLink {
                            EntranceSuggestionsView(entrances: entrances)
                        } label: {
                            bigCard(
                                title: "Best Entrance For Me",
                                subtitle: "See least-crowded, VIP, and accessible gates.",
                                systemImage: "figure.walk.arrow.forward"
                            )
                        }

                        NavigationLink {
                            StadiumSectionsView()
                        } label: {
                            bigCard(
                                title: "Sections & Levels",
                                subtitle: "Learn about 100 • 200 • 300 levels.",
                                systemImage: "square.3.layers.3d"
                            )
                        }

                        NavigationLink {
                            FoodVendorsMapView(focusedVendorName: nil)
                        } label: {
                            bigCard(
                                title: "Food & Beverage",
                                subtitle: "Browse stands by level with icons and directions.",
                                systemImage: "fork.knife.circle.fill"
                            )
                        }

                        NavigationLink {
                            AmenitiesView()
                        } label: {
                            bigCard(
                                title: "Amenities & Access",
                                subtitle: "Bathrooms, water, parking, family & ADA paths.",
                                systemImage: "figure.roll"
                            )
                        }

                        NavigationLink {
                            StadiumInfoView()
                        } label: {
                            bigCard(
                                title: "Exits & Emergency Info",
                                subtitle: "Emergency exits, first aid, medical contacts.",
                                systemImage: "exclamationmark.triangle.fill"
                            )
                        }
                    }
                    .padding(.horizontal)

                    Spacer(minLength: 24)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func tapEntrance(named name: String) {
        selectedEntrance = entrances.first(where: { $0.name == name })
        showEntranceSheet = true
    }

    private func bigCard(title: String, subtitle: String, systemImage: String) -> some View {
        HStack(alignment: .top, spacing: 14) {

            ZStack {
                Circle()
                    .fill(Color("FIFA_Card").opacity(0.18))
                    .frame(width: 46, height: 46)

                Image(systemName: systemImage)
                    .font(.title2)
                    .foregroundColor(Color("FIFA_Background"))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(Color("FIFA_Background"))

                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(Color("FIFA_Background").opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.black.opacity(0.35))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color("FIFA_Card").opacity(0.18), lineWidth: 1)
        )
        .shadow(radius: 4, y: 2)
    }
}

// MARK: - Gate Pin (no GeometryReader inside)
private struct GatePin: View {
    let label: String
    let crowd: Int
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 2) {
                Text(label)
                    .font(.caption.bold())
                    .foregroundColor(.white)
                    .padding(8)
                    .background(crowdColor(crowd).opacity(0.92))
                    .clipShape(Circle())

                Text("Gate \(label)")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.95))
            }
        }
        .buttonStyle(.plain)
    }

    private func crowdColor(_ level: Int) -> Color {
        switch level {
        case 1: return Color("FIFA_Success")
        case 2: return Color("FIFA_Warning")
        case 3: return .orange
        default: return Color("FIFA_Red")
        }
    }
}

// MARK: - Gate Details Sheet
private struct EntranceDetailSheet: View {
    let entrance: Entrance
    let onClose: () -> Void

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                Text(entrance.name)
                    .font(.title2.bold())

                HStack(spacing: 10) {
                    Label("Crowd \(entrance.crowdLevel)/5", systemImage: "person.3.fill")
                    if entrance.isVip { Label("VIP", systemImage: "star.fill") }
                    if entrance.isAccessible { Label("Accessible", systemImage: "figure.roll") }
                }
                .font(.subheadline)

                Divider()

                Text("Tip:")
                    .font(.headline)
                Text("Use “Best Entrance For Me” for the least-crowded options.")
                    .foregroundColor(.secondary)

                Spacer()
            }
            .padding()
            .navigationTitle("Gate Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { onClose() }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        StadiumHubView()
    }
}
