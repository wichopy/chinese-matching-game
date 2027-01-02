import SwiftUI

struct CardTileView: View {
    let card: MemoryCard
    let textDisplay: TextDisplayMode
    let isPeeking: Bool
    let onTap: () -> Void

    private var isFaceUp: Bool {
        card.isFlipped || card.isMatched || isPeeking
    }

    var body: some View {
        Button(action: onTap) {
            GeometryReader { geo in
                let side = min(geo.size.width, geo.size.height)
                let corner = max(12, min(22, side * 0.14))

                ZStack {
                    cardBack(side: side, corner: corner)
                        .opacity(isFaceUp ? 0 : 1)
                        .rotation3DEffect(
                            .degrees(isFaceUp ? 180 : 0),
                            axis: (x: 0, y: 1, z: 0),
                            perspective: 0.55
                        )

                    cardFront(side: side, corner: corner)
                        .opacity(isFaceUp ? 1 : 0)
                        .rotation3DEffect(
                            .degrees(isFaceUp ? 0 : -180),
                            axis: (x: 0, y: 1, z: 0),
                            perspective: 0.55
                        )
                }
                .overlay(alignment: .topTrailing) {
                    if card.isMatched {
                        Text("🔊")
                            .font(.system(size: max(9, side * 0.12)))
                            .frame(width: max(18, side * 0.21), height: max(18, side * 0.21))
                            .background(
                                LinearGradient(
                                    colors: [Color(hex: 0x34D399), Color(hex: 0x0D9488)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(Circle())
                            .shadow(color: Color(hex: 0x0D9488).opacity(0.35), radius: 4, y: 2)
                            .offset(x: 4, y: -4)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .scaleEffect(card.isMatched ? 1.0 : 1.0)
                .offset(x: card.isWrong ? -5 : 0)
                .animation(
                    card.isWrong
                        ? .default.repeatCount(3, autoreverses: true).speed(6)
                        : .spring(response: 0.42, dampingFraction: 0.78),
                    value: card.isWrong
                )
                .animation(.spring(response: 0.44, dampingFraction: 0.8), value: isFaceUp)
                .animation(.spring(response: 0.32, dampingFraction: 0.65), value: card.isMatched)
            }
        }
        .buttonStyle(.plain)
        .aspectRatio(1, contentMode: .fit)
        .accessibilityLabel(isFaceUp ? "\(card.word.hanzi), \(card.word.english)" : "Face-down card")
    }

    private func cardBack(side: CGFloat, corner: CGFloat) -> some View {
        let gradient: [Color] = {
            switch card.kind {
            case .pic:
                return [Color(hex: 0x38BDF8), Color(hex: 0x6366F1)]
            case .pinyinOnly:
                return [Color(hex: 0xA855F7), Color(hex: 0xEC4899)]
            case .word, .hanziOnly:
                return [Color(hex: 0xFF7A8A), Color(hex: 0xFF9F43)]
            }
        }()

        let emblem: String = {
            switch card.kind {
            case .pic: return "🖼️"
            case .pinyinOnly: return "拼"
            case .word, .hanziOnly: return "字"
            }
        }()

        let emblemColor: Color = {
            switch card.kind {
            case .pic: return Color(hex: 0x2563EB)
            case .pinyinOnly: return Color(hex: 0x9333EA)
            case .word, .hanziOnly: return Color(hex: 0xE11D48)
            }
        }()

        return RoundedRectangle(cornerRadius: corner, style: .continuous)
            .fill(Color.white)
            .shadow(color: Color(hex: 0x273046).opacity(0.12), radius: 7, y: 4)
            .overlay {
                RoundedRectangle(cornerRadius: corner * 0.68, style: .continuous)
                    .fill(
                        LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .overlay {
                        Circle()
                            .fill(Color.white.opacity(0.94))
                            .frame(width: side * 0.44, height: side * 0.44)
                            .shadow(color: Color.black.opacity(0.12), radius: 4, y: 2)
                            .overlay {
                                Text(emblem)
                                    .font(.system(size: side * 0.21, weight: .black, design: .rounded))
                                    .foregroundColor(emblemColor)
                            }
                    }
                    .padding(side * 0.065)
            }
    }

    private func cardFront(side: CGFloat, corner: CGFloat) -> some View {
        let matchedBorder = card.isMatched ? Color(hex: 0x14B8A6).opacity(0.75) : Color.clear

        return RoundedRectangle(cornerRadius: corner, style: .continuous)
            .fill(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .stroke(matchedBorder, lineWidth: card.isMatched ? 3 : 0)
            )
            .shadow(
                color: card.isMatched
                    ? Color(hex: 0x14B8A6).opacity(0.28)
                    : Color(hex: 0x273046).opacity(0.12),
                radius: 7,
                y: 4
            )
            .overlay {
                Group {
                    if card.kind == .pic {
                        picFront(side: side, corner: corner)
                    } else {
                        wordFront(side: side, corner: corner)
                    }
                }
                .padding(side * 0.065)
            }
    }

    private func picFront(side: CGFloat, corner: CGFloat) -> some View {
        VStack(spacing: side * 0.02) {
            WordArtView(artKey: card.word.artKey)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            Text(card.word.english)
                .font(.system(size: max(9, side * 0.095), weight: .bold, design: .rounded))
                .foregroundColor(Color(hex: 0x64748B))
                .lineLimit(1)
                .minimumScaleFactor(0.65)
        }
        .padding(side * 0.04)
        .background(Color(hex: 0xF8FAFC))
        .clipShape(RoundedRectangle(cornerRadius: corner * 0.62, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: corner * 0.62, style: .continuous)
                .stroke(Color(hex: 0xE2E8F0), lineWidth: 1.5)
        )
    }

    private func wordFront(side: CGFloat, corner: CGFloat) -> some View {
        let effectiveMode: TextDisplayMode = {
            switch card.kind {
            case .hanziOnly: return .hanzi
            case .pinyinOnly: return .pinyin
            case .word, .pic: return textDisplay
            }
        }()

        let isPinyinOnly = effectiveMode == .pinyin
        let isHanziOnly = effectiveMode == .hanzi
        let charCount = card.word.hanzi.count
        let hanziScale: CGFloat = {
            let base: CGFloat = isHanziOnly ? 0.30 : 0.25
            if charCount >= 4 { return base * 0.66 }
            if charCount == 3 { return base * 0.80 }
            return base
        }()
        let pinyinScale: CGFloat = isPinyinOnly
            ? (card.word.pinyin.count >= 12 ? 0.145 : 0.18)
            : 0.115

        return VStack(spacing: side * 0.03) {
            if !isHanziOnly {
                Text(card.word.pinyin)
                    .font(.system(size: max(10, side * pinyinScale), weight: .heavy, design: .rounded))
                    .foregroundColor(isPinyinOnly ? Color(hex: 0x7E22CE) : Color(hex: 0xE11D48))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.65)
            }
            if !isPinyinOnly {
                Text(card.word.hanzi)
                    .font(.system(size: max(16, side * hanziScale), weight: .bold))
                    .foregroundColor(Color(hex: 0x1E293B))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
        .padding(side * 0.05)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: isPinyinOnly
                    ? [Color(hex: 0xFDF4FF), Color(hex: 0xFAE8FF)]
                    : [Color(hex: 0xFFFDF9), Color(hex: 0xFFF6EC)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: corner * 0.62, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: corner * 0.62, style: .continuous)
                .stroke(isPinyinOnly ? Color(hex: 0xE9D5FF) : Color(hex: 0xFDE6C4), lineWidth: 1.5)
        )
    }
}
