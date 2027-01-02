import SwiftUI

struct WinModalView: View {
    let core: GameCore
    let onPlayAgain: () -> Void
    let onReviewWords: () -> Void

    private var starsText: String {
        if core.playerCount == 2 { return "🏆" }
        let stars = core.starRating()
        return String(repeating: "⭐", count: stars) + String(repeating: "☆", count: 3 - stars)
    }

    private var titleText: String {
        if core.playerCount == 1 {
            return "太棒了! Awesome! 🎉"
        }
        let s1 = core.scores[1, default: 0]
        let s2 = core.scores[2, default: 0]
        if s1 > s2 { return "🐰 Player 1 Wins!" }
        if s2 > s1 { return "🐻 Player 2 Wins!" }
        return "It's a Tie! 🤝"
    }

    private var subtitleText: String {
        if core.playerCount == 1 {
            return "You matched all \(core.totalPairs) Chinese words!"
        }
        return "Great Chinese reading practice!"
    }

    var body: some View {
        ZStack {
            Color(hex: 0x1E293B).opacity(0.45)
                .ignoresSafeArea()

            VStack(spacing: 14) {
                Text(starsText)
                    .font(.system(size: 40))

                Text(titleText)
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(Color(hex: 0x273046))
                    .multilineTextAlignment(.center)

                Text(subtitleText)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: 0x68738F))
                    .multilineTextAlignment(.center)

                HStack(spacing: 12) {
                    if core.playerCount == 1 {
                        statCard(value: "\(core.totalPairs)", label: "Words Matched")
                        statCard(value: "\(core.moves)", label: "Moves")
                    } else {
                        statCard(value: "🐰 \(core.scores[1, default: 0])", label: "Player 1")
                        statCard(value: "🐻 \(core.scores[2, default: 0])", label: "Player 2")
                    }
                }

                HStack(spacing: 10) {
                    Button(action: onPlayAgain) {
                        Text("🎮 Play Again")
                            .font(.system(size: 15, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 11)
                            .background(
                                LinearGradient(
                                    colors: [Color(hex: 0xFF6B8B), Color(hex: 0xF43F5E)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }

                    Button(action: onReviewWords) {
                        Text("📚 100 Words")
                            .font(.system(size: 15, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 11)
                            .background(
                                LinearGradient(
                                    colors: [Color(hex: 0x38BDF8), Color(hex: 0x0284C7)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
            }
            .padding(24)
            .frame(maxWidth: 400)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(Color(hex: 0xFFF3CD), lineWidth: 4)
            )
            .shadow(color: Color(hex: 0x1E293B).opacity(0.25), radius: 24, y: 12)
            .padding(20)
        }
    }

    private func statCard(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundColor(Color(hex: 0x273046))
            Text(label)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(Color(hex: 0x68738F))
        }
        .frame(minWidth: 112)
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(Color(hex: 0xF1F5FB))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
