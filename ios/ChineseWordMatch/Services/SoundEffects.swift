import AVFoundation
import Foundation
import UIKit

/// Synthesizes playful in-memory WAV chimes so sound effects never conflict with SFSpeechRecognizer's AVAudioEngine.
@MainActor
final class SoundEffects {
    enum Wave {
        case sine
        case triangle
    }

    struct Note {
        let freq: Double
        let delay: Double
        let duration: Double
        let wave: Wave
        let volume: Double
    }

    var isEnabled: Bool = true
    private var players: [AVAudioPlayer] = []

    private lazy var flipData = Self.makeWav(notes: [
        Note(freq: 480, delay: 0.0, duration: 0.07, wave: .triangle, volume: 0.22),
        Note(freq: 640, delay: 0.03, duration: 0.06, wave: .sine, volume: 0.16)
    ])

    private lazy var matchData = Self.makeWav(notes: [
        Note(freq: 523.25, delay: 0.0, duration: 0.14, wave: .triangle, volume: 0.24),
        Note(freq: 659.25, delay: 0.08, duration: 0.14, wave: .triangle, volume: 0.24),
        Note(freq: 783.99, delay: 0.16, duration: 0.22, wave: .triangle, volume: 0.26)
    ])

    private lazy var pronounceOkData = Self.makeWav(notes: [
        Note(freq: 659.25, delay: 0.0, duration: 0.11, wave: .triangle, volume: 0.24),
        Note(freq: 880.0, delay: 0.08, duration: 0.12, wave: .triangle, volume: 0.24),
        Note(freq: 1046.5, delay: 0.16, duration: 0.24, wave: .triangle, volume: 0.28)
    ])

    private lazy var wrongData = Self.makeWav(notes: [
        Note(freq: 280, delay: 0.0, duration: 0.12, wave: .sine, volume: 0.18),
        Note(freq: 230, delay: 0.10, duration: 0.14, wave: .sine, volume: 0.18)
    ])

    private lazy var winData = Self.makeWav(notes: [
        Note(freq: 523.25, delay: 0.00, duration: 0.14, wave: .triangle, volume: 0.26),
        Note(freq: 659.25, delay: 0.11, duration: 0.14, wave: .triangle, volume: 0.26),
        Note(freq: 783.99, delay: 0.22, duration: 0.14, wave: .triangle, volume: 0.26),
        Note(freq: 1046.5, delay: 0.33, duration: 0.14, wave: .triangle, volume: 0.26),
        Note(freq: 783.99, delay: 0.44, duration: 0.14, wave: .triangle, volume: 0.26),
        Note(freq: 1046.5, delay: 0.55, duration: 0.42, wave: .triangle, volume: 0.30)
    ])

    func playFlip() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        play(flipData)
    }

    func playMatch() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        play(matchData)
    }

    func playPronounceSuccess() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        play(pronounceOkData)
    }

    func playWrong() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        play(wrongData)
    }

    func playWin() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        play(winData)
    }

    private func play(_ data: Data) {
        guard isEnabled else { return }
        players.removeAll { !$0.isPlaying }
        do {
            let player = try AVAudioPlayer(data: data)
            player.prepareToPlay()
            player.play()
            players.append(player)
        } catch {
            // Audio playback is best-effort.
        }
    }

    private static func makeWav(notes: [Note], sampleRate: Int = 22050) -> Data {
        let totalDur = (notes.map { $0.delay + $0.duration }.max() ?? 0.1) + 0.04
        let sampleCount = Int(totalDur * Double(sampleRate))
        var mix = [Double](repeating: 0.0, count: sampleCount)

        for note in notes {
            let startIdx = Int(note.delay * Double(sampleRate))
            let noteSamples = Int(note.duration * Double(sampleRate))
            let attackSamples = max(1, Int(0.012 * Double(sampleRate)))

            for i in 0..<noteSamples {
                let idx = startIdx + i
                guard idx >= 0 && idx < sampleCount else { continue }
                let t = Double(i) / Double(sampleRate)
                let env: Double
                if i < attackSamples {
                    env = Double(i) / Double(attackSamples)
                } else {
                    let progress = Double(i - attackSamples) / Double(max(1, noteSamples - attackSamples))
                    env = pow(1.0 - progress, 1.8)
                }
                let phase = (t * note.freq).truncatingRemainder(dividingBy: 1.0)
                let sample: Double
                switch note.wave {
                case .sine:
                    sample = sin(2.0 * Double.pi * phase)
                case .triangle:
                    sample = 1.0 - 4.0 * abs(phase - 0.5)
                }
                mix[idx] += sample * env * note.volume
            }
        }

        let dataSize = sampleCount * 2
        var wav = Data(capacity: 44 + dataSize)
        func appendUInt32(_ value: UInt32) {
            var le = value.littleEndian
            wav.append(Data(bytes: &le, count: 4))
        }
        func appendUInt16(_ value: UInt16) {
            var le = value.littleEndian
            wav.append(Data(bytes: &le, count: 2))
        }

        wav.append("RIFF".data(using: .ascii)!)
        appendUInt32(UInt32(36 + dataSize))
        wav.append("WAVE".data(using: .ascii)!)
        wav.append("fmt ".data(using: .ascii)!)
        appendUInt32(16)
        appendUInt16(1) // PCM
        appendUInt16(1) // Mono
        appendUInt32(UInt32(sampleRate))
        appendUInt32(UInt32(sampleRate * 2))
        appendUInt16(2) // Block align
        appendUInt16(16) // Bits per sample
        wav.append("data".data(using: .ascii)!)
        appendUInt32(UInt32(dataSize))

        for s in mix {
            let clamped = max(-0.98, min(0.98, s))
            var int16 = Int16(clamped * 32767.0).littleEndian
            wav.append(Data(bytes: &int16, count: 2))
        }
        return wav
    }
}
