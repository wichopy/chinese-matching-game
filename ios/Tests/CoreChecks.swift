import Foundation

@main
struct CoreChecks {
    static func check(_ condition: Bool, _ message: String) {
        if !condition {
            fputs("FAIL: \(message)\n", stderr)
            exit(1)
        }
    }

    static func main() {
        // 1) Verify 0 initial state
        let suiteName = "CoreChecks.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        let store = MasteryStore(defaults: defaults)
        check(store.loadKnownIDs().isEmpty, "New install must have 0 known words")
        check(store.loadPronounceToContinue() == true, "Say to Continue must default to ON")
        defaults.removePersistentDomain(forName: suiteName)

        // 2) Verify 100 words + self-matching
        check(WordCatalog.allWords.count == 100, "Catalog must have 100 words")
        check(Set(WordCatalog.allWords.map(\.id)).count == 100, "Word IDs must be unique")
        for w in WordCatalog.allWords {
            check(PronunciationMatcher.matches(w.hanzi, target: w), "Word \(w.hanzi) failed exact match")
        }

        // 3) Verify homophones, numerals, traditional Chinese, and non-collisions
        let byHanzi = Dictionary(uniqueKeysWithValues: WordCatalog.allWords.map { ($0.hanzi, $0) })
        let positives: [(String, String)] = [
            ("眼睛", "眼镜"), ("眼睛", "严禁"), ("睡觉", "水饺"), ("睡觉", "睡覺"),
            ("火车", "货车"), ("北京", "背景"), ("老师", "老是"), ("哪里", "那里"),
            ("西兰花", "西蓝花"), ("十点半", "10点半"), ("十点半", "10:30"),
            ("有点儿", "有点"), ("牙疼", "牙痛"), ("肚子疼", "肚子痛"),
            ("书", "树"), ("甜", "天"), ("汤", "糖"), ("渴", "可"),
            ("小猫", "这是小猫"), ("打乒乓球", "乒乓球"), ("欢迎来", "欢饮来"),
            ("果汁", "果子"), ("紫色", "纸色")
        ]
        for (t, s) in positives {
            check(PronunciationMatcher.matches(s, target: byHanzi[t]!), "Expected \(s) to match \(t)")
        }

        for target in WordCatalog.allWords where target.hanzi.count >= 2 {
            for other in WordCatalog.allWords where other.id != target.id {
                check(
                    !PronunciationMatcher.matches(other.hanzi, target: target),
                    "Unexpected cross-collision: \(other.hanzi) matched \(target.hanzi)"
                )
            }
        }

        // 4) Verify GameCore flow from 0 initial state
        var core = GameCore(knownWordIDs: [])
        check(core.knownCount == 0 && core.practiceCount == 100, "Initial counts must be 0 known / 100 practice")
        core.pairCount = 6
        core.startNewGame(shuffled: false)
        check(core.deck.count == 12, "6 pairs should create 12 cards")

        print("CoreChecks PASS: 100 words, 0 initial state, pronunciation matcher, and game engine verified.")
    }
}
