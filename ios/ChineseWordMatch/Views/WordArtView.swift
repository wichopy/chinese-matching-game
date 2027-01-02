import SwiftUI

/// Renders native kid-friendly vector & emoji illustrations for all 100 words.
struct WordArtView: View {
    let artKey: String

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
        switch artKey {
        // MARK: Colors
        case "palette":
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
        case "color_blue":
            colorBlob(bg: 0xDBEAFE, fill: 0x3B82F6, stroke: 0x1D4ED8, face: .white, side: side)
        case "color_green":
            colorBlob(bg: 0xDCFCE7, fill: 0x22C55E, stroke: 0x15803D, face: .white, side: side)
        case "color_yellow":
            colorBlob(bg: 0xFEF9C3, fill: 0xFACC15, stroke: 0xCA8A04, face: Color(hex: 0x713F12), side: side)
        case "color_white":
            colorBlob(bg: 0xE2E8F0, fill: 0xFFFFFF, stroke: 0x94A3B8, face: Color(hex: 0x475569), side: side)
        case "color_purple":
            colorBlob(bg: 0xF3E8FF, fill: 0xA855F7, stroke: 0x7E22CE, face: .white, side: side)
        case "color_red":
            colorBlob(bg: 0xFEE2E2, fill: 0xEF4444, stroke: 0xB91C1C, face: .white, side: side)

        // MARK: Montessori Positions (Box + Coral Ball)
        case "pos_up", "pos_mid", "pos_down", "pos_front", "pos_back", "pos_in", "pos_out":
            positionScene(kind: artKey, side: side)

        // MARK: Time & Clocks
        case "clock1030":
            ZStack {
                Color(hex: 0xEEF2FF)
                VStack(spacing: side * 0.04) {
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .overlay(Circle().stroke(Color(hex: 0x4F46E5), lineWidth: max(2.5, side * 0.04)))
                        // Hour hand (10:30 -> -45 deg from 12)
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color(hex: 0x1E293B))
                            .frame(width: max(2.5, side * 0.04), height: side * 0.19)
                            .offset(y: -side * 0.08)
                            .rotationEffect(.degrees(-45))
                        // Minute hand (pointing at 6)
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
        case "now":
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
        case "morning":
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
        case "noon":
            ZStack {
                Color(hex: 0xBAE6FD)
                VStack(spacing: side * 0.08) {
                    Text("☀️")
                        .font(.system(size: side * 0.44))
                    badgeLabel("12:00", bg: Color(hex: 0x0284C7), fg: .white, side: side)
                }
            }
        case "afternoon":
            ZStack {
                Color(hex: 0xFFEDD5)
                VStack(spacing: side * 0.06) {
                    Text("🌤️")
                        .font(.system(size: side * 0.48))
                    badgeLabel("PM", bg: Color(hex: 0xEA580C), fg: .white, side: side)
                }
            }
        case "night":
            ZStack {
                Color(hex: 0x1E1B4B)
                Text("🌙")
                    .font(.system(size: side * 0.50))
                Text("⭐")
                    .font(.system(size: side * 0.16))
                    .offset(x: -side * 0.28, y: -side * 0.24)
                Text("✨")
                    .font(.system(size: side * 0.14))
                    .offset(x: side * 0.28, y: -side * 0.20)
                Text("✨")
                    .font(.system(size: side * 0.14))
                    .offset(x: -side * 0.24, y: side * 0.26)
            }
        case "tomorrow":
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

        // MARK: Aches & Body
        case "toothache": acheScene(emoji: "🦷", label: "Ouch!", side: side)
        case "tummyache": acheScene(emoji: "🤢", label: "Tummy!", side: side)
        case "handache": acheScene(emoji: "✋", label: "Hand!", side: side)
        case "legache": acheScene(emoji: "🦵", label: "Leg!", side: side)
        case "whatswrong": emojiScene(bg: 0xFEF9C3, emoji: "😟", badge: "❓", side: side)
        case "head": emojiScene(bg: 0xFFEDD5, emoji: "🧒", side: side)
        case "ear": emojiScene(bg: 0xFCE7F3, emoji: "👂", side: side)
        case "mouth": emojiScene(bg: 0xFFE4E6, emoji: "👄", side: side)
        case "nose": emojiScene(bg: 0xFEF3C7, emoji: "👃", side: side)
        case "eyes": emojiScene(bg: 0xE0F2FE, emoji: "👀", side: side)
        case "tail": emojiScene(bg: 0xFEF3C7, emoji: "🦊", badge: "❗", side: side)

        // MARK: Food & Tastes
        case "carrot": emojiScene(bg: 0xFFEDD5, emoji: "🥕", side: side)
        case "cucumber": emojiScene(bg: 0xDCFCE7, emoji: "🥒", side: side)
        case "onion": emojiScene(bg: 0xF3E8FF, emoji: "🧅", side: side)
        case "potato": emojiScene(bg: 0xFEF3C7, emoji: "🥔", side: side)
        case "broccoli": emojiScene(bg: 0xDCFCE7, emoji: "🥦", side: side)
        case "tomato": emojiScene(bg: 0xFEE2E2, emoji: "🍅", side: side)
        case "watermelon": emojiScene(bg: 0xDCFCE7, emoji: "🍉", side: side)
        case "dish": emojiScene(bg: 0xFEF9C3, emoji: "🥗", side: side)
        case "soup": emojiScene(bg: 0xFFEDD5, emoji: "🍲", side: side)
        case "juice": emojiScene(bg: 0xFEF3C7, emoji: "🧃", side: side)
        case "yummy": emojiScene(bg: 0xFEF9C3, emoji: "😋", badge: "🍕", side: side)
        case "tastydrink": emojiScene(bg: 0xE0F2FE, emoji: "🧋", badge: "😋", side: side)
        case "sour": emojiScene(bg: 0xFEF9C3, emoji: "🍋", badge: "😖", side: side)
        case "sweet": emojiScene(bg: 0xFCE7F3, emoji: "🍭", badge: "🧁", side: side)
        case "bitter": emojiScene(bg: 0xECFCCB, emoji: "☕️", badge: "😫", side: side)
        case "spicy": emojiScene(bg: 0xFEE2E2, emoji: "🌶️", badge: "🔥", side: side)
        case "salty": emojiScene(bg: 0xF1F5F9, emoji: "🧂", badge: "🥨", side: side)

        // MARK: Sports & Routine
        case "run": emojiScene(bg: 0xE0F2FE, emoji: "🏃", side: side)
        case "soccer": emojiScene(bg: 0xDCFCE7, emoji: "⚽️", side: side)
        case "skate": emojiScene(bg: 0xE0F2FE, emoji: "⛸️", side: side)
        case "pingpong": emojiScene(bg: 0xFFEDD5, emoji: "🏓", side: side)
        case "swim": emojiScene(bg: 0xCFFAFE, emoji: "🏊", side: side)
        case "wakeup": emojiScene(bg: 0xFEF9C3, emoji: "⏰", badge: "☀️", side: side)
        case "bath": emojiScene(bg: 0xE0F2FE, emoji: "🛁", badge: "🫧", side: side)
        case "goschool": emojiScene(bg: 0xFEF3C7, emoji: "🎒", badge: "🏫", side: side)
        case "gohome": emojiScene(bg: 0xDCFCE7, emoji: "🏡", badge: "🚶", side: side)
        case "sleep": emojiScene(bg: 0xE0E7FF, emoji: "😴", badge: "💤", side: side)

        // MARK: Animals, Toys & Items
        case "doll": emojiScene(bg: 0xFCE7F3, emoji: "🎎", side: side)
        case "teddy": emojiScene(bg: 0xFEF3C7, emoji: "🧸", side: side)
        case "cat": emojiScene(bg: 0xFFEDD5, emoji: "🐱", side: side)
        case "dog": emojiScene(bg: 0xFEF3C7, emoji: "🐶", side: side)
        case "bird": emojiScene(bg: 0xE0F2FE, emoji: "🐦", side: side)
        case "book": emojiScene(bg: 0xDBEAFE, emoji: "📖", side: side)
        case "pen": emojiScene(bg: 0xFEF9C3, emoji: "✏️", side: side)
        case "phone": emojiScene(bg: 0xE0E7FF, emoji: "☎️", side: side)

        // MARK: Vehicles
        case "car": emojiScene(bg: 0xFEE2E2, emoji: "🚗", side: side)
        case "subway": emojiScene(bg: 0xE0E7FF, emoji: "🚇", side: side)
        case "train": emojiScene(bg: 0xDCFCE7, emoji: "🚂", side: side)
        case "ship": emojiScene(bg: 0xCFFAFE, emoji: "🚢", side: side)
        case "plane": emojiScene(bg: 0xE0F2FE, emoji: "✈️", side: side)

        // MARK: People, Feelings & Holidays
        case "like": emojiScene(bg: 0xFFE4E6, emoji: "❤️", badge: "🥰", side: side)
        case "happy": emojiScene(bg: 0xFEF9C3, emoji: "😄", badge: "✨", side: side)
        case "we": emojiScene(bg: 0xE0F2FE, emoji: "👧👦", scale: 0.37, side: side)
        case "howold": emojiScene(bg: 0xFCE7F3, emoji: "🎂", badge: "❓", side: side)
        case "birthday": emojiScene(bg: 0xFCE7F3, emoji: "🎂", badge: "🎈", side: side)
        case "christmas": emojiScene(bg: 0xDCFCE7, emoji: "🎄", badge: "🎅", side: side)
        case "newyear": emojiScene(bg: 0xE0E7FF, emoji: "🎆", badge: "🎉", side: side)
        case "cny": emojiScene(bg: 0xFEE2E2, emoji: "🏮", badge: "🧧", side: side)
        case "mothersday": emojiScene(bg: 0xFCE7F3, emoji: "💐", badge: "👩", side: side)
        case "teacher": emojiScene(bg: 0xFEF3C7, emoji: "👩‍🏫", side: side)
        case "welcome": emojiScene(bg: 0xDCFCE7, emoji: "🤗", badge: "👋", side: side)
        case "alittle":
            ZStack {
                Color(hex: 0xF3E8FF)
                VStack(spacing: side * 0.04) {
                    Text("🤏")
                        .font(.system(size: side * 0.46))
                    badgeLabel("A LITTLE", bg: Color(hex: 0x9333EA), fg: .white, side: side)
                }
            }
        case "hungry": emojiScene(bg: 0xFFEDD5, emoji: "🤤", badge: "🍽️", side: side)
        case "thirsty": emojiScene(bg: 0xCFFAFE, emoji: "🥵", badge: "💧", side: side)
        case "sleepy": emojiScene(bg: 0xE0E7FF, emoji: "🥱", badge: "💤", side: side)
        case "tired": emojiScene(bg: 0xF1F5F9, emoji: "😮‍💨", badge: "💦", side: side)

        // MARK: Places & Cities
        case "wantgo": emojiScene(bg: 0xE0F2FE, emoji: "🗺️", badge: "💭", side: side)
        case "where": emojiScene(bg: 0xFEF3C7, emoji: "🧭", badge: "❓", side: side)
        case "zoo": emojiScene(bg: 0xDCFCE7, emoji: "🦁", badge: "🦒", side: side)
        case "beach": emojiScene(bg: 0xCFFAFE, emoji: "🏖️", badge: "🌊", side: side)
        case "market": emojiScene(bg: 0xFEF3C7, emoji: "🛒", badge: "🍎", side: side)
        case "park": emojiScene(bg: 0xDCFCE7, emoji: "🏞️", badge: "🌳", side: side)
        case "amusement": emojiScene(bg: 0xFCE7F3, emoji: "🎡", badge: "🎢", side: side)
        case "myhome": emojiScene(bg: 0xFFEDD5, emoji: "🏠", badge: "❤️", side: side)
        case "chschool":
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
        case "beijing":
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
        case "shanghai":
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
        case "hongkong":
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

        default:
            emojiScene(bg: 0xF1F5F9, emoji: "⭐️", side: side)
        }
    }

    // MARK: - Helpers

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
                Text(emoji)
                    .font(.system(size: side * 0.42))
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

    private func colorBlob(bg: UInt, fill: UInt, stroke: UInt, face: Color, side: CGFloat) -> some View {
        ZStack {
            Color(hex: bg)
            Circle()
                .fill(Color(hex: fill))
                .overlay(Circle().stroke(Color(hex: stroke), lineWidth: max(2.5, side * 0.035)))
                .frame(width: side * 0.64, height: side * 0.64)
            // Smiling face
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
        RoundedRectangle(cornerRadius: max(5, width * 0.14), style: .continuous)
            .fill(hollow ? Color(hex: 0xDBEAFE) : Color(hex: 0x60A5FA).opacity(opacity))
            .overlay(
                RoundedRectangle(cornerRadius: max(5, width * 0.14), style: .continuous)
                    .stroke(Color(hex: 0x1D4ED8).opacity(opacity), lineWidth: max(2, width * 0.06))
            )
            .frame(width: width, height: height)
    }

    private func coralBall(diameter: CGFloat) -> some View {
        Circle()
            .fill(Color(hex: 0xFB7185))
            .overlay(Circle().stroke(Color(hex: 0xBE123C), lineWidth: max(2, diameter * 0.11)))
            .overlay(
                Circle()
                    .fill(Color.white.opacity(0.6))
                    .frame(width: diameter * 0.28, height: diameter * 0.28)
                    .offset(x: -diameter * 0.18, y: -diameter * 0.18)
            )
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
            default: // pos_out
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
