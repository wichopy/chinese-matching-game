import Foundation

public enum WordTopic: String, CaseIterable, Identifiable, Codable, Sendable {
    case colors
    case food
    case positions
    case animals
    case body
    case vehicles
    case actions
    case time
    case holidays
    case feelings
    case people
    case places

    public var id: String { rawValue }

    public var icon: String {
        switch self {
        case .colors: return "🎨"
        case .food: return "🍉"
        case .positions: return "📦"
        case .animals: return "🐱"
        case .body: return "👀"
        case .vehicles: return "🚗"
        case .actions: return "⚽"
        case .time: return "⏰"
        case .holidays: return "🎉"
        case .feelings: return "😊"
        case .people: return "👩‍🏫"
        case .places: return "🎡"
        }
    }

    public var title: String {
        switch self {
        case .colors: return "Colors"
        case .food: return "Food & Taste"
        case .positions: return "Positions"
        case .animals: return "Animals & Toys"
        case .body: return "Body & Health"
        case .vehicles: return "Vehicles"
        case .actions: return "Sports & Routine"
        case .time: return "Time & Days"
        case .holidays: return "Holidays"
        case .feelings: return "Feelings"
        case .people: return "People & School"
        case .places: return "Places & Cities"
        }
    }
}

public struct VocabWord: Identifiable, Hashable, Codable, Sendable {
    public let id: Int
    public let hanzi: String
    public let pinyin: String
    public let english: String
    public let topic: WordTopic
    public let artKey: String

    public init(id: Int, hanzi: String, pinyin: String, english: String, topic: WordTopic, artKey: String) {
        self.id = id
        self.hanzi = hanzi
        self.pinyin = pinyin
        self.english = english
        self.topic = topic
        self.artKey = artKey
    }
}

public enum WordCatalog {
    /// All 100 Kindergarten Chinese words. On iOS, every word starts unmastered (0 initial state).
    public static let allWords: [VocabWord] = [
        VocabWord(id: 1, hanzi: "颜色", pinyin: "yán sè", english: "Color", topic: .colors, artKey: "palette"),
        VocabWord(id: 2, hanzi: "蓝色", pinyin: "lán sè", english: "Blue", topic: .colors, artKey: "color_blue"),
        VocabWord(id: 3, hanzi: "绿色", pinyin: "lǜ sè", english: "Green", topic: .colors, artKey: "color_green"),
        VocabWord(id: 4, hanzi: "黄色", pinyin: "huáng sè", english: "Yellow", topic: .colors, artKey: "color_yellow"),
        VocabWord(id: 5, hanzi: "白色", pinyin: "bái sè", english: "White", topic: .colors, artKey: "color_white"),
        VocabWord(id: 6, hanzi: "紫色", pinyin: "zǐ sè", english: "Purple", topic: .colors, artKey: "color_purple"),
        VocabWord(id: 7, hanzi: "红色", pinyin: "hóng sè", english: "Red", topic: .colors, artKey: "color_red"),
        VocabWord(id: 8, hanzi: "喜欢", pinyin: "xǐ huan", english: "Like / Love", topic: .feelings, artKey: "like"),
        VocabWord(id: 9, hanzi: "胡萝卜", pinyin: "hú luó bo", english: "Carrot", topic: .food, artKey: "carrot"),
        VocabWord(id: 10, hanzi: "黄瓜", pinyin: "huáng guā", english: "Cucumber", topic: .food, artKey: "cucumber"),
        VocabWord(id: 11, hanzi: "洋葱", pinyin: "yáng cōng", english: "Onion", topic: .food, artKey: "onion"),
        VocabWord(id: 12, hanzi: "土豆", pinyin: "tǔ dòu", english: "Potato", topic: .food, artKey: "potato"),
        VocabWord(id: 13, hanzi: "西兰花", pinyin: "xī lán huā", english: "Broccoli", topic: .food, artKey: "broccoli"),
        VocabWord(id: 14, hanzi: "西红柿", pinyin: "xī hóng shì", english: "Tomato", topic: .food, artKey: "tomato"),
        VocabWord(id: 15, hanzi: "西瓜", pinyin: "xī guā", english: "Watermelon", topic: .food, artKey: "watermelon"),
        VocabWord(id: 16, hanzi: "跑步", pinyin: "pǎo bù", english: "Run", topic: .actions, artKey: "run"),
        VocabWord(id: 17, hanzi: "踢足球", pinyin: "tī zú qiú", english: "Play Soccer", topic: .actions, artKey: "soccer"),
        VocabWord(id: 18, hanzi: "滑冰", pinyin: "huá bīng", english: "Ice Skate", topic: .actions, artKey: "skate"),
        VocabWord(id: 19, hanzi: "打乒乓球", pinyin: "dǎ pīng pāng qiú", english: "Ping-Pong", topic: .actions, artKey: "pingpong"),
        VocabWord(id: 20, hanzi: "游泳", pinyin: "yóu yǒng", english: "Swim", topic: .actions, artKey: "swim"),
        VocabWord(id: 21, hanzi: "上面", pinyin: "shàng miàn", english: "On Top / Above", topic: .positions, artKey: "pos_up"),
        VocabWord(id: 22, hanzi: "中间", pinyin: "zhōng jiān", english: "Middle", topic: .positions, artKey: "pos_mid"),
        VocabWord(id: 23, hanzi: "下面", pinyin: "xià miàn", english: "Under / Below", topic: .positions, artKey: "pos_down"),
        VocabWord(id: 24, hanzi: "前面", pinyin: "qián miàn", english: "In Front", topic: .positions, artKey: "pos_front"),
        VocabWord(id: 25, hanzi: "后面", pinyin: "hòu miàn", english: "Behind", topic: .positions, artKey: "pos_back"),
        VocabWord(id: 26, hanzi: "里面", pinyin: "lǐ miàn", english: "Inside", topic: .positions, artKey: "pos_in"),
        VocabWord(id: 27, hanzi: "外面", pinyin: "wài miàn", english: "Outside", topic: .positions, artKey: "pos_out"),
        VocabWord(id: 28, hanzi: "布娃娃", pinyin: "bù wá wa", english: "Rag Doll", topic: .animals, artKey: "doll"),
        VocabWord(id: 29, hanzi: "玩具熊", pinyin: "wán jù xióng", english: "Teddy Bear", topic: .animals, artKey: "teddy"),
        VocabWord(id: 30, hanzi: "小猫", pinyin: "xiǎo māo", english: "Kitten / Cat", topic: .animals, artKey: "cat"),
        VocabWord(id: 31, hanzi: "小狗", pinyin: "xiǎo gǒu", english: "Puppy / Dog", topic: .animals, artKey: "dog"),
        VocabWord(id: 32, hanzi: "书", pinyin: "shū", english: "Book", topic: .people, artKey: "book"),
        VocabWord(id: 33, hanzi: "笔", pinyin: "bǐ", english: "Pencil / Pen", topic: .people, artKey: "pen"),
        VocabWord(id: 34, hanzi: "小鸟", pinyin: "xiǎo niǎo", english: "Little Bird", topic: .animals, artKey: "bird"),
        VocabWord(id: 35, hanzi: "头", pinyin: "tóu", english: "Head", topic: .body, artKey: "head"),
        VocabWord(id: 36, hanzi: "耳朵", pinyin: "ěr duo", english: "Ear", topic: .body, artKey: "ear"),
        VocabWord(id: 37, hanzi: "尾巴", pinyin: "wěi ba", english: "Tail", topic: .animals, artKey: "tail"),
        VocabWord(id: 38, hanzi: "嘴", pinyin: "zuǐ", english: "Mouth", topic: .body, artKey: "mouth"),
        VocabWord(id: 39, hanzi: "鼻子", pinyin: "bí zi", english: "Nose", topic: .body, artKey: "nose"),
        VocabWord(id: 40, hanzi: "眼睛", pinyin: "yǎn jing", english: "Eyes", topic: .body, artKey: "eyes"),
        VocabWord(id: 41, hanzi: "汽车", pinyin: "qì chē", english: "Car", topic: .vehicles, artKey: "car"),
        VocabWord(id: 42, hanzi: "地铁", pinyin: "dì tiě", english: "Subway", topic: .vehicles, artKey: "subway"),
        VocabWord(id: 43, hanzi: "火车", pinyin: "huǒ chē", english: "Train", topic: .vehicles, artKey: "train"),
        VocabWord(id: 44, hanzi: "轮船", pinyin: "lún chuán", english: "Ship", topic: .vehicles, artKey: "ship"),
        VocabWord(id: 45, hanzi: "飞机", pinyin: "fēi jī", english: "Airplane", topic: .vehicles, artKey: "plane"),
        VocabWord(id: 46, hanzi: "我们", pinyin: "wǒ men", english: "We / Us", topic: .people, artKey: "we"),
        VocabWord(id: 47, hanzi: "几岁", pinyin: "jǐ suì", english: "How Old?", topic: .people, artKey: "howold"),
        VocabWord(id: 48, hanzi: "生日", pinyin: "shēng rì", english: "Birthday", topic: .holidays, artKey: "birthday"),
        VocabWord(id: 49, hanzi: "快乐", pinyin: "kuài lè", english: "Happy", topic: .feelings, artKey: "happy"),
        VocabWord(id: 50, hanzi: "圣诞节", pinyin: "shèng dàn jié", english: "Christmas", topic: .holidays, artKey: "christmas"),
        VocabWord(id: 51, hanzi: "新年", pinyin: "xīn nián", english: "New Year", topic: .holidays, artKey: "newyear"),
        VocabWord(id: 52, hanzi: "春节", pinyin: "chūn jié", english: "Spring Festival", topic: .holidays, artKey: "cny"),
        VocabWord(id: 53, hanzi: "母亲节", pinyin: "mǔ qīn jié", english: "Mother's Day", topic: .holidays, artKey: "mothersday"),
        VocabWord(id: 54, hanzi: "现在", pinyin: "xiàn zài", english: "Now", topic: .time, artKey: "now"),
        VocabWord(id: 55, hanzi: "十点半", pinyin: "shí diǎn bàn", english: "10:30", topic: .time, artKey: "clock1030"),
        VocabWord(id: 56, hanzi: "起床", pinyin: "qǐ chuáng", english: "Wake Up", topic: .actions, artKey: "wakeup"),
        VocabWord(id: 57, hanzi: "洗澡", pinyin: "xǐ zǎo", english: "Take a Bath", topic: .actions, artKey: "bath"),
        VocabWord(id: 58, hanzi: "去学校", pinyin: "qù xué xiào", english: "Go to School", topic: .actions, artKey: "goschool"),
        VocabWord(id: 59, hanzi: "回家", pinyin: "huí jiā", english: "Go Home", topic: .actions, artKey: "gohome"),
        VocabWord(id: 60, hanzi: "睡觉", pinyin: "shuì jiào", english: "Sleep", topic: .actions, artKey: "sleep"),
        VocabWord(id: 61, hanzi: "电话", pinyin: "diàn huà", english: "Telephone", topic: .people, artKey: "phone"),
        VocabWord(id: 62, hanzi: "上午", pinyin: "shàng wǔ", english: "Morning", topic: .time, artKey: "morning"),
        VocabWord(id: 63, hanzi: "中午", pinyin: "zhōng wǔ", english: "Noon", topic: .time, artKey: "noon"),
        VocabWord(id: 64, hanzi: "下午", pinyin: "xià wǔ", english: "Afternoon", topic: .time, artKey: "afternoon"),
        VocabWord(id: 65, hanzi: "晚上", pinyin: "wǎn shang", english: "Evening / Night", topic: .time, artKey: "night"),
        VocabWord(id: 66, hanzi: "怎么了", pinyin: "zěn me le", english: "What's Wrong?", topic: .body, artKey: "whatswrong"),
        VocabWord(id: 67, hanzi: "牙疼", pinyin: "yá téng", english: "Toothache", topic: .body, artKey: "toothache"),
        VocabWord(id: 68, hanzi: "肚子疼", pinyin: "dù zi téng", english: "Tummy Ache", topic: .body, artKey: "tummyache"),
        VocabWord(id: 69, hanzi: "手疼", pinyin: "shǒu téng", english: "Hand Hurts", topic: .body, artKey: "handache"),
        VocabWord(id: 70, hanzi: "腿疼", pinyin: "tuǐ téng", english: "Leg Hurts", topic: .body, artKey: "legache"),
        VocabWord(id: 71, hanzi: "好吃", pinyin: "hǎo chī", english: "Delicious", topic: .food, artKey: "yummy"),
        VocabWord(id: 72, hanzi: "好喝", pinyin: "hǎo hē", english: "Tasty Drink", topic: .food, artKey: "tastydrink"),
        VocabWord(id: 73, hanzi: "有点儿", pinyin: "yǒu diǎnr", english: "A Little Bit", topic: .feelings, artKey: "alittle"),
        VocabWord(id: 74, hanzi: "酸", pinyin: "suān", english: "Sour", topic: .food, artKey: "sour"),
        VocabWord(id: 75, hanzi: "甜", pinyin: "tián", english: "Sweet", topic: .food, artKey: "sweet"),
        VocabWord(id: 76, hanzi: "苦", pinyin: "kǔ", english: "Bitter", topic: .food, artKey: "bitter"),
        VocabWord(id: 77, hanzi: "辣", pinyin: "là", english: "Spicy", topic: .food, artKey: "spicy"),
        VocabWord(id: 78, hanzi: "咸", pinyin: "xián", english: "Salty", topic: .food, artKey: "salty"),
        VocabWord(id: 79, hanzi: "菜", pinyin: "cài", english: "Dish / Veggies", topic: .food, artKey: "dish"),
        VocabWord(id: 80, hanzi: "汤", pinyin: "tāng", english: "Soup", topic: .food, artKey: "soup"),
        VocabWord(id: 81, hanzi: "果汁", pinyin: "guǒ zhī", english: "Fruit Juice", topic: .food, artKey: "juice"),
        VocabWord(id: 82, hanzi: "饿", pinyin: "è", english: "Hungry", topic: .feelings, artKey: "hungry"),
        VocabWord(id: 83, hanzi: "渴", pinyin: "kě", english: "Thirsty", topic: .feelings, artKey: "thirsty"),
        VocabWord(id: 84, hanzi: "困", pinyin: "kùn", english: "Sleepy", topic: .feelings, artKey: "sleepy"),
        VocabWord(id: 85, hanzi: "累", pinyin: "lèi", english: "Tired", topic: .feelings, artKey: "tired"),
        VocabWord(id: 86, hanzi: "明天", pinyin: "míng tiān", english: "Tomorrow", topic: .time, artKey: "tomorrow"),
        VocabWord(id: 87, hanzi: "想去", pinyin: "xiǎng qù", english: "Want to Go", topic: .places, artKey: "wantgo"),
        VocabWord(id: 88, hanzi: "哪里", pinyin: "nǎ lǐ", english: "Where?", topic: .places, artKey: "where"),
        VocabWord(id: 89, hanzi: "动物园", pinyin: "dòng wù yuán", english: "Zoo", topic: .places, artKey: "zoo"),
        VocabWord(id: 90, hanzi: "海边", pinyin: "hǎi biān", english: "Beach", topic: .places, artKey: "beach"),
        VocabWord(id: 91, hanzi: "超市", pinyin: "chāo shì", english: "Supermarket", topic: .places, artKey: "market"),
        VocabWord(id: 92, hanzi: "公园", pinyin: "gōng yuán", english: "Park", topic: .places, artKey: "park"),
        VocabWord(id: 93, hanzi: "游乐园", pinyin: "yóu lè yuán", english: "Amusement Park", topic: .places, artKey: "amusement"),
        VocabWord(id: 94, hanzi: "欢迎来", pinyin: "huān yíng lái", english: "Welcome!", topic: .people, artKey: "welcome"),
        VocabWord(id: 95, hanzi: "北京", pinyin: "běi jīng", english: "Beijing", topic: .places, artKey: "beijing"),
        VocabWord(id: 96, hanzi: "香港", pinyin: "xiāng gǎng", english: "Hong Kong", topic: .places, artKey: "hongkong"),
        VocabWord(id: 97, hanzi: "上海", pinyin: "shàng hǎi", english: "Shanghai", topic: .places, artKey: "shanghai"),
        VocabWord(id: 98, hanzi: "我家", pinyin: "wǒ jiā", english: "My Home", topic: .places, artKey: "myhome"),
        VocabWord(id: 99, hanzi: "中文学校", pinyin: "zhōng wén xué xiào", english: "Chinese School", topic: .places, artKey: "chschool"),
        VocabWord(id: 100, hanzi: "老师", pinyin: "lǎo shī", english: "Teacher", topic: .people, artKey: "teacher")
    ]

    public static func count(for topic: WordTopic) -> Int {
        allWords.filter { $0.topic == topic }.count
    }
}
