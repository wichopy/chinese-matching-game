import SwiftUI

struct ConfettiView: View {
    private struct Piece {
        let startX: CGFloat
        let startY: CGFloat
        let width: CGFloat
        let height: CGFloat
        let vx: CGFloat
        let vy: CGFloat
        let rotationSpeed: Double
        let color: Color
    }

    @State private var startDate = Date()
    private let pieces: [Piece]

    init() {
        let palette: [Color] = [
            Color(hex: 0xFF5D7D), Color(hex: 0xFACC15), Color(hex: 0x38BDF8),
            Color(hex: 0x34D399), Color(hex: 0xA855F7), Color(hex: 0xFB923C)
        ]
        self.pieces = (0..<95).map { _ in
            Piece(
                startX: CGFloat.random(in: 0...1),
                startY: CGFloat.random(in: -0.45...(-0.02)),
                width: CGFloat.random(in: 7...13),
                height: CGFloat.random(in: 5...10),
                vx: CGFloat.random(in: -90...90),
                vy: CGFloat.random(in: 170...320),
                rotationSpeed: Double.random(in: -260...260),
                color: palette.randomElement() ?? Color(hex: 0xFF5D7D)
            )
        }
    }

    var body: some View {
        TimelineView(.animation) { context in
            let elapsed = max(0, context.date.timeIntervalSince(startDate))
            Canvas { ctx, size in
                guard elapsed < 5.5 else { return }
                let t = CGFloat(elapsed)
                for p in pieces {
                    let x = p.startX * size.width + p.vx * t
                    let y = p.startY * size.height + p.vy * t + 140 * t * t
                    guard y < size.height + 40 else { continue }
                    let angle = Angle.degrees(p.rotationSpeed * elapsed)
                    var pieceCtx = ctx
                    pieceCtx.translateBy(x: x, y: y)
                    pieceCtx.rotate(by: angle)
                    let rect = CGRect(x: -p.width / 2, y: -p.height / 2, width: p.width, height: p.height)
                    pieceCtx.fill(Path(roundedRect: rect, cornerRadius: 2), with: .color(p.color))
                }
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
        .onAppear { startDate = Date() }
    }
}
