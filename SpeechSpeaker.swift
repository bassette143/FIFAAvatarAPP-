//
//  SpeechSpeaker.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 1/14/26.
//
import Foundation
import AVFoundation

@MainActor
final class SpeechSpeaker: ObservableObject {

    private let synthesizer = AVSpeechSynthesizer()

    @Published private(set) var isSpeaking: Bool = false

    // MARK: - Speak text aloud
    func speak(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        // Stop any ongoing speech
        synthesizer.stopSpeaking(at: .immediate)

        let utterance = AVSpeechUtterance(string: trimmed)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")

        // Natural, clear speaking parameters
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9
        utterance.pitchMultiplier = 1.05

        isSpeaking = true
        synthesizer.speak(utterance)

        // Lightweight completion fallback (no delegate needed)
        let estimatedDuration = min(12.0, Double(trimmed.count) * 0.055)
        Task {
            try? await Task.sleep(nanoseconds: UInt64(estimatedDuration * 1_000_000_000))
            isSpeaking = false
        }
    }

    // MARK: - Stop speaking immediately
    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
        isSpeaking = false
    }
}
