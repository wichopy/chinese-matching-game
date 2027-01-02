import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = GameViewModel()
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        ZStack {
            backgroundDecor

            VStack(spacing: 8) {
                headerBar
                controlsBar

                if viewModel.core.playerCount == 2 {
                    turnBanner
                }

                boardGrid
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(.horizontal, sizeClass == .regular ? 18 : 10)
            .padding(.top, 6)
            .padding(.bottom, 10)

            if let popupWord = viewModel.activePopupWord {
                MatchPopupView(
                    word: popupWord,
                    badgeText: matchBadgeText,
                    pronounceToContinue: viewModel.pronounceToContinue,
                    pronounceSucceeded: viewModel.popupPronounceSucceeded,
                    speech: viewModel.speech,
                    onListen: { viewModel.tapListenHint() },
                    onMicTap: { viewModel.tapMicRetry() },
                    onContinue: { viewModel.closeMatchPopup() }
                )
                .zIndex(50)
            }

            if viewModel.showWinModal {
                WinModalView(
                    core: viewModel.core,
                    onPlayAgain: { viewModel.startNewGame() },
                    onReviewWords: {
                        viewModel.showWinModal = false
                        viewModel.showStudySheet = true
                    }
                )
                .zIndex(60)
            }

            if viewModel.showConfetti {
                ConfettiView()
                    .zIndex(70)
            }

            if let toast = viewModel.toastMessage {
                VStack {
                    Spacer()
                    Text(toast)
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background(Color(hex: 0x1E293B).opacity(0.92))
                        .clipShape(Capsule())
                        .padding(.bottom, 14)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                .zIndex(80)
                .allowsHitTesting(false)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.toastMessage)
        .animation(.spring(response: 0.32, dampingFraction: 0.85), value: viewModel.activePopupWord?.id)
        .sheet(isPresented: $viewModel.showStudySheet) {
            StudyFlashcardsView(viewModel: viewModel)
        }
    }

    // MARK: - Background

    private var backgroundDecor: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0xFFF6EA), Color(hex: 0xF8F1FF), Color(hex: 0xEEF6FF)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color(hex: 0xFFD8C2).opacity(0.35))
                .frame(width: 240, height: 240)
                .offset(x: -140, y: -320)

            Circle()
                .fill(Color(hex: 0xC7E6FF).opacity(0.35))
                .frame(width: 260, height: 260)
                .offset(x: 150, y: 340)

            Circle()
                .fill(Color(hex: 0xFDE68A).opacity(0.30))
                .frame(width: 140, height: 140)
                .offset(x: 150, y: -80)
        }
        .allowsHitTesting(false)
    }

    // MARK: - Header

    private var headerBar: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                HStack(spacing: 8) {
                    Text("字")
                        .font(.system(size: 19, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .frame(width: 36, height: 36)
                        .background(
                            LinearGradient(
                                colors: [Color(hex: 0xFF5D7D), Color(hex: 0xFF9F43)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                        .shadow(color: Color(hex: 0xFF5D7D).opacity(0.3), radius: 5, y: 2)

                    VStack(alignment: .leading, spacing: 0) {
                        Text("百字百词配对")
                            .font(.system(size: 16, weight: .black, design: .rounded))
                            .foregroundColor(Color(hex: 0x273046))
                        if sizeClass == .regular {
                            Text("Chinese 100-Word Memory Match")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundColor(Color(hex: 0x68738F))
                        }
                    }
                }

                Spacer(minLength: 4)

                statsPills

                if sizeClass == .regular {
                    actionButtons
                }
            }

            if sizeClass != .regular {
                actionButtons
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(Color.white.opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white, lineWidth: 2)
        )
        .shadow(color: Color(hex: 0x273046).opacity(0.08), radius: 12, y: 4)
    }

    @ViewBuilder
    private var statsPills: some View {
        HStack(spacing: 5) {
            if viewModel.core.playerCount == 1 {
                statPill("🃏 \(viewModel.core.matchedPairs)/\(viewModel.core.totalPairs)")
                statPill("👆 \(viewModel.core.moves)")
            } else {
                statPill(
                    "🐰 \(viewModel.core.scores[1, default: 0])",
                    bg: Color(hex: 0xFFF0F4),
                    fg: Color(hex: 0xC9375D),
                    highlighted: viewModel.core.currentPlayer == 1
                )
                statPill(
                    "🐻 \(viewModel.core.scores[2, default: 0])",
                    bg: Color(hex: 0xEEF7FF),
                    fg: Color(hex: 0x2267B5),
                    highlighted: viewModel.core.currentPlayer == 2
                )
            }
        }
    }

    private func statPill(
        _ text: String,
        bg: Color = Color(hex: 0xF1F5FB),
        fg: Color = Color(hex: 0x273046),
        highlighted: Bool = false
    ) -> some View {
        Text(text)
            .font(.system(size: 13, weight: .heavy, design: .rounded))
            .foregroundColor(fg)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(bg)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(highlighted ? fg : Color.clear, lineWidth: 2))
    }

    private var actionButtons: some View {
        HStack(spacing: 6) {
            headerButton("📚 100", colors: [Color(hex: 0x38BDF8), Color(hex: 0x0284C7)], fg: .white) {
                viewModel.showStudySheet = true
            }
            headerButton("👀 Peek", colors: [Color(hex: 0xFCD34D), Color(hex: 0xF59E0B)], fg: Color(hex: 0x5C3400)) {
                viewModel.triggerPeek()
            }
            headerButton("🔀 New", colors: [Color(hex: 0xFF6B8B), Color(hex: 0xF43F5E)], fg: .white) {
                viewModel.startNewGame()
            }
            Button {
                viewModel.toggleSound()
            } label: {
                Text(viewModel.soundEnabled ? "🔊" : "🔇")
                    .font(.system(size: 15))
                    .frame(width: 34, height: 32)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .stroke(Color(hex: 0xE5EBF6), lineWidth: 1.5)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(viewModel.soundEnabled ? "Mute sound" : "Unmute sound")
        }
    }

    private func headerButton(_ title: String, colors: [Color], fg: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundColor(fg)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom))
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                .shadow(color: colors.last?.opacity(0.28) ?? .clear, radius: 3, y: 2)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Controls Bar

    private var controlsBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                // Match mode
                segmentedBox {
                    ForEach(MatchMode.allCases) { mode in
                        segChip(
                            title: mode.shortLabel,
                            active: viewModel.core.matchMode == mode
                        ) {
                            viewModel.setMatchMode(mode)
                        }
                    }
                }

                // Say to Continue (Microphone pronunciation gate)
                toggleChip(
                    title: "🎤 Say to Continue",
                    isOn: viewModel.pronounceToContinue
                ) {
                    viewModel.togglePronounceToContinue()
                }

                // Word filter
                segmentedBox {
                    segChip(
                        title: "✗ Practice (\(viewModel.core.practiceCount))",
                        active: viewModel.core.filter == .practice,
                        activeColor: Color(hex: 0xEF4444)
                    ) {
                        viewModel.setFilter(.practice)
                    }
                    segChip(
                        title: "All",
                        active: viewModel.core.filter == .all
                    ) {
                        viewModel.setFilter(.all)
                    }
                    segChip(
                        title: "✓ Known (\(viewModel.core.knownCount))",
                        active: viewModel.core.filter == .known,
                        activeColor: Color(hex: 0x10B981)
                    ) {
                        viewModel.setFilter(.known)
                    }
                }

                // Topic menu
                topicMenu

                // Pairs
                segmentedBox {
                    ForEach([6, 8, 12], id: \.self) { count in
                        segChip(
                            title: "\(count) Pairs",
                            active: viewModel.core.pairCount == count
                        ) {
                            viewModel.setPairCount(count)
                        }
                    }
                }

                // Players
                segmentedBox {
                    segChip(title: "👤 1P", active: viewModel.core.playerCount == 1) {
                        viewModel.setPlayerCount(1)
                    }
                    segChip(title: "👥 2P", active: viewModel.core.playerCount == 2) {
                        viewModel.setPlayerCount(2)
                    }
                }

                // Text display
                segmentedBox {
                    ForEach(TextDisplayMode.allCases) { display in
                        segChip(
                            title: display.label,
                            active: viewModel.core.textDisplay == display
                        ) {
                            viewModel.setTextDisplay(display)
                        }
                    }
                }
                .opacity(viewModel.core.matchMode == .hanziPinyin ? 0.45 : 1.0)

                // Read on Flip
                toggleChip(
                    title: "🗣️ Read on Flip",
                    isOn: viewModel.speakOnFlip
                ) {
                    viewModel.toggleSpeakOnFlip()
                }
            }
            .padding(.horizontal, 2)
            .padding(.vertical, 2)
        }
    }

    private var topicMenu: some View {
        let activeTopic: WordTopic? = {
            if case .topic(let t) = viewModel.core.filter { return t }
            return nil
        }()

        return Menu {
            Button("All Topics") {
                viewModel.setFilter(.practice)
            }
            Divider()
            ForEach(WordTopic.allCases) { topic in
                Button("\(topic.icon) \(topic.title) (\(WordCatalog.count(for: topic)))") {
                    viewModel.setFilter(.topic(topic))
                }
            }
        } label: {
            Text(activeTopic.map { "\($0.icon) \($0.title)" } ?? "🏷️ Topic ▾")
                .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                .foregroundColor(activeTopic != nil ? Color(hex: 0x1D4ED8) : Color(hex: 0x273046))
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(activeTopic != nil ? Color(hex: 0xEFF6FF) : Color.white.opacity(0.9))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(activeTopic != nil ? Color(hex: 0x3B82F6) : Color(hex: 0xE2E8F4), lineWidth: 1.5)
                )
        }
    }

    private func segmentedBox<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        HStack(spacing: 3) {
            content()
        }
        .padding(3)
        .background(Color.white.opacity(0.85))
        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .stroke(Color.white, lineWidth: 1.5)
        )
        .shadow(color: Color(hex: 0x273046).opacity(0.06), radius: 5, y: 2)
    }

    private func segChip(
        title: String,
        active: Bool,
        activeColor: Color = Color(hex: 0x273046),
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                .foregroundColor(active ? .white : Color(hex: 0x68738F))
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(active ? activeColor : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func toggleChip(title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                .foregroundColor(isOn ? Color(hex: 0x4338CA) : Color(hex: 0x68738F))
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(isOn ? Color(hex: 0xEEF2FF) : Color.white.opacity(0.88))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(isOn ? Color(hex: 0xA5B4FC) : Color(hex: 0xE2E8F4), lineWidth: 1.5)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Turn Banner

    private var turnBanner: some View {
        let isP1 = viewModel.core.currentPlayer == 1
        return Text(isP1 ? "🐰 Player 1's Turn!" : "🐻 Player 2's Turn!")
            .font(.system(size: 14, weight: .black, design: .rounded))
            .foregroundColor(isP1 ? Color(hex: 0xB82952) : Color(hex: 0x1D5CA3))
            .padding(.horizontal, 16)
            .padding(.vertical, 5)
            .background(isP1 ? Color(hex: 0xFFE3EC) : Color(hex: 0xDFF1FF))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(isP1 ? Color(hex: 0xFFB3C8) : Color(hex: 0x9FD4FF), lineWidth: 2))
    }

    // MARK: - Board Grid

    private var boardGrid: some View {
        GeometryReader { geo in
            let total = max(2, viewModel.core.deck.count)
            let actualPairs = total / 2
            let isPortrait = geo.size.height >= geo.size.width

            let cols: Int = {
                if actualPairs <= 6 {
                    return isPortrait && geo.size.width < 580 ? 3 : 4
                } else if actualPairs <= 8 {
                    return 4
                } else {
                    return isPortrait && geo.size.width < 680 ? 4 : 6
                }
            }()
            let rows = Int(ceil(Double(total) / Double(cols)))
            let gap: CGFloat = geo.size.width < 560 ? 8 : 12

            let maxW = (geo.size.width - gap * CGFloat(cols - 1)) / CGFloat(cols)
            let maxH = (geo.size.height - gap * CGFloat(rows - 1)) / CGFloat(rows)
            let cap: CGFloat = actualPairs <= 6 ? 176 : 154
            let cardSide = max(62, floor(min(maxW, maxH, cap)))

            let gridColumns = Array(repeating: GridItem(.fixed(cardSide), spacing: gap), count: cols)

            LazyVGrid(columns: gridColumns, spacing: gap) {
                ForEach(Array(viewModel.core.deck.enumerated()), id: \.element.id) { index, card in
                    CardTileView(
                        card: card,
                        textDisplay: viewModel.core.textDisplay,
                        isPeeking: viewModel.isPeeking,
                        onTap: { viewModel.tapCard(at: index) }
                    )
                    .frame(width: cardSide, height: cardSide)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
    }

    private var matchBadgeText: String {
        if viewModel.core.playerCount == 2 {
            return viewModel.core.currentPlayer == 1
                ? "🐰 Player 1 Match! Go Again!"
                : "🐻 Player 2 Match! Go Again!"
        }
        return "✨ 配对成功! Match!"
    }
}
