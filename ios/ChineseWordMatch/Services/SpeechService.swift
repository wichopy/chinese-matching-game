import AVFoundation
import Foundation
import Speech

enum PronunciationUIState: Equatable {
    case hidden
    case listening
    case speakingHint
    case idle
    case unsupported
    case success
}

/// Manages Mandarin (zh-CN) speech synthesis and live speech recognition with clean audio-session handoffs.
@MainActor
final class SpeechService: NSObject, ObservableObject {
    @Published var uiState: PronunciationUIState = .hidden
    @Published var orbSymbol: String = "🎤"
    @Published var promptText: String = ""
    @Published var heardText: String = ""

    var soundEnabled: Bool = true
    var onPronounceMatched: ((VocabWord) -> Void)?

    private let synthesizer = AVSpeechSynthesizer()
    private var speechCompletion: (() -> Void)?
    private var speechFallbackTask: Task<Void, Never>?

    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "zh-CN"))
    private let audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?

    private var sessionID: Int = 0
    private var targetWord: VocabWord?
    private var hasSucceeded: Bool = false
    private var isPausedForHint: Bool = false
    private var restartTask: Task<Void, Never>?
    private var lastStartTime: Date = .distantPast
    private var rapidEndCount: Int = 0

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    // MARK: - Mandarin TTS

    func speakChinese(_ text: String, completion: (() -> Void)? = nil) {
        speechFallbackTask?.cancel()
        speechFallbackTask = nil

        guard soundEnabled else {
            completion?()
            return
        }

        configurePlaybackAudioSession()

        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = pickChineseVoice()
        utterance.rate = 0.42
        utterance.pitchMultiplier = 1.05

        speechCompletion = completion
        if completion != nil {
            let timeoutMs = UInt64(max(1800, text.count * 650 + 950))
            speechFallbackTask = Task { [weak self] in
                try? await Task.sleep(nanoseconds: timeoutMs * 1_000_000)
                guard !Task.isCancelled else { return }
                self?.finishSpeechCompletion()
            }
        }
        synthesizer.speak(utterance)
    }

    func stopSpeaking() {
        speechFallbackTask?.cancel()
        speechFallbackTask = nil
        speechCompletion = nil
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
    }

    private func finishSpeechCompletion() {
        speechFallbackTask?.cancel()
        speechFallbackTask = nil
        let cb = speechCompletion
        speechCompletion = nil
        cb?()
    }

    private func pickChineseVoice() -> AVSpeechSynthesisVoice? {
        let voices = AVSpeechSynthesisVoice.speechVoices()
        if let preferred = voices.first(where: {
            $0.language.lowercased().hasPrefix("zh-cn") &&
            ($0.quality == .enhanced || $0.name.lowercased().contains("ting") || $0.name.lowercased().contains("siri"))
        }) {
            return preferred
        }
        if let mandarin = voices.first(where: { $0.language.lowercased().hasPrefix("zh-cn") }) {
            return mandarin
        }
        return AVSpeechSynthesisVoice(language: "zh-CN")
    }

    // MARK: - Live Mandarin Pronunciation Gate

    func beginPronunciationSession(for word: VocabWord) {
        stopPronunciationSession()
        sessionID += 1
        let activeSession = sessionID
        targetWord = word
        hasSucceeded = false
        isPausedForHint = false
        rapidEndCount = 0

        setUI(.listening, orb: "🎤", prompt: "Say \"\(word.hanzi)\" aloud!", heard: "Starting microphone...")

        restartTask = Task { [weak self] in
            // Let the match chime finish cleanly before opening the mic
            try? await Task.sleep(nanoseconds: 340_000_000)
            guard !Task.isCancelled else { return }
            await self?.requestPermissionsAndStart(word: word, session: activeSession, keepHeard: nil)
        }
    }

    func playHintAndResumeListening() {
        guard let word = targetWord, !hasSucceeded else { return }
        let activeSession = sessionID

        isPausedForHint = true
        restartTask?.cancel()
        restartTask = nil
        tearDownRecognition()

        setUI(.speakingHint, orb: "🔊", prompt: "Listen closely...", heard: "\(word.hanzi) • \(word.pinyin)")

        speakChinese(word.hanzi) { [weak self] in
            guard let self, activeSession == self.sessionID, !self.hasSucceeded else { return }
            self.restartTask = Task { [weak self] in
                try? await Task.sleep(nanoseconds: 340_000_000)
                guard !Task.isCancelled, let self, activeSession == self.sessionID, !self.hasSucceeded else { return }
                self.isPausedForHint = false
                self.rapidEndCount = 0
                await self.requestPermissionsAndStart(
                    word: word,
                    session: activeSession,
                    keepHeard: "Now your turn — say \"\(word.hanzi)\"! 🎤"
                )
            }
        }
    }

    func retryListeningFromTap() {
        guard let word = targetWord, !hasSucceeded else { return }
        let activeSession = sessionID
        if isPausedForHint {
            isPausedForHint = false
            stopSpeaking()
        }
        restartTask?.cancel()
        restartTask = nil
        rapidEndCount = 0
        Task { [weak self] in
            await self?.requestPermissionsAndStart(word: word, session: activeSession, keepHeard: nil)
        }
    }

    func stopPronunciationSession() {
        sessionID += 1
        restartTask?.cancel()
        restartTask = nil
        isPausedForHint = false
        targetWord = nil
        rapidEndCount = 0
        tearDownRecognition()
        configurePlaybackAudioSession()
    }

    func hidePronunciationUI() {
        uiState = .hidden
        promptText = ""
        heardText = ""
    }

    private func setUI(_ state: PronunciationUIState, orb: String, prompt: String, heard: String) {
        uiState = state
        orbSymbol = orb
        promptText = prompt
        heardText = heard
    }

    private func requestPermissionsAndStart(word: VocabWord, session: Int, keepHeard: String?) async {
        guard session == sessionID, !hasSucceeded, !isPausedForHint else { return }

        guard let recognizer, recognizer.isAvailable else {
            setUI(
                .unsupported,
                orb: "🗣️",
                prompt: "Say \"\(word.hanzi)\" aloud!",
                heard: "Mandarin speech recognition is unavailable right now — tap Skip ▶ when done."
            )
            return
        }

        let speechAuth = await requestSpeechAuthorization()
        guard session == sessionID, !hasSucceeded, !isPausedForHint else { return }
        guard speechAuth == .authorized else {
            setUI(
                .unsupported,
                orb: "🔒",
                prompt: "Speech recognition blocked",
                heard: "Enable Speech Recognition in iOS Settings, or say it aloud & tap Skip ▶"
            )
            return
        }

        let micAllowed = await requestMicPermission()
        guard session == sessionID, !hasSucceeded, !isPausedForHint else { return }
        guard micAllowed else {
            setUI(
                .unsupported,
                orb: "🔒",
                prompt: "Microphone access blocked",
                heard: "Enable Microphone in iOS Settings, or say it aloud & tap Skip ▶"
            )
            return
        }

        startRecognitionStream(word: word, session: session, keepHeard: keepHeard)
    }

    private func startRecognitionStream(word: VocabWord, session: Int, keepHeard: String?) {
        guard session == sessionID, !hasSucceeded, !isPausedForHint, let recognizer else { return }

        tearDownRecognition()

        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker, .allowBluetooth])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            setUI(.idle, orb: "🎤", prompt: "Tap here to speak", heard: "Could not start microphone — tap to retry or Skip ▶")
            return
        }

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.taskHint = .dictation
        request.contextualStrings = [word.hanzi]
        recognitionRequest = request

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        guard format.sampleRate > 0 && format.channelCount > 0 else {
            setUI(
                .unsupported,
                orb: "🎙️",
                prompt: "No microphone input detected",
                heard: "Say \"\(word.hanzi)\" aloud and tap Skip ▶"
            )
            tearDownRecognition()
            return
        }

        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            request.append(buffer)
        }

        audioEngine.prepare()
        do {
            try audioEngine.start()
        } catch {
            tearDownRecognition()
            setUI(.idle, orb: "🎤", prompt: "Tap here to speak", heard: "Tap to start listening, or Skip ▶")
            return
        }

        lastStartTime = Date()
        setUI(.listening, orb: "🎤", prompt: "Say \"\(word.hanzi)\" aloud!", heard: keepHeard ?? "Listening... 请说中文")

        var lastWrongHeard: String?

        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            Task { @MainActor [weak self] in
                guard let self, session == self.sessionID, !self.hasSucceeded, !self.isPausedForHint else { return }

                if let result {
                    self.rapidEndCount = 0

                    // Check best transcription and all alternative transcriptions
                    let candidates = [result.bestTranscription.formattedString]
                        + result.transcriptions.map(\.formattedString)

                    for candidate in candidates {
                        if PronunciationMatcher.matches(candidate, target: word) {
                            self.handleMatchSuccess(word: word, session: session)
                            return
                        }
                    }

                    let heard = result.bestTranscription.formattedString.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !heard.isEmpty {
                        if result.isFinal {
                            lastWrongHeard = "Heard \"\(heard)\" — try again! 🎤"
                            self.heardText = lastWrongHeard ?? ""
                        } else {
                            self.heardText = "Hearing: \"\(heard)\"..."
                        }
                    }

                    if result.isFinal {
                        self.scheduleRestart(word: word, session: session, keepHeard: lastWrongHeard)
                    }
                } else if error != nil {
                    self.scheduleRestart(word: word, session: session, keepHeard: lastWrongHeard)
                }
            }
        }
    }

    private func handleMatchSuccess(word: VocabWord, session: Int) {
        guard session == sessionID, !hasSucceeded else { return }
        hasSucceeded = true
        restartTask?.cancel()
        restartTask = nil
        tearDownRecognition()
        configurePlaybackAudioSession()

        setUI(.success, orb: "✅", prompt: "太棒了! Great pronunciation!", heard: "\(word.hanzi) • \(word.pinyin)")
        onPronounceMatched?(word)
    }

    private func scheduleRestart(word: VocabWord, session: Int, keepHeard: String?) {
        guard session == sessionID, !hasSucceeded, !isPausedForHint else { return }
        tearDownRecognition()

        if Date().timeIntervalSince(lastStartTime) < 0.35 {
            rapidEndCount += 1
        } else {
            rapidEndCount = 0
        }

        if rapidEndCount >= 3 {
            setUI(.idle, orb: "🎤", prompt: "Tap here to speak", heard: "Say \"\(word.hanzi)\" into your microphone")
            return
        }

        restartTask?.cancel()
        restartTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 280_000_000)
            guard !Task.isCancelled, let self, session == self.sessionID, !self.hasSucceeded, !self.isPausedForHint else { return }
            self.startRecognitionStream(word: word, session: session, keepHeard: keepHeard)
        }
    }

    private func tearDownRecognition() {
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil
    }

    private func configurePlaybackAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            // Best-effort audio session restore.
        }
    }

    private func requestSpeechAuthorization() async -> SFSpeechRecognizerAuthorizationStatus {
        let current = SFSpeechRecognizer.authorizationStatus()
        if current != .notDetermined {
            return current
        }
        return await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }
    }

    private func requestMicPermission() async -> Bool {
        let session = AVAudioSession.sharedInstance()
        switch session.recordPermission {
        case .granted:
            return true
        case .denied:
            return false
        case .undetermined:
            return await withCheckedContinuation { continuation in
                session.requestRecordPermission { granted in
                    continuation.resume(returning: granted)
                }
            }
        @unknown default:
            return false
        }
    }
}

extension SpeechService: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.finishSpeechCompletion()
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.finishSpeechCompletion()
        }
    }
}
