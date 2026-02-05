//
//  AvatarAssistantView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/3/25.
//
import SwiftUI

struct AvatarAssistantView: View {

    // ✅ Back button support
    @Environment(\.dismiss) private var dismiss

    // ✅ Your existing ViewModel
    @State private var viewModel: AvatarAssistantViewModel

    // ✅ Speech input (USE THIS — AvatarSpeechManager)
    @StateObject private var speech = AvatarSpeechManager()

    // ✅ Speech output
    @StateObject private var speaker = SpeechSpeaker()
    @State private var lastSpokenMessageID: UUID? = nil

    // ✅ Parking persists on device
    @AppStorage("FIFA_ParkingSpot") private var parkingSpot: String = ""
    @State private var parkingInput: String = ""

    // ✅ Weather placeholder
    @State private var weatherText: String = "Today: Sunny • 82°F • Heat Index Moderate"

    // ✅ Route navigation trigger
    @State private var showRouteSteps: Bool = false

    // UI alert (mainly for simulator)
    @State private var showSpeechAlert = false
    @State private var speechAlertText = ""

    init() {
        _viewModel = State(initialValue: AvatarAssistantViewModel(avatarName: "playeravatar"))
    }

    init(avatarName: String) {
        _viewModel = State(initialValue: AvatarAssistantViewModel(avatarName: avatarName))
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.red, Color.white, Color.blue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 18) {

                    // Header
                    VStack(spacing: 10) {
                        Image(viewModel.avatarName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 170, height: 170)
                            .shadow(radius: 8)

                        Text("Match Assistant")
                            .font(.title2.bold())
                            .foregroundColor(.white)

                        Text("Selected: \(viewModel.avatarName)")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding(.top, 10)

                    // Parking
                    card {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Remember My Parking Spot", systemImage: "parkingsign.circle.fill")
                                .font(.headline)
                                .foregroundColor(.black)

                            TextField("Example: Level 3 • Row B • Spot 24", text: $parkingInput)
                                .textFieldStyle(.roundedBorder)

                            HStack(spacing: 10) {
                                Button("Save") {
                                    let trimmed = parkingInput.trimmingCharacters(in: .whitespacesAndNewlines)
                                    guard !trimmed.isEmpty else { return }
                                    parkingSpot = trimmed
                                    parkingInput = ""
                                }
                                .buttonStyle(.borderedProminent)

                                Button("Recall") {
                                    let spot = parkingSpot.trimmingCharacters(in: .whitespacesAndNewlines)
                                    let reply = spot.isEmpty
                                    ? "I don’t have a parking spot saved yet. Type it above and tap Save."
                                    : "🚗 You parked at: \(spot)."

                                    viewModel.messages.append(.init(isUser: false, text: reply))
                                }
                                .buttonStyle(.bordered)
                            }

                            if !parkingSpot.isEmpty {
                                Text("Saved: \(parkingSpot)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }

                    // Weather
                    card {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Weather Report", systemImage: "cloud.sun.fill")
                                .font(.headline)
                                .foregroundColor(.black)

                            Text(weatherText)
                                .font(.body)
                                .foregroundColor(.black)
                        }
                    }

                    // Vendors map button
                    NavigationLink {
                        FoodVendorsMapView(focusedVendorName: nil)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "fork.knife.circle.fill")
                            Text("Open Food & Vendors Map")
                                .fontWeight(.bold)
                            Spacer()
                            Image(systemName: "chevron.right").opacity(0.7)
                        }
                        .padding()
                        .background(Color.white.opacity(0.92))
                        .foregroundColor(.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(radius: 4, y: 2)
                    }

                    // Chat
                    card {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Ask Your Avatar")
                                .font(.headline)
                                .foregroundColor(.black)

                            VStack(spacing: 10) {
                                ForEach(viewModel.messages.suffix(8), id: \.id) { msg in
                                    HStack {
                                        if msg.isUser { Spacer() }

                                        Text(msg.text)
                                            .padding(10)
                                            .foregroundColor(msg.isUser ? .white : .black)
                                            .background(msg.isUser ? Color.blue.opacity(0.85) : Color.gray.opacity(0.2))
                                            .clipShape(RoundedRectangle(cornerRadius: 14))
                                            .frame(maxWidth: 280, alignment: msg.isUser ? .trailing : .leading)

                                        if !msg.isUser { Spacer() }
                                    }
                                }
                            }

                            // Input + Mic
                            HStack(spacing: 10) {
                                TextField("Type a question…", text: $viewModel.userRequest)
                                    .textFieldStyle(.roundedBorder)

                                Button {
                                    handleMicTapped()
                                } label: {
                                    Image(systemName: speech.isRecording ? "stop.fill" : "mic.fill")
                                        .foregroundColor(.white)
                                        .padding(10)
                                        .background(speech.isRecording ? Color.red : Color.blue)
                                        .clipShape(Circle())
                                }
                                .disabled(!speech.isAuthorized)
                                .opacity(speech.isAuthorized ? 1 : 0.45)
                            }

                            if !speech.isAuthorized {
                                Text(speech.errorMessage ?? "Mic disabled until Speech + Microphone permissions are granted.")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            // Send
                            Button {
                                Task { await viewModel.send() }
                            } label: {
                                HStack {
                                    Spacer()
                                    if viewModel.isSending {
                                        ProgressView().tint(.white)
                                    } else {
                                        Text("Ask \(viewModel.avatarName)")
                                            .fontWeight(.bold)
                                    }
                                    Spacer()
                                }
                                .padding()
                                .background(
                                    LinearGradient(colors: [.blue, .cyan], startPoint: .leading, endPoint: .trailing)
                                )
                                .foregroundColor(.white)
                                .cornerRadius(14)
                            }
                            .disabled(viewModel.isSending)
                        }
                    }

                    Spacer(minLength: 18)
                }
                .padding()
            }
        }
        .navigationTitle("Assistant")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button { dismiss() } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.backward")
                        Text("Back")
                    }
                }
                .foregroundColor(.white)
            }
        }

        // ✅ PUSH ROUTE STEPS VIEW WHEN THE MODEL CREATES STEPS
        .navigationDestination(isPresented: $showRouteSteps) {
            RouteStepsView(
                title: viewModel.pendingRouteTitle ?? "Directions",
                steps: viewModel.pendingRouteSteps
            )
            .onDisappear {
                // reset so it can trigger again next time
                viewModel.pendingRouteTitle = nil
                viewModel.pendingRouteSteps = []
            }
        }

        .alert("Voice Input", isPresented: $showSpeechAlert) {
            Button("OK") {}
        } message: {
            Text(speechAlertText)
        }
        .task {
            await speech.requestPermissions()
        }
        .onChange(of: viewModel.messages.count) { _ in
            speakLatestAssistantMessageIfNeeded()
        }
        .onChange(of: viewModel.pendingRouteSteps.count) { _, newCount in
            if newCount > 0 {
                showRouteSteps = true
            }
        }
    }

    // MARK: - Mic handler
    private func handleMicTapped() {
        #if targetEnvironment(simulator)
        speechAlertText = "Voice input is not reliable on the iOS Simulator. Run this on a real iPhone for mic + speech."
        showSpeechAlert = true
        return
        #else
        if speech.isRecording {
            speech.stop()

            let heard = speech.transcript.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !heard.isEmpty else { return }

            viewModel.userRequest = heard
            Task { await viewModel.send() }
        } else {
            guard speech.isAuthorized else {
                speechAlertText = "Please allow Speech Recognition and Microphone permissions in Settings."
                showSpeechAlert = true
                return
            }
            speech.start()
        }
        #endif
    }

    // MARK: - Speak last assistant message
    private func speakLatestAssistantMessageIfNeeded() {
        guard let last = viewModel.messages.last(where: { !$0.isUser }) else { return }
        guard lastSpokenMessageID != last.id else { return }
        lastSpokenMessageID = last.id
        speaker.speak(last.text)
    }

    // MARK: - Reusable Card
    private func card(@ViewBuilder content: () -> some View) -> some View {
        content()
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.92))
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .shadow(radius: 5, y: 2)
    }
}

#Preview {
    NavigationStack {
        AvatarAssistantView()
    }
}
