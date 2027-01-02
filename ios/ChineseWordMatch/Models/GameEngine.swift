import Foundation

public enum MatchMode: String, CaseIterable, Identifiable, Sendable {
    case wordPic = "word-pic"
    case wordWord = "word-word"
    case hanziPinyin = "hanzi-pinyin"

    public var id: String { rawValue }

    public var shortLabel: String {
        switch self {
        case .wordPic: return "字↔图"
        case .wordWord: return "字↔字"
        case .hanziPinyin: return "字↔拼"
        }
    }

    public var subtitle: String {
        switch self {
        case .wordPic: return "Word & Pic"
        case .wordWord: return "Word & Word"
        case .hanziPinyin: return "Hanzi & Pinyin"
        }
    }
}

public enum WordFilter: Equatable, Sendable {
    case practice
    case all
    case known
    case topic(WordTopic)
}

public enum TextDisplayMode: String, CaseIterable, Identifiable, Sendable {
    case both
    case hanzi
    case pinyin

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .both: return "汉字+拼音"
        case .hanzi: return "仅汉字"
        case .pinyin: return "仅拼音"
        }
    }
}

public enum CardKind: Equatable, Sendable {
    case word
    case pic
    case hanziOnly
    case pinyinOnly
}

public struct MemoryCard: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let word: VocabWord
    public let kind: CardKind
    public var isFlipped: Bool = false
    public var isMatched: Bool = false
    public var isWrong: Bool = false

    public init(id: UUID = UUID(), word: VocabWord, kind: CardKind) {
        self.id = id
        self.word = word
        self.kind = kind
    }
}

public final class MasteryStore {
    public static let knownIDsKey = "chinese_word_match_known_ids_v1"
    public static let pronounceGateKey = "chinese_word_match_pronounce_gate_v1"

    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// 0 initial state: brand new installs start with zero known words (0/100 mastered).
    public func loadKnownIDs() -> Set<Int> {
        let arr = defaults.array(forKey: Self.knownIDsKey) as? [Int] ?? []
        return Set(arr)
    }

    public func saveKnownIDs(_ ids: Set<Int>) {
        defaults.set(Array(ids).sorted(), forKey: Self.knownIDsKey)
    }

    public func resetKnownIDs() {
        defaults.removeObject(forKey: Self.knownIDsKey)
    }

    /// Say-to-Continue defaults to ON so the match summary stays open until pronounced.
    public func loadPronounceToContinue() -> Bool {
        if defaults.object(forKey: Self.pronounceGateKey) == nil {
            return true
        }
        return defaults.bool(forKey: Self.pronounceGateKey)
    }

    public func savePronounceToContinue(_ enabled: Bool) {
        defaults.set(enabled, forKey: Self.pronounceGateKey)
    }
}

public struct GameCore {
    public var matchMode: MatchMode = .wordPic
    public var filter: WordFilter = .practice
    public var pairCount: Int = 6
    public var playerCount: Int = 1
    public var textDisplay: TextDisplayMode = .both
    public var knownWordIDs: Set<Int> = []

    public var deck: [MemoryCard] = []
    public var flippedIndices: [Int] = []
    public var matchedPairs: Int = 0
    public var moves: Int = 0
    public var currentPlayer: Int = 1
    public var scores: [Int: Int] = [1: 0, 2: 0]

    public init(knownWordIDs: Set<Int> = []) {
        self.knownWordIDs = knownWordIDs
    }

    public var totalPairs: Int { deck.count / 2 }
    public var knownCount: Int { knownWordIDs.count }
    public var practiceCount: Int { WordCatalog.allWords.count - knownWordIDs.count }
    public var isWon: Bool { totalPairs > 0 && matchedPairs == totalPairs }

    public func wordPool() -> [VocabWord] {
        let all = WordCatalog.allWords
        switch filter {
        case .topic(let topic):
            return all.filter { $0.topic == topic }
        case .practice:
            let practice = all.filter { !knownWordIDs.contains($0.id) }
            return practice.count >= 2 ? practice : all
        case .known:
            let known = all.filter { knownWordIDs.contains($0.id) }
            return known.count >= 2 ? known : all
        case .all:
            return all
        }
    }

    public mutating func startNewGame(shuffled: Bool = true) {
        matchedPairs = 0
        moves = 0
        flippedIndices = []
        currentPlayer = 1
        scores = [1: 0, 2: 0]

        let pool = wordPool()
        let actualPairs = min(pairCount, pool.count)
        let chosen = Array((shuffled ? pool.shuffled() : pool).prefix(actualPairs))

        var cards: [MemoryCard] = []
        for word in chosen {
            switch matchMode {
            case .wordPic:
                cards.append(MemoryCard(word: word, kind: .word))
                cards.append(MemoryCard(word: word, kind: .pic))
            case .hanziPinyin:
                cards.append(MemoryCard(word: word, kind: .hanziOnly))
                cards.append(MemoryCard(word: word, kind: .pinyinOnly))
            case .wordWord:
                cards.append(MemoryCard(word: word, kind: .word))
                cards.append(MemoryCard(word: word, kind: .word))
            }
        }
        deck = shuffled ? cards.shuffled() : cards
    }

    public enum FlipOutcome: Equatable {
        case ignored
        case replayMatched(VocabWord)
        case firstCard(MemoryCard)
        case matched(VocabWord, Int, Int)
        case mismatched(Int, Int)
    }

    public mutating func tapCard(at index: Int) -> FlipOutcome {
        guard deck.indices.contains(index) else { return .ignored }
        if deck[index].isMatched {
            return .replayMatched(deck[index].word)
        }
        if flippedIndices.contains(index) || flippedIndices.count >= 2 {
            return .ignored
        }

        deck[index].isFlipped = true
        flippedIndices.append(index)

        if flippedIndices.count == 1 {
            return .firstCard(deck[index])
        }

        moves += 1
        let a = flippedIndices[0]
        let b = flippedIndices[1]

        if deck[a].word.id == deck[b].word.id {
            deck[a].isMatched = true
            deck[b].isMatched = true
            matchedPairs += 1
            if playerCount == 2 {
                scores[currentPlayer, default: 0] += 1
            }
            flippedIndices = []
            return .matched(deck[a].word, a, b)
        } else {
            if playerCount == 2 {
                currentPlayer = currentPlayer == 1 ? 2 : 1
            }
            return .mismatched(a, b)
        }
    }

    public mutating func markMismatchShake(first a: Int, second b: Int) {
        if deck.indices.contains(a) { deck[a].isWrong = true }
        if deck.indices.contains(b) { deck[b].isWrong = true }
    }

    public mutating func clearMismatch() {
        for idx in flippedIndices where deck.indices.contains(idx) {
            if !deck[idx].isMatched {
                deck[idx].isFlipped = false
                deck[idx].isWrong = false
            }
        }
        flippedIndices = []
    }

    public func starRating() -> Int {
        guard totalPairs > 0 else { return 3 }
        let ratio = Double(moves) / Double(totalPairs)
        if ratio <= 1.7 { return 3 }
        if ratio <= 2.4 { return 2 }
        return 1
    }
}
