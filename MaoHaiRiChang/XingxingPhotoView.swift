import SwiftUI
import UIKit

/// 星星真照片伪3D形象：TimelineView 驱动呼吸/摇摆/歪头/走路弹跳，
/// 拖动 3D 倾斜 + 背景反向视差（parallaxX 回传给父视图）。
struct XingxingPhotoView: View {
    var pose: String = "stand"
    var isSleeping: Bool = false
    var bounceToken: Int = 0
    var heartToken: Int = 0
    var ballToken: Int = 0
    var walkToken: Int = 0
    var targetX: CGFloat = 0
    var runToken: Int = 0
    var dogHeight: CGFloat = 300
    var accessory: String = ""
    var bathToken: Int = 0
    var brushToken: Int = 0
    var trickToken: Int = 0
    var trickName: String = ""
    @Binding var parallaxX: CGFloat

    @State private var bounceY: CGFloat = 0
    @State private var tilt: CGSize = .zero
    @State private var showHearts: Bool = false
    @State private var showBall: Bool = false
    @State private var ballOffset: CGSize = CGSize(width: 140, height: -30)
    @State private var wiggle: Double = 0
    @State private var dogX: CGFloat = 0
    @State private var walkingUntil: Date = .distantPast
    @State private var walkDirection: CGFloat = 1
    @State private var runningUntil: Date = .distantPast
    @State private var showBubbles: Bool = false
    @State private var trickSpin: Double = 0
    @State private var trickRoll: Double = 0
    @State private var pawUp: Bool = false

    private var isRunning: Bool { Date() < runningUntil && !isSleeping }
    private var isWalking: Bool { Date() < walkingUntil && !isSleeping }
    private var imageName: String {
        if isSleeping || pose == "sleep" { return "xingxing_sleep" }
        if isRunning { return "xingxing_run" }
        if isWalking { return "xingxing_walk" }
        switch pose {
        case "sit": return "xingxing_sit"
        case "lie": return "xingxing_lie"
        case "boardwalk": return "xingxing_boardwalk"
        case "snowface": return "xingxing_snowface"
        default: return "xingxing_stand"
        }
    }
    private func loadPose(_ name: String) -> UIImage? {
        if let img = UIImage(named: name) { return img }
        if let path = Bundle.main.path(forResource: name, ofType: "png") {
            return UIImage(contentsOfFile: path)
        }
        return nil
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let calm: Double = isSleeping ? 0.35 : 1.0
            // 呼吸：约 3.2 秒一个周期，睡觉更慢更浅
            let breath = 1.0 + 0.016 * calm * sin(t * 2 * .pi / (isSleeping ? 4.6 : 3.2))
            // 身体左右轻摇（锚点在脚底）
            let sway = 1.1 * calm * sin(t * 2 * .pi / 5.4)
            // 偶尔歪头：每 7 秒一次小角度弹性倾斜
            let headPhase = sin(t * 2 * .pi / 7.0)
            let headTilt = 3.6 * calm * pow(max(0, headPhase), 6) * (sin(t * 2 * .pi / 14.0) > 0 ? 1 : -1)
            // 待机缓慢上下浮动
            let bob = CGFloat(2.6 * calm * sin(t * 2 * .pi / 2.8))
            // 走路弹跳 + 前倾
            let walking = isWalking || isRunning
            let walkBounce = walking ? CGFloat(-abs(sin(t * (isRunning ? 13.0 : 9.0))) * (isRunning ? 17 : 11)) : 0
            let walkLean = walking ? Double(walkDirection) * 2.6 : 0
            let lift = bounceY + walkBounce
            let shadowScale = max(0.55, 1.0 + lift / 90.0)

            ZStack {
                // 地面椭圆阴影，随跳跃/走路缩小变淡，融合背景
                Ellipse()
                    .fill(Color.black.opacity(0.30 * Double(shadowScale)))
                    .frame(width: dogHeight * 0.62 * shadowScale, height: 26)
                    .blur(radius: 7)
                    .offset(x: dogX, y: dogHeight * 0.50)

                if let img = loadPose(imageName) ?? loadPose("xingxing_stand") {
                    // walk 图朝左、run 图朝右，按移动方向水平翻转
                    let sidePose = imageName == "xingxing_walk" || imageName == "xingxing_run"
                    let nativeFacing: CGFloat = imageName == "xingxing_walk" ? -1 : 1
                    let flip: CGFloat = sidePose ? walkDirection * nativeFacing : 1
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFit()
                        .frame(width: isSleeping ? dogHeight * 1.25 : (sidePose ? dogHeight * 1.18 : dogHeight * 0.86),
                               height: sidePose ? dogHeight * 0.78 : dogHeight)
                        .scaleEffect(x: flip * CGFloat(2 - breath), y: breath, anchor: .bottom)
                        .rotationEffect(.degrees(sway + headTilt + walkLean + wiggle + trickRoll), anchor: .bottom)
                        .rotation3DEffect(.degrees(trickSpin), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
                        .rotation3DEffect(.degrees(Double(tilt.width) / 5.5), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
                        .rotation3DEffect(.degrees(Double(-tilt.height) / 10), axis: (x: 1, y: 0, z: 0), perspective: 0.6)
                        .offset(x: dogX + tilt.width * 0.4, y: lift + bob + tilt.height * 0.2 + (sidePose ? dogHeight * 0.11 : 0))
                        .shadow(color: .black.opacity(0.28), radius: 13, x: 0, y: 12)
                        .animation(.easeInOut(duration: 0.22), value: imageName)
                    accessoryOverlay
                        .offset(x: dogX + tilt.width * 0.4, y: lift + bob + tilt.height * 0.2)
                    if showBubbles {
                        ZStack {
                            ForEach(0..<14, id: \.self) { i in
                                Text("🫧").font(.system(size: CGFloat(18 + (i % 4) * 7)))
                                    .offset(x: dogX + CGFloat((i * 53) % 170 - 85),
                                            y: -dogHeight * 0.42 + CGFloat((i * 37) % 150))
                                    .opacity(0.9)
                            }
                        }.transition(.opacity)
                    }
                    if pawUp {
                        Text("🐾").font(.system(size: 46))
                            .offset(x: dogX + 78, y: -dogHeight * 0.18)
                            .transition(.scale)
                    }
                } else {
                    GoldenRetrieverView(isSleeping: isSleeping, bounceToken: bounceToken,
                                        heartToken: heartToken, ballToken: ballToken)
                        .offset(x: dogX, y: lift + bob)
                }

                if showHearts {
                    ZStack {
                        Text("❤️").font(.system(size: 30)).offset(x: dogX - 95, y: -dogHeight * 0.42)
                        Text("💛").font(.system(size: 24)).offset(x: dogX + 95, y: -dogHeight * 0.36)
                        Text("🧡").font(.system(size: 26)).offset(x: dogX + 62, y: -dogHeight * 0.56)
                        Text("💙").font(.system(size: 20)).offset(x: dogX - 62, y: -dogHeight * 0.58)
                    }
                    .transition(.opacity)
                }
                if showBall {
                    Text("🎾").font(.system(size: 44)).offset(ballOffset)
                }
                if isSleeping {
                    Text("💤").font(.system(size: 40)).offset(x: dogX + 112, y: -dogHeight * 0.44)
                }
            }
            .frame(width: 330, height: dogHeight + 30)
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 8)
                .onChanged { v in
                    tilt = CGSize(width: max(-80, min(80, v.translation.width)),
                                  height: max(-50, min(50, v.translation.height)))
                    parallaxX = tilt.width
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.55)) {
                        tilt = .zero
                        parallaxX = 0
                    }
                }
        )
        .onChange(of: targetX) { x in
            walkDirection = x >= dogX ? 1 : -1
            let distance = abs(x - dogX)
            walkingUntil = Date().addingTimeInterval(max(0.35, Double(distance) / 160.0))
            withAnimation(.spring(response: 0.75, dampingFraction: 0.78)) { dogX = x }
        }
        .onChange(of: bounceToken) { _ in jump(height: -27) }
        .onChange(of: runToken) { _ in
            runningUntil = Date().addingTimeInterval(0.9)
            walkingUntil = Date().addingTimeInterval(0.9)
            jump(height: -46)
        }
        .onChange(of: heartToken) { _ in
            showHearts = true
            jump(height: -20)
            // 摸摸时快速抖动
            for (i, angle) in [4.5, -4.5, 3.0, -2.0, 0.0].enumerated() {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.09) {
                    withAnimation(.spring(response: 0.16, dampingFraction: 0.5)) { wiggle = angle }
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { showHearts = false }
        }
        .onChange(of: bathToken) { _ in
            showBubbles = true
            jump(height: -22)
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { showBubbles = false }
        }
        .onChange(of: brushToken) { _ in jump(height: -14) }
        .onChange(of: trickToken) { _ in
            switch trickName {
            case "spin":
                withAnimation(.easeInOut(duration: 0.9)) { trickSpin += 360 }
                jump(height: -30)
            case "handshake":
                pawUp = true; jump(height: -16)
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { pawUp = false }
            case "playdead":
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) { trickRoll = 72 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.55)) { trickRoll = 0 }
                }
            default: jump(height: -20)
            }
        }
        .onChange(of: ballToken) { _ in
            showBall = true
            ballOffset = CGSize(width: 155, height: -55)
            withAnimation(.easeIn(duration: 0.45)) {
                ballOffset = CGSize(width: dogX + 42, height: dogHeight * 0.36)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { showBall = false }
        }
    }

    @ViewBuilder private var accessoryOverlay: some View {
        // 装扮叠加：按姿态大致定位头部/脖子（以站立图为基准微调）
        let headY = -dogHeight * 0.40
        let neckY = -dogHeight * 0.24
        switch accessory {
        case "scarf":
            ZStack {
                Capsule().fill(Color(red: 0.85, green: 0.25, blue: 0.28))
                    .frame(width: dogHeight * 0.34, height: 26)
                Capsule().fill(Color(red: 0.95, green: 0.75, blue: 0.30))
                    .frame(width: dogHeight * 0.34, height: 7).offset(y: 6)
                RoundedRectangle(cornerRadius: 6).fill(Color(red: 0.85, green: 0.25, blue: 0.28))
                    .frame(width: 24, height: 58).offset(x: dogHeight * 0.13, y: 34)
            }.offset(y: neckY).shadow(color: .black.opacity(0.2), radius: 4, y: 3)
        case "hat":
            ZStack {
                Ellipse().fill(Color(red: 0.25, green: 0.45, blue: 0.75))
                    .frame(width: dogHeight * 0.36, height: 22)
                RoundedRectangle(cornerRadius: 14).fill(Color(red: 0.30, green: 0.52, blue: 0.82))
                    .frame(width: dogHeight * 0.24, height: 52).offset(y: -26)
                Circle().fill(Color.white).frame(width: 18, height: 18).offset(y: -56)
            }.offset(y: headY - 14).rotationEffect(.degrees(-8))
        case "glasses":
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 12).fill(Color.black.opacity(0.82)).frame(width: 52, height: 34)
                Rectangle().fill(Color.black).frame(width: 16, height: 6)
                RoundedRectangle(cornerRadius: 12).fill(Color.black.opacity(0.82)).frame(width: 52, height: 34)
            }.offset(y: headY + 16)
        case "bow":
            ZStack {
                Ellipse().fill(Color(red: 0.96, green: 0.45, blue: 0.65))
                    .frame(width: 44, height: 30).rotationEffect(.degrees(-28)).offset(x: -20)
                Ellipse().fill(Color(red: 0.96, green: 0.45, blue: 0.65))
                    .frame(width: 44, height: 30).rotationEffect(.degrees(28)).offset(x: 20)
                Circle().fill(Color(red: 0.90, green: 0.30, blue: 0.52)).frame(width: 18, height: 18)
            }.offset(x: dogHeight * 0.16, y: headY - 8)
        case "crown":
            ZStack {
                Path { p in
                    p.move(to: CGPoint(x: 0, y: 34)); p.addLine(to: CGPoint(x: 0, y: 8))
                    p.addLine(to: CGPoint(x: 16, y: 24)); p.addLine(to: CGPoint(x: 32, y: 2))
                    p.addLine(to: CGPoint(x: 48, y: 24)); p.addLine(to: CGPoint(x: 64, y: 8))
                    p.addLine(to: CGPoint(x: 64, y: 34)); p.closeSubpath()
                }.fill(LinearGradient(colors: [Color(red: 1.0, green: 0.85, blue: 0.30),
                                               Color(red: 0.90, green: 0.62, blue: 0.12)],
                                      startPoint: .top, endPoint: .bottom))
                .frame(width: 64, height: 36)
                Circle().fill(Color.red).frame(width: 9, height: 9).offset(y: 8)
                Circle().fill(Color.blue).frame(width: 7, height: 7).offset(x: -18, y: 10)
                Circle().fill(Color.green).frame(width: 7, height: 7).offset(x: 18, y: 10)
            }.offset(y: headY - 26).rotationEffect(.degrees(-6))
            .shadow(color: .black.opacity(0.2), radius: 4, y: 3)
        case "wings":
            ZStack {
                Ellipse().fill(Color.white.opacity(0.92)).frame(width: 92, height: 40)
                    .rotationEffect(.degrees(-32)).offset(x: -dogHeight * 0.24, y: -6)
                Ellipse().fill(Color.white.opacity(0.85)).frame(width: 78, height: 34)
                    .rotationEffect(.degrees(-14)).offset(x: -dogHeight * 0.22, y: 16)
                Ellipse().fill(Color.white.opacity(0.92)).frame(width: 92, height: 40)
                    .rotationEffect(.degrees(32)).offset(x: dogHeight * 0.24, y: -6)
                Ellipse().fill(Color.white.opacity(0.85)).frame(width: 78, height: 34)
                    .rotationEffect(.degrees(14)).offset(x: dogHeight * 0.22, y: 16)
            }.offset(y: neckY + 6).shadow(color: .black.opacity(0.18), radius: 5, y: 3)
        default:
            EmptyView()
        }
    }

    private func jump(height: CGFloat) {
        guard !isSleeping else { return }
        withAnimation(.spring(response: 0.27, dampingFraction: 0.45)) { bounceY = height }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.27) {
            withAnimation(.spring(response: 0.36, dampingFraction: 0.55)) { bounceY = 0 }
        }
    }
}
