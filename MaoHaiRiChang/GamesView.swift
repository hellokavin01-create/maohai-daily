import SwiftUI
import UIKit

// MARK: - 接零食小游戏：拖动星星接住掉下来的零食，30 秒
struct CatchGameView: View {
    @ObservedObject var store: PetStore
    @Environment(\.dismiss) private var dismiss
    @State private var dogX: CGFloat = 0
    @State private var treats: [(id: Int, x: CGFloat, y: CGFloat, emoji: String)] = []
    @State private var score = 0
    @State private var timeLeft = 30
    @State private var playing = false
    @State private var nextId = 0
    @State private var tickCount = 0
    private let timer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()
    private let brown = Color(red: 0.36, green: 0.25, blue: 0.16)

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("🍖 接零食").font(.system(size: 22, weight: .heavy, design: .rounded)).foregroundColor(brown)
                Spacer()
                Text("得分 \(score)").font(.system(size: 16, weight: .bold)).foregroundColor(brown)
                Text("⏱ \(timeLeft)s").font(.system(size: 16, weight: .bold)).foregroundColor(brown)
            }
            GeometryReader { geo in
                ZStack {
                    LinearGradient(colors: [Color(red: 0.85, green: 0.93, blue: 1.0),
                                            Color(red: 1.0, green: 0.95, blue: 0.85)],
                                   startPoint: .top, endPoint: .bottom)
                    ForEach(treats, id: \.id) { t in
                        Text(t.emoji).font(.system(size: 34))
                            .position(x: geo.size.width / 2 + t.x, y: t.y)
                    }
                    if let img = loadDog() {
                        Image(uiImage: img).resizable().scaledToFit()
                            .frame(width: 130, height: 130)
                            .position(x: geo.size.width / 2 + dogX, y: geo.size.height - 75)
                    } else {
                        Text("🐕").font(.system(size: 80))
                            .position(x: geo.size.width / 2 + dogX, y: geo.size.height - 75)
                    }
                    if !playing {
                        VStack(spacing: 12) {
                            Text(timeLeft <= 0 ? "时间到！星星接到 \(score) 个零食" : "拖动星星，接住掉下来的零食！")
                                .font(.system(size: 17, weight: .bold, design: .rounded)).foregroundColor(brown)
                                .multilineTextAlignment(.center)
                            Button(timeLeft <= 0 ? "再玩一次" : "开始") { start() }
                                .font(.system(size: 17, weight: .bold)).foregroundColor(.white)
                                .padding(.horizontal, 28).padding(.vertical, 12)
                                .background(brown).clipShape(Capsule())
                        }
                        .padding(20).background(Color.white.opacity(0.9))
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .gesture(DragGesture().onChanged { v in
                    let maxX = geo.size.width / 2 - 60
                    dogX = max(-maxX, min(maxX, v.location.x - geo.size.width / 2))
                })
                .onReceive(timer) { _ in step(height: geo.size.height, width: geo.size.width) }
            }
            Button("关闭") { dismiss() }.foregroundColor(brown)
        }
        .padding(16)
        .background(Color(red: 1.0, green: 0.96, blue: 0.89).ignoresSafeArea())
    }
    private func loadDog() -> UIImage? {
        if let i = UIImage(named: "xingxing_sit.png") { return i }
        if let p = Bundle.main.path(forResource: "xingxing_sit", ofType: "png") { return UIImage(contentsOfFile: p) }
        return nil
    }
    private func start() {
        score = 0; timeLeft = 30; treats = []; tickCount = 0; playing = true
    }
    private func step(height: CGFloat, width: CGFloat) {
        guard playing else { return }
        tickCount += 1
        if tickCount % 20 == 0 {
            timeLeft -= 1
            if timeLeft <= 0 {
                playing = false
                store.gameReward(coins: score * 3, score: score, game: "catch")
                return
            }
        }
        if tickCount % 16 == 0 {
            let emojis = ["🍖", "🦴", "🍗", "🧀", "🥩"]
            treats.append((id: nextId, x: CGFloat.random(in: -width/2+40...width/2-40),
                           y: -20, emoji: emojis.randomElement() ?? "🍖"))
            nextId += 1
        }
        var kept: [(id: Int, x: CGFloat, y: CGFloat, emoji: String)] = []
        for var t in treats {
            t.y += 7
            if t.y > height - 130 && t.y < height - 40 && abs(t.x - dogX) < 62 {
                score += 1
                if store.state.soundOn { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
            } else if t.y < height + 30 {
                kept.append(t)
            }
        }
        treats = kept
    }
}

// MARK: - 记忆翻牌：找出相同的星星宝贝
struct MemoryGameView: View {
    @ObservedObject var store: PetStore
    @Environment(\.dismiss) private var dismiss
    @State private var cards: [String] = []
    @State private var flipped: Set<Int> = []
    @State private var matched: Set<Int> = []
    @State private var firstPick: Int?
    @State private var moves = 0
    @State private var finished = false
    private let brown = Color(red: 0.36, green: 0.25, blue: 0.16)
    private let symbols = ["🦴", "🎾", "🍖", "🧸", "⭐", "❄️"]

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Text("🧠 记忆翻牌").font(.system(size: 22, weight: .heavy, design: .rounded)).foregroundColor(brown)
                Spacer()
                Text("步数 \(moves)").font(.system(size: 16, weight: .bold)).foregroundColor(brown)
            }
            Text(finished ? "全部找到啦！星星的宝贝都收齐了 🎉" : "翻开两张相同的卡片，帮星星找回宝贝")
                .font(.system(size: 14, weight: .semibold)).foregroundColor(brown.opacity(0.8))
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(cards.indices, id: \.self) { i in
                    Button { tap(i) } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 14)
                                .fill(matched.contains(i) ? Color.green.opacity(0.35)
                                      : (flipped.contains(i) ? Color.white : brown))
                                .frame(height: 86)
                            Text(flipped.contains(i) || matched.contains(i) ? cards[i] : "🐾")
                                .font(.system(size: 34))
                        }
                    }
                    .disabled(matched.contains(i))
                }
            }
            HStack(spacing: 14) {
                Button("重新开始") { start() }
                    .font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                    .padding(.horizontal, 20).padding(.vertical, 11)
                    .background(brown).clipShape(Capsule())
                Button("关闭") { dismiss() }.foregroundColor(brown)
            }
            Spacer()
        }
        .padding(16)
        .background(Color(red: 1.0, green: 0.96, blue: 0.89).ignoresSafeArea())
        .onAppear { if cards.isEmpty { start() } }
    }
    private func start() {
        cards = (symbols + symbols).shuffled()
        flipped = []; matched = []; firstPick = nil; moves = 0; finished = false
    }
    private func tap(_ i: Int) {
        guard !flipped.contains(i), flipped.count < 2 else { return }
        flipped.insert(i)
        if store.state.soundOn { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
        if let first = firstPick {
            moves += 1
            if cards[first] == cards[i] {
                matched.insert(first); matched.insert(i)
                flipped = []; firstPick = nil
                if matched.count == cards.count {
                    finished = true
                    let reward = max(20, 90 - moves * 3)
                    store.gameReward(coins: reward, score: moves, game: "memory")
                }
            } else {
                firstPick = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) { flipped = [] }
            }
        } else {
            firstPick = i
        }
    }
}

// MARK: - 训练中心
struct TrainView: View {
    @ObservedObject var store: PetStore
    @Environment(\.dismiss) private var dismiss
    private let brown = Color(red: 0.36, green: 0.25, blue: 0.16)
    var body: some View {
        VStack(spacing: 14) {
            Text("🎓 训练中心").font(.system(size: 24, weight: .heavy, design: .rounded)).foregroundColor(brown)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(store.speech).font(.system(size: 14, weight: .semibold)).foregroundColor(brown.opacity(0.85))
                .frame(maxWidth: .infinity, alignment: .leading)
            trickRow("handshake", "🤝", "握手", "把爪爪交到你手里")
            trickRow("spin", "🌀", "转圈", "追着尾巴转个圈")
            trickRow("playdead", "💤", "装死", "躺下装睡，演技派")
            Text("每次训练消耗一点精神，熟练度越高奖励越多。")
                .font(.system(size: 13)).foregroundColor(brown.opacity(0.65))
            Spacer()
            Button("关闭") { dismiss() }.foregroundColor(brown)
        }
        .padding(18)
        .background(Color(red: 1.0, green: 0.96, blue: 0.89).ignoresSafeArea())
    }
    private func trickRow(_ id: String, _ emoji: String, _ title: String, _ desc: String) -> some View {
        let lv = store.state.trickLevels[id] ?? 0
        return HStack(spacing: 13) {
            Text(emoji).font(.system(size: 34))
            VStack(alignment: .leading, spacing: 3) {
                Text("\(title) · 熟练度 Lv.\(lv)").font(.system(size: 17, weight: .bold)).foregroundColor(brown)
                Text(desc).font(.system(size: 13)).foregroundColor(brown.opacity(0.7))
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.black.opacity(0.10))
                        Capsule().fill(Color.orange).frame(width: geo.size.width * CGFloat(min(10, lv)) / 10)
                    }
                }.frame(height: 8)
            }
            Spacer()
            Button("训练") { store.train(id) }
                .font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                .padding(.horizontal, 16).padding(.vertical, 10)
                .background(brown).clipShape(Capsule())
        }
        .padding(15).background(Color.white.opacity(0.88)).clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

// MARK: - 玩具立体模型（SwiftUI 绘制，带阴影/高光，点玩时弹跳）
struct ToyModelView: View {
    var toy: String
    var bounceToken: Int = 0
    @State private var bounceY: CGFloat = 0
    @State private var spin: Double = 0
    var body: some View {
        ZStack {
            Ellipse().fill(Color.black.opacity(0.25)).frame(width: 62, height: 14)
                .blur(radius: 4).offset(y: 26)
            model.offset(y: bounceY).rotationEffect(.degrees(spin))
        }
        .frame(width: 84, height: 64)
        .contentShape(Rectangle())
        .onChange(of: bounceToken) { _ in
            guard bounceToken > 0 else { return }
            withAnimation(.spring(response: 0.22, dampingFraction: 0.4)) { bounceY = -26; spin += 18 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { bounceY = 0; spin -= 18 }
            }
        }
    }
    @ViewBuilder private var model: some View {
        switch toy {
        case "tennis":
            ZStack {
                Circle().fill(RadialGradient(colors: [Color(red: 0.85, green: 0.95, blue: 0.35),
                                                      Color(red: 0.55, green: 0.78, blue: 0.18)],
                                             center: .topLeading, startRadius: 4, endRadius: 34))
                    .frame(width: 52, height: 52)
                Path { p in
                    p.move(to: CGPoint(x: 6, y: 4)); p.addQuadCurve(to: CGPoint(x: 6, y: 48), control: CGPoint(x: 24, y: 26))
                    p.move(to: CGPoint(x: 46, y: 4)); p.addQuadCurve(to: CGPoint(x: 46, y: 48), control: CGPoint(x: 28, y: 26))
                }.stroke(Color.white, lineWidth: 3.5).frame(width: 52, height: 52)
            }.shadow(color: .black.opacity(0.25), radius: 5, y: 4)
        case "frisbee":
            ZStack {
                Ellipse().fill(LinearGradient(colors: [Color(red: 1.0, green: 0.45, blue: 0.35),
                                                       Color(red: 0.85, green: 0.22, blue: 0.20)],
                                              startPoint: .top, endPoint: .bottom))
                    .frame(width: 76, height: 30)
                Ellipse().fill(Color.white.opacity(0.35)).frame(width: 52, height: 17).offset(y: -3)
                Ellipse().stroke(Color.white.opacity(0.8), lineWidth: 2.5).frame(width: 64, height: 23)
            }.shadow(color: .black.opacity(0.25), radius: 5, y: 4)
        case "bone":
            ZStack {
                Capsule().fill(LinearGradient(colors: [Color.white, Color(red: 0.92, green: 0.87, blue: 0.78)],
                                              startPoint: .top, endPoint: .bottom))
                    .frame(width: 62, height: 22).rotationEffect(.degrees(-24))
                ForEach([-26, 26], id: \.self) { dx in
                    Circle().fill(Color(red: 0.98, green: 0.95, blue: 0.89)).frame(width: 24, height: 24)
                        .offset(x: CGFloat(dx), y: CGFloat(dx) * 0.45 - 8)
                    Circle().fill(Color(red: 0.95, green: 0.90, blue: 0.82)).frame(width: 24, height: 24)
                        .offset(x: CGFloat(dx), y: CGFloat(dx) * 0.45 + 9)
                }
            }.shadow(color: .black.opacity(0.22), radius: 5, y: 4)
        case "duck":
            ZStack {
                Ellipse().fill(RadialGradient(colors: [Color(red: 1.0, green: 0.90, blue: 0.35),
                                                       Color(red: 0.95, green: 0.72, blue: 0.15)],
                                              center: .topLeading, startRadius: 4, endRadius: 40))
                    .frame(width: 58, height: 44).offset(y: 8)
                Circle().fill(Color(red: 1.0, green: 0.85, blue: 0.28)).frame(width: 34, height: 34)
                    .offset(x: 16, y: -16)
                Ellipse().fill(Color.orange).frame(width: 22, height: 12).offset(x: 36, y: -12)
                Circle().fill(Color.black).frame(width: 6, height: 6).offset(x: 22, y: -21)
                Ellipse().fill(Color(red: 0.93, green: 0.68, blue: 0.12)).frame(width: 32, height: 20)
                    .rotationEffect(.degrees(-18)).offset(x: -8, y: 8)
            }.shadow(color: .black.opacity(0.25), radius: 5, y: 4)
        case "rope":
            ZStack {
                ForEach(0..<3, id: \.self) { i in
                    Capsule().stroke(i % 2 == 0 ? Color(red: 0.30, green: 0.55, blue: 0.85)
                                                  : Color(red: 0.95, green: 0.55, blue: 0.30),
                                     style: StrokeStyle(lineWidth: 9, lineCap: .round, dash: [7, 5]))
                        .frame(width: 58, height: 30).rotationEffect(.degrees(Double(i) * 55 - 50))
                }
                Circle().fill(Color(red: 0.85, green: 0.30, blue: 0.35)).frame(width: 20, height: 20)
            }.shadow(color: .black.opacity(0.22), radius: 5, y: 4)
        case "rainbowball":
            ZStack {
                Circle().fill(AngularGradient(colors: [.red, .orange, .yellow, .green, .blue, .purple, .red],
                                              center: .center))
                    .frame(width: 54, height: 54)
                Circle().fill(Color.white.opacity(0.45)).frame(width: 18, height: 18).offset(x: -13, y: -15)
            }.shadow(color: .black.opacity(0.25), radius: 6, y: 4)
        default:
            Text("🧸").font(.system(size: 44))
        }
    }
}
