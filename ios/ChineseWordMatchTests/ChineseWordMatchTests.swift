import XCTest
@testable import ChineseWordMatch

final class ChineseWordMatchTests: XCTestCase {
    func testZeroInitialStateForBrandNewInstall() {
        let suiteName = "ChineseWordMatchTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = MasteryStore(defaults: defaults)
        let known = store.loadKnownIDs()
        XCTAssertTrue(known.isEmpty, "iOS release must start with 0 known words")
        XCTAssertTrue(store.loadPronounceToContinue(), "Say to Continue should default to ON")

        var core = GameCore(knownWordIDs: known)
        XCTAssertEqual(core.knownCount, 0)
        XCTAssertEqual(core.practiceCount, 100)
        XCTAssertEqual(core.wordPool().count, 100)

        core.startNewGame(shuffled: false)
        XCTAssertEqual(core.deck.count, 12)
        XCTAssertEqual(core.totalPairs, 6)
    }

    func testCatalogHas100UniqueWords() {
        XCTAssertEqual(WordCatalog.allWords.count, 100)
        let ids = Set(WordCatalog.allWords.map(\.id))
        XCTAssertEqual(ids.count, 100)
        for word in WordCatalog.allWords {
            XCTAssertFalse(word.hanzi.isEmpty)
            XCTAssertFalse(word.pinyin.isEmpty)
            XCTAssertFalse(word.english.isEmpty)
            XCTAssertTrue(PronunciationMatcher.matches(word.hanzi, target: word), "Exact match failed for \(word.hanzi)")
        }
    }

    func testPronunciationMatcherHomophonesAndVariants() {
        let byHanzi = Dictionary(uniqueKeysWithValues: WordCatalog.allWords.map { ($0.hanzi, $0) })

        let positiveCases: [(String, String)] = [
            ("眼睛", "眼镜"), ("眼睛", "严禁"),
            ("睡觉", "水饺"), ("睡觉", "睡覺"),
            ("火车", "货车"), ("北京", "背景"),
            ("老师", "老是"), ("老师", "老師"),
            ("哪里", "那里"), ("西兰花", "西蓝花"),
            ("十点半", "10点半"), ("十点半", "10:30"), ("十点半", "十點半"),
            ("有点儿", "有点"), ("有点儿", "有一点"),
            ("牙疼", "牙痛"), ("肚子疼", "肚子痛"),
            ("书", "树"), ("书", "書"),
            ("甜", "天"), ("汤", "糖"), ("渴", "可"),
            ("小猫", "这是小猫！"), ("小猫", "小貓"),
            ("打乒乓球", "乒乓球"), ("欢迎来", "欢饮来"),
            ("果汁", "果子"), ("紫色", "纸色")
        ]
        for (targetHanzi, spoken) in positiveCases {
            let word = try! XCTUnwrap(byHanzi[targetHanzi])
            XCTAssertTrue(
                PronunciationMatcher.matches(spoken, target: word),
                "Expected '\(spoken)' to match '\(targetHanzi)'"
            )
        }

        let negativeCases: [(String, String)] = [
            ("小猫", "小狗"), ("红色", "蓝色"), ("书", "笔"),
            ("甜", "辣"), ("北京", "上海"), ("上午", "下午"),
            ("上面", "下面"), ("饿", "渴"), ("西瓜", "黄瓜")
        ]
        for (targetHanzi, spoken) in negativeCases {
            let word = try! XCTUnwrap(byHanzi[targetHanzi])
            XCTAssertFalse(
                PronunciationMatcher.matches(spoken, target: word),
                "Expected '\(spoken)' NOT to match '\(targetHanzi)'"
            )
        }
    }

    func testGameCoreMatchAndTwoPlayerScoring() {
        var core = GameCore(knownWordIDs: [])
        core.pairCount = 2
        core.playerCount = 2
        core.matchMode = .wordPic
        core.startNewGame(shuffled: false)

        // Deck is [word0, pic0, word1, pic1]
        XCTAssertEqual(core.deck.count, 4)

        // Mismatch switches turn to player 2
        let f1 = core.tapCard(at: 0)
        if case .firstCard = f1 {} else { XCTFail("Expected firstCard") }
        let f2 = core.tapCard(at: 2)
        if case .mismatched = f2 {} else { XCTFail("Expected mismatched") }
        XCTAssertEqual(core.currentPlayer, 2)
        core.clearMismatch()

        // Match awards point to player 2 and keeps turn
        _ = core.tapCard(at: 0)
        let match1 = core.tapCard(at: 1)
        if case .matched(let w, _, _) = match1 {
            XCTAssertEqual(w.id, core.deck[0].word.id)
        } else {
            XCTFail("Expected matched")
        }
        XCTAssertEqual(core.scores[2], 1)
        XCTAssertEqual(core.currentPlayer, 2)
        XCTAssertFalse(core.isWon)

        // Match second pair -> win
        _ = core.tapCard(at: 2)
        _ = core.tapCard(at: 3)
        XCTAssertTrue(core.isWon)
    }

    func testMasteryStoreRoundTripAndReset() {
        let suiteName = "ChineseWordMatchTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = MasteryStore(defaults: defaults)
        XCTAssertEqual(store.loadKnownIDs(), [])

        store.saveKnownIDs([1, 5, 30])
        XCTAssertEqual(store.loadKnownIDs(), [1, 5, 30])

        store.resetKnownIDs()
        XCTAssertEqual(store.loadKnownIDs(), [])
    }
}
