import Foundation

/// Tone-agnostic, homophone-aware Mandarin pronunciation matcher for the 100-word catalog.
public enum PronunciationMatcher {
    private static let traditionalToSimplified: [Character: Character] = [
        "顏": "颜", "藍": "蓝", "綠": "绿", "黃": "黄", "紅": "红", "歡": "欢", "蘿": "萝", "蔔": "卜",
        "蔥": "葱", "蘭": "兰", "腳": "脚", "愛": "爱", "遊": "游", "裡": "里", "裏": "里", "後": "后",
        "麵": "面", "貓": "猫", "書": "书", "筆": "笔", "鳥": "鸟", "頭": "头", "車": "车", "鐵": "铁",
        "輪": "轮", "飛": "飞", "機": "机", "們": "们", "幾": "几", "歲": "岁", "樂": "乐", "聖": "圣",
        "誕": "诞", "節": "节", "親": "亲", "現": "现", "點": "点", "學": "学", "覺": "觉", "電": "电",
        "話": "话", "麼": "么", "湯": "汤", "餓": "饿", "園": "园", "邊": "边", "來": "来", "師": "师",
        "兒": "儿", "鹹": "咸", "買": "买", "賣": "卖", "氣": "气", "馬": "马", "魚": "鱼", "雞": "鸡",
        "鴨": "鸭", "熱": "热", "對": "对", "說": "说", "時": "时", "間": "间", "開": "开", "關": "关",
        "門": "门", "東": "东", "長": "长", "見": "见", "進": "进", "還": "还", "這": "这", "個": "个",
        "為": "为", "與": "与", "國": "国", "華": "华", "語": "语", "聽": "听", "寫": "写", "讀": "读",
        "認": "认", "識": "识", "給": "给", "讓": "让", "請": "请", "謝": "谢", "過": "过", "遠": "远",
        "體": "体", "動": "动", "鐘": "钟", "鏡": "镜", "藥": "药", "飯": "饭", "餅": "饼", "餃": "饺",
        "館": "馆", "場": "场", "廳": "厅", "區": "区", "號": "号"
    ]

    private static let wordAliases: [String: [String]] = [
        "十点半": ["10点半", "10:30", "10点30", "十点30", "十点三十分", "10点30分"],
        "有点儿": ["有点", "有一点", "有一点儿", "有点二", "有点耳"],
        "西兰花": ["西蓝花"],
        "牙疼": ["牙痛"],
        "肚子疼": ["肚子痛"],
        "手疼": ["手痛"],
        "腿疼": ["腿痛"],
        "怎么了": ["怎么啦", "怎么呢", "怎么咯"]
    ]

    private static let syllableChars: [String: String] = [
        "ba": "巴八吧拔把爸罢霸坝疤芭叭笆靶跋",
        "bai": "白百柏摆败拜掰呗佰伯",
        "ban": "半办班般搬板版扮伴拌斑扳颁瓣绊",
        "bei": "北背杯悲碑贝备倍被辈卑狈焙惫",
        "bi": "笔比鼻必闭币毕壁臂避秘彼碧逼蔽毙弊庇",
        "bian": "边编扁便变遍辨辩鞭贬蝙匾",
        "bing": "冰兵饼并病柄秉禀摒",
        "bo": "波拨播剥玻博伯勃泊驳脖搏膊薄菠卜钵",
        "bu": "不布步部补捕堡怖哺卜埠簿",
        "cai": "菜才材财猜踩采彩蔡裁睬",
        "chao": "超抄吵炒朝潮嘲巢钞绰",
        "che": "车扯彻撤澈掣",
        "chi": "吃池迟持匙尺齿斥赤翅痴驰侈耻炽",
        "chuan": "船穿川传喘串椽舛",
        "chuang": "床窗创闯疮幢",
        "chun": "春纯唇醇蠢椿淳",
        "cong": "葱匆聪从丛囱淙琮",
        "da": "打大达答搭瘩嗒哒沓",
        "dan": "诞但旦蛋担单丹胆弹淡氮耽惮",
        "di": "地弟第低底抵滴堤敌迪笛帝递缔蒂涤",
        "dian": "点电店垫典颠碘殿奠惦淀靛佃",
        "dong": "动东冬懂洞冻董栋咚侗",
        "dou": "豆斗都抖陡兜逗窦痘",
        "du": "肚度独读毒堵赌杜渡镀督都嘟渎",
        "duo": "朵多夺躲堕舵剁度哆踱跺",
        "e": "饿恶额鹅哦呃俄阿娥蛾讹遏鄂鳄",
        "er": "耳儿二而尔饵贰迩",
        "fei": "飞非肥费废肺啡菲匪沸诽吠",
        "gang": "港刚钢缸岗纲杠冈肛",
        "gong": "公工功攻宫恭供共贡弓躬龚巩拱",
        "gou": "狗够购勾沟构钩垢苟枸",
        "gua": "瓜刮寡挂褂卦呱剐",
        "guo": "果国过锅郭裹帼聒",
        "hai": "海孩还害骇咳嗨亥骸",
        "hao": "好号豪毫耗浩昊嚎皓蒿",
        "he": "喝河合和核荷盒何贺赫鹤禾吓呵涸",
        "hong": "红洪宏虹轰哄烘鸿弘",
        "hou": "后候厚猴喉吼侯逅",
        "hu": "胡湖糊壶呼乎忽狐弧护互户虎沪唬琥",
        "hua": "花华滑画化话划哗桦豁",
        "huan": "欢还换环患唤缓幻焕痪浣桓",
        "huang": "黄皇慌晃荒谎簧凰煌蝗磺",
        "hui": "回会汇慧惠灰挥辉毁悔绘贿晦徽恢",
        "huo": "火货活伙获或惑霍豁祸夥",
        "ji": "机鸡击级极急集及吉即既计记纪季寄际技剂济继挤几己给脊肌积基激绩迹寂",
        "jia": "家加佳嘉假价架驾嫁夹甲贾颊稼枷",
        "jian": "间见件建健剑箭尖坚监兼艰肩简减捡检剪碱拣荐渐溅践鉴键舰煎",
        "jiao": "觉叫教交郊娇骄胶焦浇椒角脚饺搅缴较校轿窖酵",
        "jie": "节结姐借接街皆阶揭杰洁捷截竭解界介戒届诫芥",
        "jin": "今金斤津巾紧锦仅尽进近禁劲晋浸烬谨瑾",
        "jing": "京精经景静境镜睛惊晶净竞敬竟警井颈径劲茎鲸",
        "ju": "具聚剧距巨拒句据锯居车拘驹局菊橘举矩沮",
        "ke": "渴可科棵颗课客克刻咳壳苛柯磕坷恪嗑",
        "ku": "苦库裤酷哭枯窟骷",
        "kuai": "快块筷会计脍",
        "kun": "困昆捆坤扩括琨",
        "la": "辣拉啦蜡腊落垃喇邋",
        "lai": "来莱赖睐徕",
        "lan": "蓝兰懒烂拦栏篮览揽缆澜榄",
        "lao": "老劳牢捞涝佬姥烙酪",
        "le": "乐了勒肋叻",
        "lei": "累类泪雷蕾勒垒磊肋儡",
        "li": "里理礼李力立历丽利例励厉粒璃梨离黎厘狸隶栗砾",
        "lun": "轮论伦沦仑抡",
        "luo": "萝罗逻锣螺骡落洛络骆裸摞",
        "lv": "绿滤律旅履屡铝驴缕氯",
        "mao": "猫毛帽茂矛茅锚冒贸貌卯铆",
        "me": "么嘛吗摩摸",
        "men": "们门闷焖扪",
        "mian": "面免棉眠绵勉缅冕娩",
        "ming": "明名鸣命铭冥茗溟",
        "mu": "母木目牧幕墓募慕暮姆亩穆",
        "na": "哪那拿纳呐钠娜捺",
        "nian": "年念粘黏碾捻撵",
        "niao": "鸟尿袅溺",
        "pang": "乓旁胖庞傍螃膀",
        "pao": "跑泡炮抛刨袍咆疱",
        "ping": "乒平评苹瓶屏凭坪萍",
        "qi": "起气七期奇骑棋齐旗其企启弃汽器泣契栖欺漆妻凄戚",
        "qian": "前钱千浅潜签铅谦迁牵欠歉纤遣谴嵌",
        "qin": "亲勤琴禽秦芹侵钦寝沁揿",
        "qing": "青清轻倾氢情晴请庆顷擎",
        "qiu": "球求秋丘邱囚酋蚯",
        "qu": "去取区驱趋曲屈躯渠娶趣蛆",
        "ri": "日热入",
        "se": "色涩瑟塞啬",
        "shang": "上尚商伤赏晌墒裳",
        "shen": "身深申伸神审沈婶甚慎肾渗森",
        "sheng": "生声升省圣胜盛剩绳牲甥",
        "shi": "十实时间石食柿是事士室视试式世市师狮诗施失湿适示势释逝誓识拾使始史驶矢屎",
        "shou": "手首受守瘦兽收熟寿授售狩",
        "shu": "书输叔舒梳蔬殊枢淑树数熟鼠属术述竖署薯暑曙抒",
        "shui": "睡水税谁",
        "suan": "酸算蒜",
        "sui": "岁碎随虽遂穗髓隧",
        "tang": "汤糖堂躺烫唐趟涛膛淌倘棠",
        "teng": "疼腾藤誊痛",
        "ti": "踢提体替梯题蹄啼剔屉剃涕惕",
        "tian": "甜田填天添舔恬腆",
        "tie": "铁贴帖",
        "tou": "头投偷透骰",
        "tu": "土吐途图徒涂屠突秃兔凸",
        "tui": "腿推退蜕颓褪",
        "wa": "娃哇挖瓦洼袜蛙",
        "wai": "外歪崴",
        "wan": "晚完玩碗万湾弯顽丸挽惋婉宛腕蔓",
        "wei": "尾为微委未围伟卫位味胃畏喂威危唯维违伪纬慰谓萎",
        "wen": "文问闻温稳吻蚊纹瘟紊",
        "wo": "我沃握窝蜗卧涡喔",
        "wu": "午五舞武物无吴吾误悟雾务恶乌污屋巫诬侮捂坞戊",
        "xi": "西戏洗溪喜细习席袭吸稀息惜悉熄膝夕昔析希系锡熙曦",
        "xia": "下夏吓虾瞎峡狭侠霞暇辖匣遐",
        "xian": "现县线先献咸闲贤弦嫌鲜显险限宪陷馅仙纤掀衔",
        "xiang": "香相箱乡想向像象项巷响享详祥翔降橡",
        "xiao": "小校笑效消肖晓销宵霄萧削孝啸哮嚣",
        "xin": "新心辛欣信薪芯锌馨寻",
        "xiong": "熊雄兄胸凶匈汹",
        "xue": "学雪血削穴靴薛",
        "ya": "牙压亚呀芽雅鸭押鸦哑崖涯衙",
        "yan": "颜延言眼演严烟淹盐研岩沿炎燕验艳厌宴咽谚焰彦砚",
        "yang": "洋阳杨羊养氧痒样央殃秧扬仰映",
        "yin": "音因阴殷银吟引饮隐印荫姻瘾",
        "ying": "迎影应硬英鹰婴樱营盈莹蝇赢映",
        "yong": "泳用永优邮由有勇涌拥庸雍踊咏",
        "you": "游油有由友右又幼诱优忧悠犹邮幽尤佑釉",
        "yuan": "园原员圆缘源远院愿元怨冤渊鸳猿垣援",
        "zai": "在再载灾栽宰仔崽",
        "zao": "澡早枣造灶噪燥躁遭糟凿皂",
        "zen": "怎",
        "zhi": "汁之知只芝枝织支肢脂直值职植殖止旨址纸指至志致治制质置智秩掷稚炙",
        "zhong": "中钟忠终种重众肿仲衷",
        "zi": "子字自紫姿资滋咨兹仔籽姊渍",
        "zu": "足族租祖阻组卒诅",
        "zui": "嘴最罪醉"
    ]

    private static let charToSyllables: [Character: [String]] = {
        var map: [Character: [String]] = [:]
        for (syl, chars) in syllableChars {
            for ch in chars {
                var arr = map[ch] ?? []
                if !arr.contains(syl) {
                    arr.append(syl)
                }
                map[ch] = arr
            }
        }
        return map
    }()

    private static let umlautChars: Set<Character> = ["ü", "ǖ", "ǘ", "ǚ", "ǜ"]

    public static func stripPinyinTones(_ pinyin: String) -> String {
        var normalized = ""
        for ch in pinyin.lowercased() {
            if umlautChars.contains(ch) {
                normalized.append("v")
            } else {
                normalized.append(ch)
            }
        }
        let folded = normalized.decomposedStringWithCanonicalMapping
        var result = ""
        for scalar in folded.unicodeScalars {
            if !scalar.properties.isDiacritic {
                result.unicodeScalars.append(scalar)
            }
        }
        return result
    }

    public static func normalizeSpokenChinese(_ input: String) -> String {
        let ignored = CharacterSet.whitespacesAndNewlines
            .union(CharacterSet(charactersIn: "，。！？、,.!?;；:\"'“”‘’()（）-—~·"))
        var out = ""
        for ch in input.lowercased() {
            // Convert full-width digits ０-９ to ASCII 0-9
            if let scalar = ch.unicodeScalars.first, ch.unicodeScalars.count == 1,
               scalar.value >= 0xFF10 && scalar.value <= 0xFF19,
               let ascii = UnicodeScalar(scalar.value - 0xFEE0) {
                out.append(Character(ascii))
                continue
            }
            if ch.unicodeScalars.allSatisfy({ ignored.contains($0) }) {
                continue
            }
            out.append(traditionalToSimplified[ch] ?? ch)
        }
        return out
    }

    public static func targetSyllables(for word: VocabWord) -> [String] {
        stripPinyinTones(word.pinyin)
            .split(whereSeparator: { $0.isWhitespace })
            .map { $0 == "dianr" ? "dian" : String($0) }
    }

    private static func looseSyllable(_ syllable: String) -> String {
        var s = syllable
        if s.hasPrefix("zh") {
            s = "z" + s.dropFirst(2)
        } else if s.hasPrefix("ch") {
            s = "c" + s.dropFirst(2)
        } else if s.hasPrefix("sh") {
            s = "s" + s.dropFirst(2)
        }
        if s.hasSuffix("ing") {
            s = String(s.dropLast(3)) + "in"
        } else if s.hasSuffix("eng") {
            s = String(s.dropLast(3)) + "en"
        }
        return s
    }

    public static func matches(_ rawTranscript: String, target word: VocabWord) -> Bool {
        let norm = normalizeSpokenChinese(rawTranscript)
        guard !norm.isEmpty else { return false }

        let targetHanzi = normalizeSpokenChinese(word.hanzi)
        if norm.contains(targetHanzi) {
            return true
        }

        if let aliases = wordAliases[word.hanzi] {
            for alias in aliases where norm.contains(normalizeSpokenChinese(alias)) {
                return true
            }
        }

        let spokenSets: [[String]?] = norm.map { charToSyllables[$0] }
        let targetSyls = targetSyllables(for: word)
        let m = targetSyls.count
        guard m > 0 else { return false }

        // 1) Exact consecutive syllable match (tone-agnostic homophones)
        if spokenSets.count >= m {
            for i in 0...(spokenSets.count - m) {
                var ok = true
                for j in 0..<m {
                    guard let candidates = spokenSets[i + j], candidates.contains(targetSyls[j]) else {
                        ok = false
                        break
                    }
                }
                if ok { return true }
            }
        }

        // 2) For 2+ syllable words: gentle z/zh, c/ch, s/sh, in/ing, en/eng match
        if m >= 2 && spokenSets.count >= m {
            let looseTarget = targetSyls.map(looseSyllable)
            for i in 0...(spokenSets.count - m) {
                var ok = true
                for j in 0..<m {
                    guard let candidates = spokenSets[i + j],
                          candidates.contains(where: { looseSyllable($0) == looseTarget[j] }) else {
                        ok = false
                        break
                    }
                }
                if ok { return true }
            }
        }

        // 3) For 4-syllable words (e.g. 打乒乓球, 中文学校): allow 3 of 4 syllables in order
        if m >= 4 && spokenSets.count >= 3 {
            let looseTarget = targetSyls.map(looseSyllable)
            var ti = 0
            var matched = 0
            for si in 0..<spokenSets.count where ti < m {
                guard let candidates = spokenSets[si] else { continue }
                for look in ti..<m {
                    if candidates.contains(where: { looseSyllable($0) == looseTarget[look] }) {
                        matched += 1
                        ti = look + 1
                        break
                    }
                }
            }
            if matched >= m - 1 {
                return true
            }
        }

        return false
    }
}
