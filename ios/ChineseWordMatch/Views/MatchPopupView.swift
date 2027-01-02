import SwiftUI

struct MatchPopupView: View {
    let word: VocabWord
    let badgeText: String
    let pronounceToContinue: Bool
    let pronounceSucceeded: Bool
    @ObservedObject var speech: SpeechService
    let onListen: () -> Void
    let onMicTap: () -> Void
    let onContinue: () -> Void

    @State private var pulse = false

    var body: some View {
        ZStack {
            Color(hex: 0x1E293B).opacity(0.38)
                .ignoresSafeArea()
                .onTapGesture {
                    if !pronounceToContinue || pronounceSucceeded {
                        onContinue()
                    }
                }

            VStack(spacing: 10) {
                Text(badgeText)
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 5)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: 0x34D399), Color(hex: 0x10B981)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(Capsule())

                WordArtView(artKey: word.artKey)
                    .frame(width: 136, height: 136)
                    .padding(8)
                    .background(Color(hex: 0xF8FAFC))
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color(hex: 0xE2E8F0), lineWidth: 2.5)
                    )

                Text(word.pinyin)
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(hex: 0xE11D48))

                Text(word.hanzi)
                    .font(.system(size: 42, weight: .bold))
                    .foregroundColor(Color(hex: 0x0F172A))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text(word.english)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: 0x68738F))

                if pronounceToContinue && speech.uiState != .hidden {
                    pronounceStatusBox
                }

                HStack(spacing: 10) {
                    Button(action: onListen) {
                        Text(pronounceToContinue ? "🔊 Listen" : "🔊 Listen Again")
                            .font(.system(size: 15, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                LinearGradient(
                                    colors: [Color(hex: 0x38BDF8), Color(hex: 0x0284C7)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .shadow(color: Color(hex: 0x0369A1).opacity(0.35), radius: 4, y: 2)
                    }

                    Button(action: onContinue) {
                        let isPrimary = !pronounceToContinue || pronounceSucceeded || speech.uiState == .unsupported
                        Text(isPrimary ? "Continue ▶" : "Skip ▶")
                            .font(.system(size: 15, weight: .heavy, design: .rounded))
                            .foregroundColor(isPrimary ? .white : Color(hex: 0x273046))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                Group {
                                    if isPrimary {
                                        LinearGradient(
                                            colors: [Color(hex: 0xFF6B8B), Color(hex: 0xF43F5E)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    } else {
                                        Color.white
                                    }
                                }
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(isPrimary ? Color.clear : Color(hex: 0xDCE3F0), lineWidth: 2)
                            )
                            .shadow(
                                color: isPrimary ? Color(hex: 0xBE123C).opacity(0.3) : Color.black.opacity(0.06),
                                radius: 4,
                                y: 2
                            )
                    }
                }
                .padding(.top, 2)
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 20)
            .frame(maxWidth: 360)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .stroke(Color(hex: 0xFDE68A), lineWidth: 5)
            )
            .shadow(color: Color(hex: 0x1E293B).opacity(0.28), radius: 24, y: 12)
            .padding(20)
            .transition(.scale(scale: 0.88).combined(with: .opacity))
        }
    }

    private var pronounceStatusBox: some View {
        let style = boxStyle(for: speech.uiState)
        return Button(action: onMicTap) {
            HStack(spacing: 12) {
                ZStack {
                    if speech.uiState == .listening {
                        Circle()
                            .stroke(Color(hex: 0x6366F1).opacity(0.45), lineWidth: 3)
                            .frame(width: 44, height: 44)
                            .scaleEffect(pulse ? 1.32 : 1.0)
                            .opacity(pulse ? 0.0 : 0.8)
                            .animation(.easeOut(duration: 1.25).repeatForever(autoreverses: false), value: pulse)
                    }

                    Circle()
                        .fill(
                            LinearGradient(colors: style.orbColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 42, height: 42)
                        .overlay {
                            Text(speech.orbSymbol)
                                .font(.system(size: 19))
                        }
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(speech.promptText)
                        .font(.system(size: 14.5, weight: .black, design: .rounded))
                        .foregroundColor(style.promptColor)
                        .multilineTextAlignment(.leading)

                    Text(speech.heardText)
                        .font(.system(size: 12.5, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: 0x68738F))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(style.bg)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(style.border, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .onAppear { pulse = true }
    }

    private struct BoxStyle {
        let bg: Color
        let border: Color
        let orbColors: [Color]
        let promptColor: Color
    }

    private func boxStyle(for state: PronunciationUIState) -> BoxStyle {
        switch state {
        case .listening:
            return BoxStyle(
                bg: Color(hex: 0xEEF2FF),
                border: Color(hex: 0xA5B4FC),
                orbColors: [Color(hex: 0x6366F1), Color(hex: 0xEC4899)],
                promptColor: Color(hex: 0x273046)
            )
        case .speakingHint:
            return BoxStyle(
                bg: Color(hex: 0xE0F2FE),
                border: Color(hex: 0x7DD3FC),
                orbColors: [Color(hex: 0x38BDF8), Color(hex: 0x0284C7)],
                promptColor: Color(hex: 0x273046)
            )
        case .idle:
            return BoxStyle(
                bg: Color(hex: 0xFFFBEB),
                border: Color(hex: 0xFCD34D),
                orbColors: [Color(hex: 0xFBBF24), Color(hex: 0xF59E0B)],
                promptColor: Color(hex: 0x273046)
            )
        case .success:
            return BoxStyle(
                bg: Color(hex: 0xECFDF5),
                border: Color(hex: 0x34D399),
                orbColors: [Color(hex: 0x34D399), Color(hex: 0x10B981)],
                promptColor: Color(hex: 0x047857)
            )
        case .unsupported, .hidden:
            return BoxStyle(
                bg: Color(hex: 0xF8FAFC),
                border: Color(hex: 0xCBD5E1),
                orbColors: [Color(hex: 0x94A3B8), Color(hex: 0x64748B)],
                promptColor: Color(hex: 0x273046)
            )
        }
    }
}
