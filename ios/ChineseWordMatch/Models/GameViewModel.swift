import Foundation
import SwiftUI

@MainActor
final class GameViewModel: ObservableObject {
    @Published var core: GameCore
    @Published var isPeeking: Bool = false
    @Published var isLocked: Bool = false
    @Published var speakOnFlip: Bool = false
    @Published var pronounceToContinue: Bool
    @Published var soundEnabled: Bool = true {
        didSet {
            sfx.isEnabled = soundEnabled
            speech.soundEnabled = soundEnabled
        }
    }

    @Published var activePopupWord: VocabWord?
    @Published var popupPronounceSucceeded: Bool = false
    @Published var showWinModal: Bool = false
    @Published var showStudySheet: Bool = false
    @Published var showConfetti: Bool = false
    @Published var toastMessage: String?

    let speech = SpeechService()
    private let sfx = SoundEffects()
    private let store: MasteryStore

    private var mismatchTask: Task<Void, Never>?
    private var matchRevealTask: Task<Void, Never>?
    private var popupAutoCloseTask: Task<Void, Never>?
    private var peekTask: Task<Void, Never>?
    private var toastTask: Task<Void, Never>?

    init(store: MasteryStore = MasteryStore()) {
        self.store = store
        self.core = GameCore(knownWordIDs: store.loadKnownIDs())
        self.pronounceToContinue = store.loadPronounceToContinue()

        speech.onPronounceMatched = { [weak self] word in
            self?.handlePronounceSuccess(for: word)
        }
        startNewGame()
    }

    // MARK: - Controls

    func startNewGame() {
        cancelAllTasks()
        speech.stopPronunciationSession()
        speech.stopSpeaking()
        speech.hidePronunciationUI()

        isPeeking = false
        isLocked = false
        activePopupWord = nil
        popupPronounceSucceeded = false
        showWinModal = false
        showConfetti = false

        core.startNewGame(shuffled: true)
    }

    func setMatchMode(_ mode: MatchMode) {
        guard core.matchMode != mode else { return }
        core.matchMode = mode
        startNewGame()
    }

    func setFilter(_ filter: WordFilter) {
        guard core.filter != filter else { return }
        core.filter = filter
        startNewGame()
    }

    func setPairCount(_ count: Int) {
        guard core.pairCount != count else { return }
        core.pairCount = count
        startNewGame()
    }

    func setPlayerCount(_ count: Int) {
        guard core.playerCount != count else { return }
        core.playerCount = count
        startNewGame()
    }

    func setTextDisplay(_ mode: TextDisplayMode) {
        core.textDisplay = mode
    }

    func toggleSpeakOnFlip() {
        speakOnFlip.toggle()
        showToast(speakOnFlip ? "🗣️ Reads Chinese aloud on flip" : "🔇 Pronounces on match only")
    }

    func togglePronounceToContinue() {
        pronounceToContinue.toggle()
        store.savePronounceToContinue(pronounceToContinue)
        showToast(
            pronounceToContinue
                ? "🎤 Say each matched word aloud to continue"
                : "⏱️ Auto-play & auto-close on match"
        )
    }

    func toggleSound() {
        soundEnabled.toggle()
    }

    func triggerPeek() {
        guard !isPeeking, !core.isWon, activePopupWord == nil else { return }
        clearPendingMismatchImmediately()
        isPeeking = true
        showToast("👀 Quick peek!")

        peekTask?.cancel()
        peekTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_700_000_000)
            guard !Task.isCancelled else { return }
            self?.isPeeking = false
        }
    }

    // MARK: - Mastery (Starts at 0/100)

    func isWordKnown(_ word: VocabWord) -> Bool {
        core.knownWordIDs.contains(word.id)
    }

    func toggleKnown(_ word: VocabWord) {
        if core.knownWordIDs.contains(word.id) {
            core.knownWordIDs.remove(word.id)
        } else {
            core.knownWordIDs.insert(word.id)
        }
        store.saveKnownIDs(core.knownWordIDs)
    }

    func resetAllProgress() {
        core.knownWordIDs = []
        store.resetKnownIDs()
        showToast("🔄 Progress reset to 0 Known")
    }

    func speakFlashcard(_ word: VocabWord) {
        speech.speakChinese(word.hanzi)
        showToast("🔊 \(word.hanzi) • \(word.pinyin)")
    }

    // MARK: - Gameplay

    func tapCard(at index: Int) {
        guard !isPeeking, activePopupWord == nil else { return }
        guard core.deck.indices.contains(index) else { return }

        if core.deck[index].isMatched {
            let word = core.deck[index].word
            speech.speakChinese(word.hanzi)
            showToast("🔊 \(word.hanzi) (\(word.pinyin))")
            return
        }

        if isLocked && mismatchTask != nil {
            if core.flippedIndices.contains(index) { return }
            clearPendingMismatchImmediately()
        }
        guard !isLocked else { return }

        let outcome = core.tapCard(at: index)
        switch outcome {
        case .ignored:
            return

        case .replayMatched(let word):
            speech.speakChinese(word.hanzi)
            showToast("🔊 \(word.hanzi) (\(word.pinyin))")

        case .firstCard(let card):
            sfx.playFlip()
            if speakOnFlip && card.kind != .pic {
                speech.speakChinese(card.word.hanzi)
            }

        case .matched(let word, _, _):
            sfx.playFlip()
            isLocked = true
            matchRevealTask?.cancel()
            matchRevealTask = Task { [weak self] in
                try? await Task.sleep(nanoseconds: 280_000_000)
                guard !Task.isCancelled, let self else { return }
                self.sfx.playMatch()
                self.isLocked = false
                self.openMatchPopup(for: word)
            }

        case .mismatched(let first, let second):
            sfx.playFlip()
            isLocked = true
            mismatchTask?.cancel()
            mismatchTask = Task { [weak self] in
                try? await Task.sleep(nanoseconds: 380_000_000)
                guard !Task.isCancelled, let self else { return }
                self.core.markMismatchShake(first: first, second: second)
                self.sfx.playWrong()

                try? await Task.sleep(nanoseconds: 870_000_000)
                guard !Task.isCancelled else { return }
                self.core.clearMismatch()
                self.isLocked = false
                self.mismatchTask = nil
            }
        }
    }

    // MARK: - Match Popup & Pronunciation Gate

    func openMatchPopup(for word: VocabWord) {
        popupAutoCloseTask?.cancel()
        popupAutoCloseTask = nil
        speech.stopPronunciationSession()

        activePopupWord = word
        popupPronounceSucceeded = false

        if pronounceToContinue {
            // Stay quiet first & wait until the player pronounces the word aloud
            speech.beginPronunciationSession(for: word)
        } else {
            // Classic mode: speak automatically & auto-close after 3.2s
            speech.hidePronunciationUI()
            popupAutoCloseTask = Task { [weak self] in
                try? await Task.sleep(nanoseconds: 240_000_000)
                guard !Task.isCancelled, let self else { return }
                self.speech.speakChinese(word.hanzi)

                try? await Task.sleep(nanoseconds: 2_960_000_000)
                guard !Task.isCancelled else { return }
                self.closeMatchPopup()
            }
        }
    }

    func tapListenHint() {
        guard let word = activePopupWord else { return }
        if !soundEnabled {
            showToast("🔇 Sound is muted — tap 🔊 above")
            return
        }
        if pronounceToContinue && !popupPronounceSucceeded {
            speech.playHintAndResumeListening()
        } else {
            popupAutoCloseTask?.cancel()
            popupAutoCloseTask = nil
            speech.speakChinese(word.hanzi)
        }
    }

    func tapMicRetry() {
        guard pronounceToContinue, activePopupWord != nil, !popupPronounceSucceeded else { return }
        speech.retryListeningFromTap()
    }

    func closeMatchPopup() {
        popupAutoCloseTask?.cancel()
        popupAutoCloseTask = nil
        speech.stopPronunciationSession()
        speech.hidePronunciationUI()

        guard activePopupWord != nil else { return }
        activePopupWord = nil
        popupPronounceSucceeded = false

        if core.isWon {
            sfx.playWin()
            showConfetti = true
            showWinModal = true
        }
    }

    private func handlePronounceSuccess(for word: VocabWord) {
        guard activePopupWord?.id == word.id, !popupPronounceSucceeded else { return }
        popupPronounceSucceeded = true
        sfx.playPronounceSuccess()

        popupAutoCloseTask?.cancel()
        popupAutoCloseTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 950_000_000)
            guard !Task.isCancelled else { return }
            self?.closeMatchPopup()
        }
    }

    // MARK: - Helpers

    private func clearPendingMismatchImmediately() {
        mismatchTask?.cancel()
        mismatchTask = nil
        core.clearMismatch()
        isLocked = false
    }

    private func cancelAllTasks() {
        mismatchTask?.cancel(); mismatchTask = nil
        matchRevealTask?.cancel(); matchRevealTask = nil
        popupAutoCloseTask?.cancel(); popupAutoCloseTask = nil
        peekTask?.cancel(); peekTask = nil
    }

    func showToast(_ message: String) {
        toastMessage = message
        toastTask?.cancel()
        toastTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            guard !Task.isCancelled else { return }
            self?.toastMessage = nil
        }
    }
}
