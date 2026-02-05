//
//  AvatarSpeechManager.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 1/14/26.
//
import Foundation
import Speech
import AVFoundation
import AVFAudio   // ✅ Needed for AVAudioApplication.requestRecordPermission

@MainActor
final class AvatarSpeechManager: ObservableObject {

    @Published private(set) var transcript: String = ""
    @Published private(set) var isRecording: Bool = false
    @Published private(set) var isAuthorized: Bool = false
    @Published private(set) var errorMessage: String? = nil
    @Published private(set) var isRequestingPermissions: Bool = false

    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?

    // MARK: - Permissions
    func requestPermissions() async {
        errorMessage = nil
        isRequestingPermissions = true

        #if targetEnvironment(simulator)
        isAuthorized = false
        isRequestingPermissions = false
        errorMessage = "Voice input is not reliable on the iOS Simulator. Run on a real iPhone."
        return
        #else

        let micGranted: Bool = await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }

        let speechGranted: Bool = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }

        isAuthorized = micGranted && speechGranted
        isRequestingPermissions = false

        if !isAuthorized {
            errorMessage = "Speech/Microphone permission not granted. Enable in Settings."
        }
        #endif
    }

    // MARK: - Start
    func start() {
        #if targetEnvironment(simulator)
        errorMessage = "Voice input is not reliable on the iOS Simulator. Run on a real iPhone."
        isAuthorized = false
        return
        #else

        errorMessage = nil

        guard isAuthorized else {
            errorMessage = "Not authorized. Enable Speech + Microphone permissions."
            return
        }

        guard let recognizer, recognizer.isAvailable else {
            errorMessage = "Speech recognizer unavailable right now."
            return
        }

        stop() // clean slate
        transcript = ""
        isRecording = false

        let newRequest = SFSpeechAudioBufferRecognitionRequest()
        newRequest.shouldReportPartialResults = true
        request = newRequest

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: [.duckOthers])
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            errorMessage = "Audio session error: \(error.localizedDescription)"
            stop()
            return
        }

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)

        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            // Not on MainActor; only append audio here
            newRequest.append(buffer)
        }

        do {
            audioEngine.prepare()
            try audioEngine.start()
        } catch {
            errorMessage = "Audio engine failed: \(error.localizedDescription)"
            stop()
            return
        }

        isRecording = true

        task = recognizer.recognitionTask(with: newRequest) { [weak self] result, error in
            guard let self else { return }
            Task { @MainActor in
                if let result {
                    self.transcript = result.bestTranscription.formattedString
                }
                if error != nil || result?.isFinal == true {
                    self.stop()
                }
            }
        }
        #endif
    }

    // MARK: - Stop
    func stop() {
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)

        request?.endAudio()
        task?.cancel()

        request = nil
        task = nil
        isRecording = false

        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    deinit {
        // Best-effort cleanup (no async work)
        if audioEngine.isRunning { audioEngine.stop() }
        audioEngine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        task?.cancel()
        request = nil
        task = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}
