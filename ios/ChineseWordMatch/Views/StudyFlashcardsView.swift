import SwiftUI

struct StudyFlashcardsView: View {
    @ObservedObject var viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss

    enum StudyFilter: String, CaseIterable {
        case all = "All"
        case practice = "Practice"
        case known = "Known"
    }

    @State private var studyFilter: StudyFilter = .all
    @State private var showResetAlert: Bool = false

    private var filteredWords: [VocabWord] {
        switch studyFilter {
        case .all:
            return WordCatalog.allWords
        case .practice:
            return WordCatalog.allWords.filter { !viewModel.isWordKnown($0) }
        case .known:
            return WordCatalog.allWords.filter { viewModel.isWordKnown($0) }
        }
    }

    private let columns = [
        GridItem(.adaptive(minimum: 132, maximum: 175), spacing: 10)
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 10) {
                HStack(spacing: 8) {
                    Picker("Filter", selection: $studyFilter) {
                        Text("All (100)").tag(StudyFilter.all)
                        Text("✗ Practice (\(viewModel.core.practiceCount))").tag(StudyFilter.practice)
                        Text("✓ Known (\(viewModel.core.knownCount))").tag(StudyFilter.known)
                    }
                    .pickerStyle(.segmented)
                }
                .padding(.horizontal, 14)
                .padding(.top, 4)

                Text("Tap a card to hear Mandarin • Tap ✓/✗ to track mastery")
                    .font(.system(size: 12.5, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: 0x68738F))

                if filteredWords.isEmpty {
                    Spacer()
                    VStack(spacing: 8) {
                        Text(studyFilter == .known ? "🌱" : "🎉")
                            .font(.system(size: 46))
                        Text(studyFilter == .known ? "No words marked Known yet!" : "All 100 words mastered!")
                            .font(.system(size: 17, weight: .black, design: .rounded))
                            .foregroundColor(Color(hex: 0x273046))
                        Text(studyFilter == .known
                             ? "Tap ✗ on any word card to mark it Known as you learn."
                             : "Amazing job learning all 100 Chinese words!")
                            .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(hex: 0x68738F))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 28)
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 10) {
                            ForEach(filteredWords) { word in
                                flashcardTile(word)
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.bottom, 20)
                    }
                }
            }
            .background(Color(hex: 0xFFF9F3).ignoresSafeArea())
            .navigationTitle("📚 百字百词 Flashcards")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if viewModel.core.knownCount > 0 {
                        Button("Reset") {
                            showResetAlert = true
                        }
                        .foregroundColor(Color(hex: 0xEF4444))
                        .fontWeight(.bold)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.bold)
                }
            }
            .alert("Reset all progress?", isPresented: $showResetAlert) {
                Button("Reset to 0 Known", role: .destructive) {
                    viewModel.resetAllProgress()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This marks all 100 words as Practice (0 Known).")
            }
        }
    }

    private func flashcardTile(_ word: VocabWord) -> some View {
        let known = viewModel.isWordKnown(word)
        return ZStack(alignment: .topTrailing) {
            Button {
                viewModel.speakFlashcard(word)
            } label: {
                VStack(spacing: 4) {
                    WordArtView(artKey: word.artKey)
                        .frame(width: 66, height: 66)
                        .padding(.top, 4)

                    Text(word.pinyin)
                        .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                        .foregroundColor(Color(hex: 0xE11D48))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    Text(word.hanzi)
                        .font(.system(size: 21, weight: .bold))
                        .foregroundColor(Color(hex: 0x0F172A))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    Text(word.english)
                        .font(.system(size: 11.5, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: 0x68738F))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(known ? Color(hex: 0xF0FDF9) : Color(hex: 0xFFFDF9))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(known ? Color(hex: 0xA7F3D0) : Color(hex: 0xE5EBF6), lineWidth: 2)
                )
            }
            .buttonStyle(.plain)

            Button {
                viewModel.toggleKnown(word)
            } label: {
                Text(known ? "✓" : "✗")
                    .font(.system(size: 12, weight: .black))
                    .foregroundColor(known ? .white : Color(hex: 0xDC2626))
                    .frame(width: 26, height: 26)
                    .background(known ? Color(hex: 0x10B981) : Color(hex: 0xFEE2E2))
                    .clipShape(Circle())
            }
            .padding(6)
            .accessibilityLabel(known ? "Mark \(word.hanzi) as practice" : "Mark \(word.hanzi) as known")
        }
    }
}
