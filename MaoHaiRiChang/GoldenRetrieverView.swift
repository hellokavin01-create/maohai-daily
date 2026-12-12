import SwiftUI

/// 用 SwiftUI 图形绘制的金毛寻回犬：
/// 金黄色长毛、垂耳、浅色胸毛、温顺笑脸、吐舌头。
struct GoldenRetrieverView: View {
    var isSleeping: Bool = false
    var bounceToken: Int = 0
    var heartToken: Int = 0
    var ballToken: Int = 0

    @State private var bounceOffset: CGFloat = 0
    @State private var tailAngle: Double = -12
    @State private var showHearts: Bool = false
    @State private var ballOffset: CGSize = CGSize(width: 130, height: 60)
    @State private var showBall: Bool = false
    @State private var blink: Bool = false

    // 金毛配色
    private let fur = Color(red: 0.96, green: 0.76, blue: 0.42)        // 金黄色
    private let furDark = Color(red: 0.85, green: 0.60, blue: 0.28)    // 耳毛深金
    private let furLight = Color(red: 1.0, green: 0.90, blue: 0.70)    // 浅色胸毛/口鼻
    private let noseColor = Color(red: 0.16, green: 0.12, blue: 0.10)

    var body: some View {
        ZStack {
            dogBody
                .offset(y: bounceOffset)
            if showHearts {
                hearts
            }
            if showBall {
                Text("🎾")
                    .font(.system(size: 44))
                    .offset(ballOffset)
            }
            if isSleeping {
                Text("💤")
                    .font(.system(size: 40))
                    .offset(x: 95, y: -120)
            }
        }
        .frame(width: 320, height: 320)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.45).repeatForever(autoreverses: true)) {
                tailAngle = 14
            }
            startBlinking()
        }
        .onChange(of: bounceToken) { _ in
            guard !isSleeping else { return }
            withAnimation(.spring(response: 0.28, dampingFraction: 0.45)) {
                bounceOffset = -26
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) {
                    bounceOffset = 0
                }
            }
        }
        .onChange(of: heartToken) { _ in
            showHearts = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                showHearts = false
            }
        }
        .onChange(of: ballToken) { _ in
            showBall = true
            ballOffset = CGSize(width: 150, height: -40)
            withAnimation(.easeIn(duration: 0.45)) {
                ballOffset = CGSize(width: 40, height: 95)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                showBall = false
            }
        }
    }

    // MARK: - 狗狗本体

    private var dogBody: some View {
        ZStack {
            // 尾巴（蓬松的金毛大尾巴，左右摇摆）
            Capsule()
                .fill(furDark)
                .frame(width: 34, height: 110)
                .rotationEffect(.degrees(38 + tailAngle), anchor: .bottom)
                .offset(x: 92, y: 62)

            // 身体
            Ellipse()
                .fill(fur)
                .frame(width: 180, height: 150)
                .offset(y: 78)

            // 浅色胸毛
            Ellipse()
                .fill(furLight)
                .frame(width: 96, height: 116)
                .offset(y: 88)

            // 前腿
            Capsule()
                .fill(fur)
                .frame(width: 36, height: 92)
                .offset(x: -44, y: 128)
            Capsule()
                .fill(fur)
                .frame(width: 36, height: 92)
                .offset(x: 44, y: 128)
            // 爪子
            Ellipse().fill(furLight).frame(width: 46, height: 26).offset(x: -46, y: 172)
            Ellipse().fill(furLight).frame(width: 46, height: 26).offset(x: 46, y: 172)

            // 垂耳（金毛标志性的长垂耳）
            Ellipse()
                .fill(furDark)
                .frame(width: 52, height: 118)
                .rotationEffect(.degrees(14))
                .offset(x: -82, y: -34)
            Ellipse()
                .fill(furDark)
                .frame(width: 52, height: 118)
                .rotationEffect(.degrees(-14))
                .offset(x: 82, y: -34)

            // 头
            Circle()
                .fill(fur)
                .frame(width: 168, height: 168)
                .offset(y: -52)

            // 头顶呆毛
            Capsule()
                .fill(furDark)
                .frame(width: 14, height: 40)
                .rotationEffect(.degrees(-18))
                .offset(x: -8, y: -140)
            Capsule()
                .fill(furDark)
                .frame(width: 14, height: 34)
                .rotationEffect(.degrees(16))
                .offset(x: 14, y: -138)

            // 口鼻（浅色）
            Ellipse()
                .fill(furLight)
                .frame(width: 96, height: 72)
                .offset(y: -14)

            // 鼻子
            Ellipse()
                .fill(noseColor)
                .frame(width: 34, height: 24)
                .offset(y: -34)

            // 嘴巴 + 舌头（温顺笑脸）
            if isSleeping {
                Capsule()
                    .fill(noseColor.opacity(0.55))
                    .frame(width: 26, height: 5)
                    .offset(y: -2)
            } else {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(red: 0.98, green: 0.55, blue: 0.62))
                    .frame(width: 34, height: 42)
                    .offset(y: 8)
                Capsule()
                    .fill(Color(red: 0.92, green: 0.42, blue: 0.50))
                    .frame(width: 5, height: 26)
                    .offset(y: 10)
            }

            // 眼睛
            if isSleeping || blink {
                Capsule().fill(noseColor).frame(width: 26, height: 6).offset(x: -42, y: -72)
                Capsule().fill(noseColor).frame(width: 26, height: 6).offset(x: 42, y: -72)
            } else {
                ZStack {
                    Circle().fill(noseColor).frame(width: 22, height: 26)
                    Circle().fill(Color.white).frame(width: 8, height: 8).offset(x: 5, y: -6)
                }
                .offset(x: -42, y: -72)
                ZStack {
                    Circle().fill(noseColor).frame(width: 22, height: 26)
                    Circle().fill(Color.white).frame(width: 8, height: 8).offset(x: 5, y: -6)
                }
                .offset(x: 42, y: -72)
            }

            // 腮红
            Ellipse()
                .fill(Color(red: 1.0, green: 0.62, blue: 0.58).opacity(0.55))
                .frame(width: 34, height: 20)
                .offset(x: -66, y: -34)
            Ellipse()
                .fill(Color(red: 1.0, green: 0.62, blue: 0.58).opacity(0.55))
                .frame(width: 34, height: 20)
                .offset(x: 66, y: -34)

            // 项圈 + 小星星吊坠（呼应名字「星星」）
            Capsule()
                .fill(Color(red: 0.95, green: 0.45, blue: 0.42))
                .frame(width: 104, height: 20)
                .offset(y: 34)
            Text("⭐")
                .font(.system(size: 26))
                .offset(y: 54)
        }
    }

    private var hearts: some View {
        ZStack {
            Text("❤️").font(.system(size: 30)).offset(x: -90, y: -110)
            Text("💛").font(.system(size: 24)).offset(x: 90, y: -90)
            Text("🧡").font(.system(size: 26)).offset(x: 60, y: -150)
            Text("❤️").font(.system(size: 20)).offset(x: -60, y: -160)
        }
        .transition(.opacity)
    }

    private func startBlinking() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) {
            blink = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                blink = false
                startBlinking()
            }
        }
    }
}
