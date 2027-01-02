import SwiftUI

/// Renders native kid-friendly vector & emoji illustrations for all 100 words.
struct WordArtView: View {
    let artKey: String

    private struct EmojiSpec {
        let bg: UInt
        let emoji: String
        let badge: String?
        let scale: CGFloat

        init(_ bg: UInt, _ emoji: String, badge: String? = nil, scale: CGFloat = 0.52) {
            self.bg = bg
            self.emoji = emoji
            self.badge = badge
            self.scale = scale
        }
    }

    private struct ColorBlobSpec {
        let bg: UInt
        let fill: UInt
        let stroke: UInt
        let faceHex: UInt
    }

    private static let colorBlobs: [String: ColorBlobSpec] = [
        "color_blue": ColorBlobSpec(bg: 0xDBEAFE, fill: 0x3B82F6, stroke: 0x1D4ED8, faceHex: 0xFFFFFF),
        "color_green": ColorBlobSpec(bg: 0xDCFCE7, fill: 0x22C55E, stroke: 0x15803D, faceHex: 0xFFFFFF),
        "color_yellow": ColorBlobSpec(bg: 0xFEF9C3, fill: 0xFACC15, stroke: 0xCA8A04, faceHex: 0x713F12),
        "color_white": ColorBlobSpec(bg: 0xE2E8F0, fill: 0xFFFFFF, stroke: 0x94A3B8, faceHex: 0x475569),
        "color_purple": ColorBlobSpec(bg: 0xF3E8FF, fill: 0xA855F7, stroke: 0x7E22CE, faceHex: 0xFFFFFF),
        "color_red": ColorBlobSpec(bg: 0xFEE2E2, fill: 0xEF4444, stroke: 0xB91C1C, faceHex: 0xFFFFFF)
    ]

    private static let acheSpecs: [String: (emoji: String, label: String)] = [
        "toothache": ("🦷", "Ouch!"),
        "tummyache": ("🤢", "Tummy!"),
        "handache": ("✋", "Hand!"),
        "legache": ("🦵", "Leg!")
    ]

    private static let emojiSpecs: [String: EmojiSpec] = [
        // Body
        "whatswrong": EmojiSpec(0xFEF9C3, "😟", badge: "❓"),
        "head": EmojiSpec(0xFFEDD5, "🧒"),
        "ear": EmojiSpec(0xFCE7F3, "👂"),
        "mouth": EmojiSpec(0xFFE4E6, "👄"),
        "nose": EmojiSpec(0xFEF3C7, "👃"),
        "eyes": EmojiSpec(0xE0F2FE, "👀"),
        "tail": EmojiSpec(0xFEF3C7, "🦊", badge: "❗"),
        // Food & Tastes
        "carrot": EmojiSpec(0xFFEDD5, "🥕"),
        "cucumber": EmojiSpec(0xDCFCE7, "🥒"),
        "onion": EmojiSpec(0xF3E8FF, "🧅"),
        "potato": EmojiSpec(0xFEF3C7, "🥔"),
        "broccoli": EmojiSpec(0xDCFCE7, "🥦"),
        "tomato": EmojiSpec(0xFEE2E2, "🍅"),
        "watermelon": EmojiSpec(0xDCFCE7, "🍉"),
        "dish": EmojiSpec(0xFEF9C3, "🥗"),
        "soup": EmojiSpec(0xFFEDD5, "🍲"),
        "juice": EmojiSpec(0xFEF3C7, "🧃"),
        "yummy": EmojiSpec(0xFEF9C3, "😋", badge: "🍕"),
        "tastydrink": EmojiSpec(0xE0F2FE, "🧋", badge: "😋"),
        "sour": EmojiSpec(0xFEF9C3, "🍋", badge: "😖"),
        "sweet": EmojiSpec(0xFCE7F3, "🍭", badge: "🧁"),
        "bitter": EmojiSpec(0xECFCCB, "☕️", badge: "😫"),
        "spicy": EmojiSpec(0xFEE2E2, "🌶️", badge: "🔥"),
        "salty": EmojiSpec(0xF1F5F9, "🧂", badge: "🥨"),
        // Sports & Routine
        "run": EmojiSpec(0xE0F2FE, "🏃"),
        "soccer": EmojiSpec(0xDCFCE7, "⚽️"),
        "skate": EmojiSpec(0xE0F2FE, "⛸️"),
        "pingpong": EmojiSpec(0xFFEDD5, "🏓"),
        "swim": EmojiSpec(0xCFFAFE, "🏊"),
        "wakeup": EmojiSpec(0xFEF9C3, "⏰", badge: "☀️"),
        "bath": EmojiSpec(0xE0F2FE, "🛁", badge: "🫧"),
        "goschool": EmojiSpec(0xFEF3C7, "🎒", badge: "🏫"),
        "gohome": EmojiSpec(0xDCFCE7, "🏡", badge: "🚶"),
        "sleep": EmojiSpec(0xE0E7FF, "😴", badge: "💤"),
        // Animals, Toys & Items
        "doll": EmojiSpec(0xFCE7F3, "🎎"),
        "teddy": EmojiSpec(0xFEF3C7, "🧸"),
        "cat": EmojiSpec(0xFFEDD5, "🐱"),
        "dog": EmojiSpec(0xFEF3C7, "🐶"),
        "bird": EmojiSpec(0xE0F2FE, "🐦"),
        "book": EmojiSpec(0xDBEAFE, "📖"),
        "pen": EmojiSpec(0xFEF9C3, "✏️"),
        "phone": EmojiSpec(0xE0E7FF, "☎️"),
        // Vehicles
        "car": EmojiSpec(0xFEE2E2, "🚗"),
        "subway": EmojiSpec(0xE0E7FF, "🚇"),
        "train": EmojiSpec(0xDCFCE7, "🚂"),
        "ship": EmojiSpec(0xCFFAFE, "🚢"),
        "plane": EmojiSpec(0xE0F2FE, "✈️"),
        // People, Feelings & Holidays
        "like": EmojiSpec(0xFFE4E6, "❤️", badge: "🥰"),
        "happy": EmojiSpec(0xFEF9C3, "😄", badge: "✨"),
        "we": EmojiSpec(0xE0F2FE, "👧👦", scale: 0.37),
        "howold": EmojiSpec(0xFCE7F3, "🎂", badge: "❓"),
        "birthday": EmojiSpec(0xFCE7F3, "🎂", badge: "🎈"),
        "christmas": EmojiSpec(0xDCFCE7, "🎄", badge: "🎅"),
        "newyear": EmojiSpec(0xE0E7FF, "🎆", badge: "🎉"),
        "cny": EmojiSpec(0xFEE2E2, "🏮", badge: "🧧"),
        "mothersday": EmojiSpec(0xFCE7F3, "💐", badge: "👩"),
        "teacher": EmojiSpec(0xFEF3C7, "👩‍🏫"),
        "welcome": EmojiSpec(0xDCFCE7, "🤗", badge: "👋"),
        "hungry": EmojiSpec(0xFFEDD5, "🤤", badge: "🍽️"),
        "thirsty": EmojiSpec(0xCFFAFE, "🥵", badge: "💧"),
        "sleepy": EmojiSpec(0xE0E7FF, "🥱", badge: "💤"),
        "tired": EmojiSpec(0xF1F5F9, "😮‍💨", badge: "💦"),
        // Places
        "wantgo": EmojiSpec(0xE0F2FE, "🗺️", badge: "💭"),
        "where": EmojiSpec(0xFEF3C7, "🧭", badge: "❓"),
        "zoo": EmojiSpec(0xDCFCE7, "🦁", badge: "🦒"),
        "beach": EmojiSpec(0xCFFAFE, "🏖️", badge: "🌊"),
        "market": EmojiSpec(0xFEF3C7, "🛒", badge: "🍎"),
        "park": EmojiSpec(0xDCFCE7, "🏞️", badge: "🌳"),
        "amusement": EmojiSpec(0xFCE7F3, "🎡", badge: "🎢"),
        "myhome": EmojiSpec(0xFFEDD5, "🏠", badge: "❤️")
    ]

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            ZStack {
                artContent(side: side)
            }
            .frame(width: side, height: side)
            .clipShape(RoundedRectangle(cornerRadius: side * 0.19, style: .continuous))
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    @ViewBuilder
    private func artContent(side: CGFloat) -> some View {
        if let spec = Self.emojiSpecs[artKey] {
            emojiScene(bg: spec.bg, emoji: spec.emoji, badge: spec.badge, scale: spec.scale, side: side)
        } else if let blob = Self.colorBlobs[artKey] {
            colorBlob(spec: blob, side: side)
        } else if let ache = Self.acheSpecs[artKey] {
            acheScene(emoji: ache.emoji, label: ache.label, side: side)
        } else if artKey.hasPrefix("pos_") {
            positionScene(kind: artKey, side: side)
        } else {
            specialScene(side: side)
        }
    }

    @ViewBuilder
    private func specialScene(side: CGFloat) -> some View {
        switch artKey {
        case "palette": paletteScene(side: side)
        case "clock1030": clock1030Scene(side: side)
        case "now": nowClockScene(side: side)
        case "morning": morningScene(side: side)
        case "noon": noonScene(side: side)
        case "afternoon": afternoonScene(side: side)
        case "night": nightScene(side: side)
        case "tomorrow": tomorrowScene(side: side)
        case "alittle": aLittleScene(side: side)
        case "chschool": chineseSchoolScene(side: side)
        case "beijing": beijingScene(side: side)
        case "shanghai": shanghaiScene(side: side)
        case "hongkong": hongKongScene(side: side)
        default: emojiScene(bg: 0xF1F5F9, emoji: "⭐️", side: side)
        }
    }

    // MARK: - Custom Vector Scenes

    private func paletteScene(side: CGFloat) -> some View {
        ZStack {
            Color(hex: 0xFEF9C3)
            Circle()
                .fill(Color(hex: 0xFDE68A))
                .overlay(Circle().stroke(Color(hex: 0xB45309), lineWidth: max(2, side * 0.03)))
                .padding(side * 0.15)
            paintDot(color: Color(hex: 0xEF4444), side: side, dx: -0.17, dy: -0.10)
            paintDot(color: Color(hex: 0xF59E0B), side: side, dx: 0.0, dy: -0.20)
            paintDot(color: Color(hex: 0x22C55E), side: side, dx: 0.17, dy: -0.10)
            paintDot(color: Color(hex: 0x3B82F6), side: side, dx: 0.18, dy: 0.08)
            paintDot(color: Color(hex: 0xA855F7), side: side, dx: -0.16, dy: 0.10)
            Circle()
                .fill(Color(hex: 0xFEF9C3))
                .overlay(Circle().stroke(Color(hex: 0xB45309), lineWidth: max(1.5, side * 0.02)))
                .frame(width: side * 0.12, height: side * 0.12)
                .offset(x: 0, y: side * 0.18)
        }
    }

    private func clock1030Scene(side: CGFloat) -> some View {
        ZStack {
            Color(hex: 0xEEF2FF)
            VStack(spacing: side * 0.04) {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .overlay(Circle().stroke(Color(hex: 0x4F46E5), lineWidth: max(2.5, side * 0.04)))
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(hex: 0x1E293B))
                        .frame(width: max(2.5, side * 0.04), height: side * 0.19)
                        .offset(y: -side * 0.08)
                        .rotationEffect(.degrees(-45))
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(hex: 0xE11D48))
                        .frame(width: max(2, side * 0.03), height: side * 0.24)
                        .offset(y: side * 0.10)
                    Circle()
                        .fill(Color(hex: 0x1E293B))
                        .frame(width: side * 0.07, height: side * 0.07)
                }
                .frame(width: side * 0.62, height: side * 0.62)

                badgeLabel("10:30", bg: Color(hex: 0x4F46E5), fg: .white, side: side)
            }
        }
    }

    private func nowClockScene(side: CGFloat) -> some View {
        ZStack {
            Color(hex: 0xFEF3C7)
            VStack(spacing: side * 0.05) {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .overlay(Circle().stroke(Color(hex: 0xF59E0B), lineWidth: max(2.5, side * 0.04)))
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(hex: 0xF59E0B))
                        .frame(width: max(2.5, side * 0.035), height: side * 0.18)
                        .offset(y: -side * 0.08)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(hex: 0xEF4444))
                        .frame(width: side * 0.16, height: max(2.5, side * 0.035))
                        .offset(x: side * 0.07)
                    Circle()
                        .fill(Color(hex: 0x1E293B))
                        .frame(width: side * 0.07, height: side * 0.07)
                }
                .frame(width: side * 0.56, height: side * 0.56)

                badgeLabel("NOW!", bg: Color(hex: 0xF59E0B), fg: .white, side: side)
            }
        }
    }

    private func morningScene(side: CGFloat) -> some View {
        ZStack {
            Color(hex: 0xE0F2FE)
            VStack(spacing: 0) {
                Spacer()
                Circle()
                    .fill(Color(hex: 0xFBBF24))
                    .overlay(Circle().stroke(Color(hex: 0xF59E0B), lineWidth: max(2, side * 0.025)))
                    .frame(width: side * 0.42, height: side * 0.42)
                    .offset(y: side * 0.14)
                ZStack {
                    RoundedRectangle(cornerRadius: side * 0.12)
                        .fill(Color(hex: 0x4ADE80))
                        .frame(height: side * 0.34)
                    Text("AM ☀️")
                        .font(.system(size: side * 0.11, weight: .black, design: .rounded))
                        .foregroundColor(Color(hex: 0x14532D))
                }
            }
        }
    }

    private func noonScene(side: CGFloat) -> some View {
        ZStack {
            Color(hex: 0xBAE6FD)
            VStack(spacing: side * 0.08) {
                Text("☀️").font(.system(size: side * 0.44))
                badgeLabel("12:00", bg: Color(hex: 0x0284C7), fg: .white, side: side)
            }
        }
    }

    private func afternoonScene(side: CGFloat) -> some View {
        ZStack {
            Color(hex: 0xFFEDD5)
            VStack(spacing: side * 0.06) {
                Text("🌤️").font(.system(size: side * 0.48))
                badgeLabel("PM", bg: Color(hex: 0xEA580C), fg: .white, side: side)
            }
        }
    }

    private func nightScene(side: CGFloat) -> some View {
        ZStack {
            Color(hex: 0x1E1B4B)
            Text("🌙").font(.system(size: side * 0.50))
            Text("⭐").font(.system(size: side * 0.16)).offset(x: -side * 0.28, y: -side * 0.24)
            Text("✨").font(.system(size: side * 0.14)).offset(x: side * 0.28, y: -side * 0.20)
            Text("✨").font(.system(size: side * 0.14)).offset(x: -side * 0.24, y: side * 0.26)
        }
    }

    private func tomorrowScene(side: CGFloat) -> some View {
        ZStack {
            Color(hex: 0xFEF3C7)
            VStack(spacing: 0) {
                Text("NEXT DAY")
                    .font(.system(size: side * 0.095, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, side * 0.04)
                    .background(Color(hex: 0xF59E0B))
                Spacer(minLength: 0)
                Text("+1 →")
                    .font(.system(size: side * 0.23, weight: .black, design: .rounded))
                    .foregroundColor(Color(hex: 0xEA580C))
                Spacer(minLength: 0)
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: side * 0.12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: side * 0.12, style: .continuous)
                    .stroke(Color(hex: 0xF59E0B), lineWidth: max(2, side * 0.03))
            )
            .padding(side * 0.15)
        }
    }

    private func aLittleScene(side: CGFloat) -> some View {
        ZStack {
            Color(hex: 0xF3E8FF)
            VStack(spacing: side * 0.04) {
                Text("🤏").font(.system(size: side * 0.46))
                badgeLabel("A LITTLE", bg: Color(hex: 0x9333EA), fg: .white, side: side)
            }
        }
    }

    private func chineseSchoolScene(side: CGFloat) -> some View {
        ZStack {
            Color(hex: 0xFEE2E2)
            VStack(spacing: 0) {
                TriangleRoof()
                    .fill(Color(hex: 0xDC2626))
                    .frame(width: side * 0.72, height: side * 0.24)
                ZStack {
                    RoundedRectangle(cornerRadius: side * 0.05)
                        .fill(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: side * 0.05)
                                .stroke(Color(hex: 0xDC2626), lineWidth: max(2, side * 0.03))
                        )
                    Text("中文")
                        .font(.system(size: side * 0.20, weight: .black))
                        .foregroundColor(Color(hex: 0xDC2626))
                }
                .frame(width: side * 0.60, height: side * 0.42)
            }
        }
    }

    private func beijingScene(side: CGFloat) -> some View {
        ZStack {
            Color(hex: 0xFEE2E2)
            VStack(spacing: side * 0.03) {
                VStack(spacing: 0) {
                    TriangleRoof()
                        .fill(Color(hex: 0xF59E0B))
                        .frame(width: side * 0.66, height: side * 0.18)
                    Rectangle()
                        .fill(Color(hex: 0xEF4444))
                        .frame(width: side * 0.56, height: side * 0.13)
                    ZStack(alignment: .bottom) {
                        RoundedRectangle(cornerRadius: side * 0.04)
                            .fill(Color(hex: 0xB91C1C))
                            .frame(width: side * 0.70, height: side * 0.26)
                        HStack(spacing: side * 0.09) {
                            Capsule().fill(Color(hex: 0xFEF2F2)).frame(width: side * 0.10, height: side * 0.14)
                            Capsule().fill(Color(hex: 0xFEF2F2)).frame(width: side * 0.14, height: side * 0.18)
                            Capsule().fill(Color(hex: 0xFEF2F2)).frame(width: side * 0.10, height: side * 0.14)
                        }
                    }
                }
                Text("BEIJING")
                    .font(.system(size: side * 0.10, weight: .black, design: .rounded))
                    .foregroundColor(Color(hex: 0x991B1B))
            }
        }
    }

    private func shanghaiScene(side: CGFloat) -> some View {
        ZStack {
            Color(hex: 0xE0E7FF)
            VStack(spacing: side * 0.04) {
                ZStack {
                    Rectangle()
                        .fill(Color(hex: 0xEC4899))
                        .frame(width: max(3, side * 0.04), height: side * 0.64)
                    Circle()
                        .fill(Color(hex: 0xF472B6))
                        .overlay(Circle().stroke(Color(hex: 0xBE185D), lineWidth: max(1.5, side * 0.02)))
                        .frame(width: side * 0.15, height: side * 0.15)
                        .offset(y: -side * 0.16)
                    Circle()
                        .fill(Color(hex: 0xEC4899))
                        .overlay(Circle().stroke(Color(hex: 0xBE185D), lineWidth: max(2, side * 0.025)))
                        .frame(width: side * 0.24, height: side * 0.24)
                        .offset(y: side * 0.05)
                    Capsule()
                        .fill(Color(hex: 0x6366F1))
                        .frame(width: side * 0.72, height: max(4, side * 0.05))
                        .offset(y: side * 0.30)
                }
                .frame(height: side * 0.66)
                Text("SHANGHAI")
                    .font(.system(size: side * 0.095, weight: .black, design: .rounded))
                    .foregroundColor(Color(hex: 0x3730A3))
            }
        }
    }

    private func hongKongScene(side: CGFloat) -> some View {
        ZStack {
            Color(hex: 0xFCE7F3)
            VStack(spacing: side * 0.04) {
                ZStack(alignment: .bottom) {
                    HStack(alignment: .bottom, spacing: side * 0.06) {
                        RoundedRectangle(cornerRadius: 3).fill(Color(hex: 0x6366F1)).frame(width: side * 0.16, height: side * 0.42)
                        RoundedRectangle(cornerRadius: 3).fill(Color(hex: 0xEC4899)).frame(width: side * 0.19, height: side * 0.54)
                        RoundedRectangle(cornerRadius: 3).fill(Color(hex: 0x3B82F6)).frame(width: side * 0.18, height: side * 0.36)
                    }
                    .padding(.bottom, side * 0.08)
                    RoundedRectangle(cornerRadius: side * 0.04)
                        .fill(Color(hex: 0x38BDF8))
                        .frame(width: side * 0.78, height: side * 0.13)
                }
                .frame(height: side * 0.62)
                Text("HONG KONG")
                    .font(.system(size: side * 0.09, weight: .black, design: .rounded))
                    .foregroundColor(Color(hex: 0x9D174D))
            }
        }
    }

    // MARK: - Reusable Builders

    private func emojiScene(bg: UInt, emoji: String, badge: String? = nil, scale: CGFloat = 0.52, side: CGFloat) -> some View {
        ZStack {
            Color(hex: bg)
            Text(emoji)
                .font(.system(size: side * scale))
                .minimumScaleFactor(0.5)
            if let badge {
                Text(badge)
                    .font(.system(size: side * 0.21))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(side * 0.08)
            }
        }
    }

    private func acheScene(emoji: String, label: String, side: CGFloat) -> some View {
        ZStack {
            Color(hex: 0xFFF1F2)
            Circle()
                .fill(Color(hex: 0xFFE4E6))
                .overlay(Circle().stroke(Color(hex: 0xFDA4AF), lineWidth: max(2, side * 0.025)))
                .padding(side * 0.14)
            VStack(spacing: side * 0.02) {
                Text(emoji).font(.system(size: side * 0.42))
                Text(label)
                    .font(.system(size: side * 0.11, weight: .black, design: .rounded))
                    .foregroundColor(Color(hex: 0xBE123C))
            }
            Text("💥")
                .font(.system(size: side * 0.22))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(side * 0.08)
        }
    }

    private func colorBlob(spec: ColorBlobSpec, side: CGFloat) -> some View {
        let face = Color(hex: spec.faceHex)
        return ZStack {
            Color(hex: spec.bg)
            Circle()
                .fill(Color(hex: spec.fill))
                .overlay(Circle().stroke(Color(hex: spec.stroke), lineWidth: max(2.5, side * 0.035)))
                .frame(width: side * 0.64, height: side * 0.64)
            VStack(spacing: side * 0.05) {
                HStack(spacing: side * 0.14) {
                    Circle().fill(face).frame(width: side * 0.07, height: side * 0.07)
                    Circle().fill(face).frame(width: side * 0.07, height: side * 0.07)
                }
                SmileArc()
                    .stroke(face, style: StrokeStyle(lineWidth: max(2, side * 0.03), lineCap: .round))
                    .frame(width: side * 0.18, height: side * 0.09)
            }
            .offset(y: side * 0.05)
        }
    }

    private func paintDot(color: Color, side: CGFloat, dx: CGFloat, dy: CGFloat) -> some View {
        Circle()
            .fill(color)
            .frame(width: side * 0.15, height: side * 0.15)
            .offset(x: side * dx, y: side * dy)
    }

    private func badgeLabel(_ text: String, bg: Color, fg: Color, side: CGFloat) -> some View {
        Text(text)
            .font(.system(size: side * 0.105, weight: .black, design: .rounded))
            .foregroundColor(fg)
            .padding(.horizontal, side * 0.09)
            .padding(.vertical, side * 0.03)
            .background(bg)
            .clipShape(Capsule())
    }

    private func positionBox(width: CGFloat, height: CGFloat, opacity: Double = 1.0, hollow: Bool = false) -> some View {
        let radius: CGFloat = max(5, width * 0.14)
        let strokeWidth: CGFloat = max(2, width * 0.06)
        let fillColor: Color = hollow ? Color(hex: 0xDBEAFE) : Color(hex: 0x60A5FA).opacity(opacity)
        let strokeColor: Color = Color(hex: 0x1D4ED8).opacity(opacity)
        return ZStack {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(fillColor)
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .stroke(strokeColor, lineWidth: strokeWidth)
        }
        .frame(width: width, height: height)
    }

    private func coralBall(diameter: CGFloat) -> some View {
        let strokeWidth: CGFloat = max(2, diameter * 0.11)
        let shineSize: CGFloat = diameter * 0.28
        let shineOffset: CGFloat = -diameter * 0.18
        return ZStack {
            Circle()
                .fill(Color(hex: 0xFB7185))
            Circle()
                .stroke(Color(hex: 0xBE123C), lineWidth: strokeWidth)
            Circle()
                .fill(Color.white.opacity(0.6))
                .frame(width: shineSize, height: shineSize)
                .offset(x: shineOffset, y: shineOffset)
        }
        .frame(width: diameter, height: diameter)
    }

    @ViewBuilder
    private func positionScene(kind: String, side: CGFloat) -> some View {
        ZStack {
            Color(hex: 0xEFF6FF)
            switch kind {
            case "pos_up":
                VStack(spacing: side * 0.04) {
                    Text("▲").font(.system(size: side * 0.11, weight: .black)).foregroundColor(Color(hex: 0xF59E0B))
                    coralBall(diameter: side * 0.26)
                    positionBox(width: side * 0.48, height: side * 0.34)
                }
            case "pos_down":
                VStack(spacing: side * 0.04) {
                    positionBox(width: side * 0.48, height: side * 0.34)
                    coralBall(diameter: side * 0.26)
                    Text("▼").font(.system(size: side * 0.11, weight: .black)).foregroundColor(Color(hex: 0xF59E0B))
                }
            case "pos_mid":
                VStack(spacing: side * 0.05) {
                    Text("▼").font(.system(size: side * 0.11, weight: .black)).foregroundColor(Color(hex: 0xF59E0B))
                    HStack(spacing: side * 0.04) {
                        positionBox(width: side * 0.26, height: side * 0.36)
                        coralBall(diameter: side * 0.25)
                        positionBox(width: side * 0.26, height: side * 0.36)
                    }
                }
            case "pos_front":
                ZStack {
                    positionBox(width: side * 0.46, height: side * 0.44, opacity: 0.55)
                        .offset(x: side * 0.09, y: -side * 0.08)
                    coralBall(diameter: side * 0.36)
                        .offset(x: -side * 0.09, y: side * 0.12)
                }
            case "pos_back":
                ZStack {
                    coralBall(diameter: side * 0.30)
                        .offset(x: side * 0.14, y: -side * 0.14)
                    positionBox(width: side * 0.48, height: side * 0.44, opacity: 1.0)
                        .offset(x: -side * 0.04, y: side * 0.08)
                }
            case "pos_in":
                ZStack {
                    positionBox(width: side * 0.58, height: side * 0.54, hollow: true)
                    coralBall(diameter: side * 0.28)
                }
            default:
                HStack(alignment: .bottom, spacing: side * 0.06) {
                    positionBox(width: side * 0.42, height: side * 0.44, hollow: true)
                    VStack(spacing: side * 0.04) {
                        Text("↗").font(.system(size: side * 0.14, weight: .black)).foregroundColor(Color(hex: 0xF59E0B))
                        coralBall(diameter: side * 0.26)
                    }
                }
            }
        }
    }
}

private struct SmileArc: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY)
        )
        return path
    }
}

private struct TriangleRoof: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }
}
