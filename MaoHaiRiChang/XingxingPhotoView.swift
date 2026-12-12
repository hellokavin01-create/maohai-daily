import SwiftUI
import UIKit

/// 星星真照片伪3D形象：呼吸、拖动倾斜视差、跳跃、地面阴影。
struct XingxingPhotoView: View {
    var pose: String = "stand"
    var isSleeping: Bool = false
    var bounceToken: Int = 0
    var heartToken: Int = 0
    var ballToken: Int = 0
    var walkToken: Int = 0
    var targetX: CGFloat = 0
    var runToken: Int = 0

    @State private var breathing: Bool = false
    @State private var bounceY: CGFloat = 0
    @State private var tilt: CGSize = .zero
    @State private var showHearts: Bool = false
    @State private var showBall: Bool = false
    @State private var ballOffset: CGSize = CGSize(width: 140, height: -30)
    @State private var headTilt: Double = 0
    @State private var dogX: CGFloat = 0

    private var imageName: String {
        if isSleeping || pose == "sleep" { return "xingxing_sleep" }
        return pose == "sit" ? "xingxing_sit" : "xingxing_stand"
    }
    private var uiImage: UIImage? {
        if let img = UIImage(named: imageName) { return img }
        if let path = Bundle.main.path(forResource: imageName, ofType: "png") {
            return UIImage(contentsOfFile: path)
        }
        return nil
    }

    var body: some View {
        ZStack {
            // 地面椭圆阴影，随跳跃缩小变淡
            Ellipse()
                .fill(Color.black.opacity(bounceY < -4 ? 0.16 : 0.30))
                .frame(width: bounceY < -4 ? 150 : 205, height: 30)
                .blur(radius: 7)
                .offset(x: dogX, y: 158)
                .animation(.spring(response: 0.32, dampingFraction: 0.6), value: bounceY)

            if let img = uiImage {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFit()
                    .frame(width: isSleeping ? 315 : 272, height: 322)
                    .scaleEffect(breathing ? 1.018 : 0.992, anchor: .bottom)
                    .rotationEffect(.degrees(headTilt), anchor: .bottom)
                    .rotation3DEffect(.degrees(Double(tilt.width) / 9), axis: (x: 0, y: 1, z: 0), perspective: 0.55)
                    .rotation3DEffect(.degrees(Double(-tilt.height) / 14), axis: (x: 1, y: 0, z: 0), perspective: 0.55)
                    .offset(x: dogX + tilt.width * 0.35, y: bounceY + tilt.height * 0.18)
                    .shadow(color: .black.opacity(0.28), radius: 13, x: 0, y: 12)
                    .animation(.easeInOut(duration: 0.22), value: imageName)
            } else {
                GoldenRetrieverView(isSleeping: isSleeping, bounceToken: bounceToken,
                                    heartToken: heartToken, ballToken: ballToken)
                    .offset(x: dogX, y: bounceY)
            }

            if showHearts {
                ZStack {
                    Text("❤️").font(.system(size: 30)).offset(x: dogX - 95, y: -125)
                    Text("💛").font(.system(size: 24)).offset(x: dogX + 95, y: -105)
                    Text("🧡").font(.system(size: 26)).offset(x: dogX + 62, y: -165)
                    Text("💙").font(.system(size: 20)).offset(x: dogX - 62, y: -172)
                }
                .transition(.opacity)
            }
            if showBall {
                Text("🎾").font(.system(size: 44)).offset(ballOffset)
            }
            if isSleeping {
                Text("💤").font(.system(size: 40)).offset(x: dogX + 112, y: -128)
            }
        }
        .frame(width: 340, height: 340)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 8)
                .onChanged { v in
                    tilt = CGSize(width: max(-70, min(70, v.translation.width)),
                                  height: max(-45, min(45, v.translation.height)))
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.55)) { tilt = .zero }
                }
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 1.55).repeatForever(autoreverses: true)) {
                breathing = true
            }
        }
        .onChange(of: targetX) { x in
            withAnimation(.spring(response: 0.75, dampingFraction: 0.72)) { dogX = x }
        }
        .onChange(of: bounceToken) { _ in jump(height: -27) }
        .onChange(of: runToken) { _ in
            jump(height: -46)
            withAnimation(.spring(response: 0.5, dampingFraction: 0.5)) { headTilt = -4 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.5)) { headTilt = 0 }
            }
        }
        .onChange(of: heartToken) { _ in
            showHearts = true
            withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) { headTilt = 5 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.65) {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.55)) { headTilt = 0 }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { showHearts = false }
        }
        .onChange(of: ballToken) { _ in
            showBall = true
            ballOffset = CGSize(width: 155, height: -55)
            withAnimation(.easeIn(duration: 0.45)) {
                ballOffset = CGSize(width: dogX + 42, height: 105)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { showBall = false }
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
