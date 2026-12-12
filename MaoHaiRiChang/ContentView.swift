import SwiftUI

struct ContentView: View {
    @StateObject private var store = PetStore()
    @State private var showRename: Bool = false
    @State private var draftName: String = ""

    private let tickTimer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            LinearGradient(colors: store.state.scene.skyColors,
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    header
                    sceneSwitcher
                    stage
                    actionButtons
                    statsCard
                    footerHint
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 26)
            }
        }
        .onReceive(tickTimer) { _ in store.tick() }
        .alert("给星星改个名字", isPresented: $showRename) {
            TextField("新名字", text: $draftName)
            Button("取消", role: .cancel) { }
            Button("确定") { store.rename(to: draftName) }
        } message: {
            Text("最多 8 个字哦")
        }
    }

    // MARK: - 顶部

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("毛孩日常 ✨")
                    .font(.system(size: 30, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 0.35, green: 0.24, blue: 0.14))
                Text("一起，把日子过成喜欢的样子")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(red: 0.45, green: 0.36, blue: 0.26))
            }
            Spacer()
            HStack(spacing: 6) {
                Text("🪙")
                Text("\(store.state.coins)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Color.white.opacity(0.75))
            .clipShape(Capsule())
        }
    }

    private var sceneSwitcher: some View {
        HStack(spacing: 10) {
            ForEach(PetScene.allCases, id: \.self) { scene in
                Button {
                    store.switchScene(scene)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: scene.icon)
                        Text(scene.rawValue)
                            .font(.system(size: 15, weight: .bold))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(store.state.scene == scene
                                ? Color(red: 0.98, green: 0.62, blue: 0.30)
                                : Color.white.opacity(0.8))
                    .foregroundColor(store.state.scene == scene ? .white
                                     : Color(red: 0.45, green: 0.34, blue: 0.22))
                    .clipShape(Capsule())
                    .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                }
            }
            Spacer()
        }
    }

    // MARK: - 舞台（狗狗 + 气泡）

    private var stage: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28)
                .fill(Color.white.opacity(0.35))

            // 地面
            Ellipse()
                .fill(store.state.scene.groundColor)
                .frame(height: 120)
                .offset(y: 150)
                .clipped()

            // 场景装饰
            HStack {
                Text(store.state.scene.decorations[0]).font(.system(size: 40))
                Spacer()
                Text(store.state.scene.decorations[1]).font(.system(size: 36))
            }
            .padding(.horizontal, 22)
            .offset(y: -128)

            Text(store.state.scene.decorations[2])
                .font(.system(size: 32))
                .offset(x: -128, y: 118)

            VStack(spacing: 2) {
                speechBubble
                GoldenRetrieverView(isSleeping: store.isSleeping,
                                    bounceToken: store.bounceToken,
                                    heartToken: store.heartToken,
                                    ballToken: store.ballToken)
                    .onTapGesture { store.perform(.pet) }
                namePlate
            }
            .padding(.vertical, 14)
        }
        .frame(height: 470)
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .shadow(color: .black.opacity(0.10), radius: 10, y: 4)
    }

    private var speechBubble: some View {
        Text(store.speech)
            .font(.system(size: 16, weight: .semibold, design: .rounded))
            .foregroundColor(Color(red: 0.35, green: 0.24, blue: 0.14))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.white.opacity(0.92))
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
            .padding(.horizontal, 24)
            .animation(.easeInOut(duration: 0.25), value: store.speech)
    }

    private var namePlate: some View {
        Button {
            draftName = store.state.name
            showRename = true
        } label: {
            HStack(spacing: 6) {
                Text("🐾")
                Text("\(store.state.name) ⭐")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                Text("金毛 · Lv.\(store.state.level)")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(red: 0.55, green: 0.42, blue: 0.28))
                Image(systemName: "pencil")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.gray)
            }
            .foregroundColor(Color(red: 0.35, green: 0.24, blue: 0.14))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.9))
            .clipShape(Capsule())
        }
    }

    // MARK: - 互动按钮

    private var actionButtons: some View {
        HStack(spacing: 12) {
            actionButton(title: "摸摸", emoji: "🤲", color: Color(red: 0.98, green: 0.55, blue: 0.55)) {
                store.perform(.pet)
            }
            actionButton(title: "喂食", emoji: "🍖", color: Color(red: 0.98, green: 0.68, blue: 0.32)) {
                store.perform(.feed)
            }
            actionButton(title: "玩球", emoji: "🎾", color: Color(red: 0.45, green: 0.78, blue: 0.50)) {
                store.perform(.playBall)
            }
            actionButton(title: store.isSleeping ? "叫醒" : "休息",
                         emoji: store.isSleeping ? "☀️" : "🌙",
                         color: Color(red: 0.55, green: 0.62, blue: 0.95)) {
                store.perform(.rest)
            }
        }
    }

    private func actionButton(title: String, emoji: String, color: Color,
                              action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(emoji).font(.system(size: 26))
                Text(title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.35, green: 0.24, blue: 0.14))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.9))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(color.opacity(0.65), lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.07), radius: 5, y: 2)
        }
    }

    // MARK: - 数值卡

    private var statsCard: some View {
        VStack(spacing: 12) {
            HStack {
                Text(store.state.scene.subtitle)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))
                Spacer()
                Text("已互动 \(store.state.totalInteractions) 次")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))
            }
            statBar(label: "⭐ 经验", value: store.state.levelProgress * 100,
                    text: "\(store.state.experience % 100)/100",
                    color: Color(red: 1.0, green: 0.80, blue: 0.30))
            HStack(spacing: 18) {
                VStack(spacing: 12) {
                    statBar(label: "🍖 饱足", value: store.state.fullness,
                            text: "\(Int(store.state.fullness))",
                            color: Color(red: 0.98, green: 0.62, blue: 0.35))
                    statBar(label: "⚡ 精神", value: store.state.energy,
                            text: "\(Int(store.state.energy))",
                            color: Color(red: 0.45, green: 0.72, blue: 0.98))
                }
                VStack(spacing: 12) {
                    statBar(label: "❤️ 亲密", value: store.state.intimacy,
                            text: "\(Int(store.state.intimacy))",
                            color: Color(red: 0.98, green: 0.50, blue: 0.52))
                    statBar(label: "😊 快乐", value: store.state.happiness,
                            text: "\(Int(store.state.happiness))",
                            color: Color(red: 0.55, green: 0.85, blue: 0.55))
                }
            }
        }
        .padding(18)
        .background(Color(red: 0.30, green: 0.22, blue: 0.16).opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
    }

    private func statBar(label: String, value: Double, text: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 58, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.22))
                    Capsule().fill(color)
                        .frame(width: geo.size.width * CGFloat(min(100, max(0, value)) / 100))
                }
            }
            .frame(height: 12)
            Text(text)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .frame(width: 52, alignment: .trailing)
        }
        .animation(.easeInOut(duration: 0.4), value: value)
    }

    private var footerHint: some View {
        Text("点一点星星也能摸摸它 · 喂食花 10 金币，玩球赚 15 金币 · 数值会随时间慢慢变化，记得常回来陪它")
            .font(.system(size: 12))
            .foregroundColor(Color(red: 0.50, green: 0.42, blue: 0.32))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 8)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
