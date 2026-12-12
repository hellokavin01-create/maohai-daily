import SwiftUI
import UIKit
import AVKit

enum AppTab: String, CaseIterable {
    case home = "小窝", walk = "散步", profile = "毛孩", shop = "商店", daily = "日常"
    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .walk: return "figure.walk"
        case .profile: return "pawprint.fill"
        case .shop: return "bag.fill"
        case .daily: return "list.bullet.clipboard.fill"
        }
    }
}

struct ContentView: View {
    @StateObject private var store = PetStore()
    @State private var tab: AppTab = .home
    @State private var showRename = false
    @State private var draftName = ""
    @State private var dogTargetX: CGFloat = 0
    @State private var runToken = 0
    @State private var lastTapTime = Date.distantPast
    @State private var parallaxX: CGFloat = 0
    @State private var snowPlayer: AVPlayer?
    private let tickTimer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()
    private let brown = Color(red: 0.36, green: 0.25, blue: 0.16)
    private let cream = Color(red: 1.0, green: 0.97, blue: 0.91)

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.99, green: 0.93, blue: 0.82),
                                    Color(red: 0.96, green: 0.86, blue: 0.70)],
                           startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            GeometryReader { rootGeo in
            VStack(spacing: 8) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 10) {
                        header
                        if tab == .home || tab == .walk {
                            sceneRow
                            stage(height: min(430, max(258, rootGeo.size.height * 0.42)))
                            statsCard
                        } else if tab == .profile {
                            profilePage
                        } else if tab == .shop {
                            shopPage
                        } else {
                            dailyPage
                        }
                    }
                    .padding(.horizontal, 12).padding(.top, 6).padding(.bottom, 10)
                    .frame(width: rootGeo.size.width)
                }
                tabBar.padding(.horizontal, 12).padding(.bottom, 6)
            }
            }
        }
        .onReceive(tickTimer) { _ in store.tick() }
        .alert("给星星改个名字", isPresented: $showRename) {
            TextField("新名字", text: $draftName)
            Button("取消", role: .cancel) { }
            Button("确定") { store.rename(to: draftName) }
        } message: { Text("最多 8 个字哦") }
    }

    // MARK: 顶部
    private var header: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 1) {
                Text("XINGXING DAILY").font(.system(size: 11, weight: .bold)).tracking(2)
                    .foregroundColor(brown.opacity(0.65))
                Text("星星日常 ✨").font(.system(size: 27, weight: .heavy, design: .rounded)).foregroundColor(brown)
                Text("一起，把日子过成喜欢的样子").font(.system(size: 12.5, weight: .medium)).foregroundColor(brown.opacity(0.8))
                pill("☀️ 冬天 · 晴天")
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 7) {
                HStack(spacing: 5) {
                    Text("🐾"); Text("\(store.state.coins)").font(.system(size: 16, weight: .heavy, design: .rounded)).foregroundColor(brown)
                    Image(systemName: "plus.circle.fill").foregroundColor(Color(red: 0.85, green: 0.55, blue: 0.22))
                }.modifier(PillStyle())
                HStack(spacing: 5) {
                    Text("💎"); Text("\(store.state.diamonds)").font(.system(size: 16, weight: .heavy, design: .rounded)).foregroundColor(brown)
                    Image(systemName: "minus.circle.fill").foregroundColor(.gray)
                }.modifier(PillStyle())
            }
        }
    }
    private func pill(_ t: String) -> some View {
        Text(t).font(.system(size: 13, weight: .semibold)).foregroundColor(brown)
            .padding(.horizontal, 12).padding(.vertical, 6)
            .background(Color.white.opacity(0.72)).clipShape(Capsule())
    }

    private var sceneRow: some View {
        HStack(spacing: 8) {
            HStack(spacing: 2) {
                ForEach(PetScene.allCases, id: \.self) { scene in
                    Button { store.switchScene(scene) } label: {
                        HStack(spacing: 3) {
                            Image(systemName: scene.icon).font(.system(size: 10, weight: .bold))
                            Text(scene.rawValue).font(.system(size: 12, weight: .bold))
                                .lineLimit(1).fixedSize(horizontal: true, vertical: false)
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 8)
                        .background(store.state.scene == scene ? brown : Color.clear)
                        .foregroundColor(store.state.scene == scene ? cream : brown)
                        .clipShape(Capsule())
                    }
                }
            }
            .padding(3).background(Color.white.opacity(0.78)).clipShape(Capsule())
            .frame(maxWidth: .infinity)
            Button { draftName = store.state.name; showRename = true } label: {
                VStack(alignment: .leading, spacing: 0) {
                    Text("🐾 \(store.state.name) 💙💛").font(.system(size: 14, weight: .heavy, design: .rounded))
                        .lineLimit(1).minimumScaleFactor(0.75)
                    Text("金毛寻回犬 · Lv.\(store.state.level)").font(.system(size: 10.5, weight: .semibold)).foregroundColor(brown.opacity(0.7))
                        .lineLimit(1)
                }.foregroundColor(brown)
            }
            .frame(width: 112)
            .padding(.horizontal, 10).padding(.vertical, 7)
            .background(Color.white.opacity(0.88)).clipShape(Capsule())
        }
    }

    // MARK: 舞台
    private func stage(height: CGFloat) -> some View {
        GeometryReader { geo in
            ZStack {
                backgroundImage.frame(width: geo.size.width, height: geo.size.height).clipped()
                // 暗角 + 底部渐变，前景和文字更突出
                LinearGradient(colors: [.black.opacity(0.10), .clear, .black.opacity(0.34)],
                               startPoint: .top, endPoint: .bottom)
                if store.state.scene == .snow { snowfall(size: geo.size) }
                VStack {
                    HStack(alignment: .top, spacing: 8) {
                        Text(store.state.scene.subtitle)
                            .font(.system(size: 11, weight: .semibold)).foregroundColor(brown)
                            .lineLimit(1).minimumScaleFactor(0.7)
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(Color.white.opacity(0.78)).clipShape(Capsule())
                            .frame(maxWidth: geo.size.width * 0.44, alignment: .leading)
                        Spacer(minLength: 0)
                        Text(store.speech)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundColor(brown).multilineTextAlignment(.center)
                            .lineLimit(3).fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: geo.size.width * 0.40)
                            .padding(.horizontal, 11).padding(.vertical, 8)
                            .background(Color.white.opacity(0.94))
                            .clipShape(RoundedRectangle(cornerRadius: 17))
                            .shadow(color: .black.opacity(0.12), radius: 5, y: 2)
                            .animation(.easeInOut(duration: 0.25), value: store.speech)
                    }.padding(12)
                    Spacer()
                    HStack(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: 7) {
                            pill("玩具 · 小窝 ↗")
                            Text("点地板散步，连点两下快跑")
                                .font(.system(size: 12, weight: .semibold)).foregroundColor(.white)
                                .shadow(color: .black.opacity(0.5), radius: 3)
                        }
                        Spacer()
                    }.padding(14)
                }
                XingxingPhotoView(pose: store.pose, isSleeping: store.isSleeping,
                                  bounceToken: store.bounceToken, heartToken: store.heartToken,
                                  ballToken: store.ballToken, walkToken: store.walkToken,
                                  targetX: dogTargetX, runToken: runToken,
                                  dogHeight: min(300, height * 0.82), parallaxX: $parallaxX)
                    .offset(y: height * 0.10)
                // 右侧竖排按钮
                VStack(spacing: 10) {
                    sideButton("摸摸", "heart.fill") { store.perform(.pet) }
                    sideButton("喂食", "fork.knife") { store.perform(.feed) }
                    sideButton("玩球", "circle.circle.fill") { store.perform(.playBall) }
                    sideButton(store.isSleeping ? "叫醒" : "休息", store.isSleeping ? "sun.max.fill" : "moon.fill") { store.perform(.rest) }
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.trailing, 12).offset(y: height * 0.13)
            }
            .clipShape(RoundedRectangle(cornerRadius: 28))
            .shadow(color: .black.opacity(0.16), radius: 10, y: 4)
            .simultaneousGesture(SpatialTapGesture().onEnded { v in
                // 点右侧按钮区不触发散步
                guard v.location.x < geo.size.width - 92 else { return }
                let now = Date()
                let isDouble = now.timeIntervalSince(lastTapTime) < 0.38
                lastTapTime = now
                let maxX = geo.size.width / 2 - 105
                dogTargetX = max(-maxX, min(maxX, v.location.x - geo.size.width / 2))
                if isDouble { runToken += 1 }
                store.walk()
            })
        }
        .frame(height: height)
    }

    @ViewBuilder private var backgroundImage: some View {
        if let img = loadImage(store.state.scene.backgroundName, ext: "jpg") {
            Image(uiImage: img).resizable().scaledToFill()
                .scaleEffect(1.10).offset(x: -dogTargetX * 0.06 - parallaxX * 0.22)
                .animation(.spring(response: 0.8, dampingFraction: 0.8), value: dogTargetX)
        } else {
            LinearGradient(colors: store.state.scene.skyColors, startPoint: .top, endPoint: .bottom)
        }
    }
    private func loadImage(_ name: String, ext: String) -> UIImage? {
        if let i = UIImage(named: "\(name).\(ext)") { return i }
        if let p = Bundle.main.path(forResource: name, ofType: ext) { return UIImage(contentsOfFile: p) }
        return nil
    }
    private func sideButton(_ title: String, _ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 14, weight: .bold))
                Text(title).font(.system(size: 14, weight: .bold, design: .rounded)).lineLimit(1).fixedSize(horizontal: true, vertical: false)
            }
            .foregroundColor(brown).frame(width: 78)
            .padding(.vertical, 11)
            .background(cream.opacity(0.94)).clipShape(Capsule())
            .shadow(color: .black.opacity(0.14), radius: 5, y: 2)
        }
    }

    // 雪地飘雪粒子
    private func snowfall(size: CGSize) -> some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            Canvas { ctx, canvasSize in
                for i in 0..<70 {
                    let seed = Double(i) * 37.7
                    let speed = 26.0 + Double(i % 5) * 9.0
                    let x = (seed * 13.3).truncatingRemainder(dividingBy: Double(canvasSize.width))
                        + sin(t * 0.9 + seed) * 14
                    let y = (seed * 7.1 + t * speed).truncatingRemainder(dividingBy: Double(canvasSize.height) + 20) - 10
                    let r = 1.6 + Double(i % 4) * 0.9
                    ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r * 2, height: r * 2)),
                             with: .color(.white.opacity(0.55 + Double(i % 3) * 0.18)))
                }
            }
        }
        .allowsHitTesting(false)
    }

    // MARK: 状态卡
    private var statsCard: some View {
        VStack(spacing: 8) {
            HStack(spacing: 14) {
                VStack(spacing: 11) {
                    statBar("⭐ 经验", store.state.levelProgress * 100, "\(store.state.experience % 100)", .yellow)
                    statBar("🍖 饱足", store.state.fullness, "\(Int(store.state.fullness))", .orange)
                    statBar("⚡ 精神", store.state.energy, "\(Int(store.state.energy))", .blue)
                }
                VStack(spacing: 11) {
                    statBar("❤️ 亲密", store.state.intimacy, "\(Int(store.state.intimacy))", .pink)
                    statBar("😊 快乐", store.state.happiness, "\(Int(store.state.happiness))", .green)
                    statBar("💧 仪容", store.state.grooming, "\(Int(store.state.grooming))", .teal)
                }
            }
            Divider().background(Color.white.opacity(0.25))
            HStack {
                attr("❤️ 体力", store.state.stamina); Spacer()
                attr("🧠 聪明", store.state.intelligence); Spacer()
                attr("⚡ 活跃", store.state.activity); Spacer()
                attr("⭐ 魅力", store.state.charm); Spacer()
                attr("🌱 温柔", store.state.gentleness)
            }
        }
        .padding(14)
        .background(Color(red: 0.28, green: 0.20, blue: 0.14).opacity(0.96))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.14), radius: 8, y: 3)
    }
    private func attr(_ label: String, _ v: Int) -> some View {
        VStack(spacing: 2) {
            Text(label).font(.system(size: 12, weight: .bold)).foregroundColor(.white.opacity(0.85))
            Text("\(v)").font(.system(size: 17, weight: .heavy, design: .rounded)).foregroundColor(.white)
        }
    }
    private func statBar(_ label: String, _ value: Double, _ text: String, _ color: Color) -> some View {
        HStack(spacing: 7) {
            Text(label).font(.system(size: 12, weight: .bold)).foregroundColor(.white).frame(width: 54, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.22))
                    Capsule().fill(color).frame(width: geo.size.width * CGFloat(min(100, max(0, value)) / 100))
                }
            }.frame(height: 11)
            Text(text).font(.system(size: 13, weight: .bold, design: .rounded)).foregroundColor(.white).frame(width: 34, alignment: .trailing)
        }.animation(.easeInOut(duration: 0.4), value: value)
    }

    // MARK: 毛孩资料
    private var profilePage: some View {
        VStack(spacing: 14) {
            if let img = loadImage("xingxing_stand", ext: "png") {
                Image(uiImage: img).resizable().scaledToFit().frame(height: 320)
                    .shadow(color: .black.opacity(0.2), radius: 12, y: 8)
            }
            Text("\(store.state.name) ⭐").font(.system(size: 28, weight: .heavy, design: .rounded)).foregroundColor(brown)
            Text("金毛寻回犬 · Lv.\(store.state.level) · 已互动 \(store.state.totalInteractions) 次")
                .font(.system(size: 15, weight: .semibold)).foregroundColor(brown.opacity(0.75))
            statsCard
            Button { draftName = store.state.name; showRename = true } label: {
                Text("✏️ 改名字").font(.system(size: 16, weight: .bold)).foregroundColor(.white)
                    .frame(maxWidth: .infinity).padding(.vertical, 14)
                    .background(brown).clipShape(Capsule())
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("🎬 星星的回忆").font(.system(size: 19, weight: .heavy, design: .rounded)).foregroundColor(brown)
                Text("雪地里扑雪撒欢的星星 ❄️").font(.system(size: 13, weight: .semibold)).foregroundColor(brown.opacity(0.7))
                if let player = snowPlayer {
                    VideoPlayer(player: player)
                        .frame(height: 320)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .shadow(color: .black.opacity(0.16), radius: 8, y: 4)
                } else {
                    Text("回忆视频加载中…").font(.system(size: 14)).foregroundColor(brown.opacity(0.6))
                        .frame(maxWidth: .infinity).padding(.vertical, 40)
                        .background(Color.white.opacity(0.7)).clipShape(RoundedRectangle(cornerRadius: 20))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .onAppear {
                if snowPlayer == nil, let url = Bundle.main.url(forResource: "xingxing_snow", withExtension: "mp4") {
                    snowPlayer = AVPlayer(url: url)
                }
            }
            Text("狗粮库存 \(store.state.foodCount) · 玩具库存 \(store.state.toyCount)")
                .font(.system(size: 14, weight: .semibold)).foregroundColor(brown.opacity(0.75))
        }
    }

    // MARK: 商店
    private var shopPage: some View {
        VStack(spacing: 12) {
            Text("🛍️ 星星商店").font(.system(size: 26, weight: .heavy, design: .rounded)).foregroundColor(brown)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(store.speech).font(.system(size: 14, weight: .semibold)).foregroundColor(brown.opacity(0.8))
                .frame(maxWidth: .infinity, alignment: .leading)
            shopRow("🍖", "美味狗粮", "饱足 +15 · 库存 \(store.state.foodCount)", 30) { store.buy(item: "food") }
            shopRow("🧸", "新玩具", "快乐 +12 · 库存 \(store.state.toyCount)", 50) { store.buy(item: "toy") }
            shopRow("🪮", "梳毛美容", "仪容 +30 · 魅力 +3", 40) { store.buy(item: "groom") }
            shopRow("💎", "钻石 ×5", "用金币换钻石收藏", 100) { store.buy(item: "diamond") }
        }
    }
    private func shopRow(_ emoji: String, _ title: String, _ desc: String, _ price: Int, action: @escaping () -> Void) -> some View {
        HStack(spacing: 13) {
            Text(emoji).font(.system(size: 34))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 17, weight: .bold)).foregroundColor(brown)
                Text(desc).font(.system(size: 13)).foregroundColor(brown.opacity(0.7))
            }
            Spacer()
            Button(action: action) {
                Text("🐾 \(price)").font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                    .padding(.horizontal, 15).padding(.vertical, 9)
                    .background(store.state.coins >= price ? brown : Color.gray).clipShape(Capsule())
            }
        }
        .padding(15).background(Color.white.opacity(0.85)).clipShape(RoundedRectangle(cornerRadius: 20))
    }

    // MARK: 日常任务
    private var dailyPage: some View {
        VStack(spacing: 12) {
            Text("📋 每日任务").font(.system(size: 26, weight: .heavy, design: .rounded)).foregroundColor(brown)
                .frame(maxWidth: .infinity, alignment: .leading)
            taskRow("pet3", "🤲 摸摸星星 3 次", store.state.dailyPet, 3, 30)
            taskRow("feed1", "🍖 喂食 1 次", store.state.dailyFeed, 1, 20)
            taskRow("ball2", "🎾 玩球 2 次", store.state.dailyBall, 2, 40)
            taskRow("walk3", "🐾 点地板散步 3 次", store.state.dailyWalk, 3, 30)
            Text("任务每天零点刷新，完成后点领取金币。")
                .font(.system(size: 13)).foregroundColor(brown.opacity(0.7))
        }
        .onAppear { store.resetDailyIfNeeded() }
    }
    private func taskRow(_ id: String, _ title: String, _ done: Int, _ goal: Int, _ reward: Int) -> some View {
        let claimed = store.state.claimedTasks.contains(id)
        let finished = done >= goal
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.system(size: 16, weight: .bold)).foregroundColor(brown)
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.black.opacity(0.10))
                        Capsule().fill(Color(red: 0.95, green: 0.62, blue: 0.28))
                            .frame(width: geo.size.width * CGFloat(min(1, Double(done) / Double(goal))))
                    }
                }.frame(height: 9)
                Text("\(min(done, goal))/\(goal)").font(.system(size: 12, weight: .semibold)).foregroundColor(brown.opacity(0.65))
            }
            Spacer()
            Button { store.claimTask(id, reward: reward) } label: {
                Text(claimed ? "已领取" : "领 \(reward) 🐾")
                    .font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                    .padding(.horizontal, 14).padding(.vertical, 9)
                    .background(finished && !claimed ? brown : Color.gray.opacity(0.65)).clipShape(Capsule())
            }.disabled(!finished || claimed)
        }
        .padding(15).background(Color.white.opacity(0.85)).clipShape(RoundedRectangle(cornerRadius: 20))
    }

    // MARK: Tab 栏
    private var tabBar: some View {
        HStack {
            ForEach(AppTab.allCases, id: \.self) { t in
                Button {
                    tab = t
                    if t == .walk { store.switchScene(.garden) }
                    if t == .home { store.switchScene(.home) }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: t.icon).font(.system(size: 20, weight: .bold))
                        Text(t.rawValue).font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(tab == t ? brown : brown.opacity(0.45))
                    .frame(maxWidth: .infinity).padding(.vertical, 9)
                    .background(tab == t ? Color(red: 0.98, green: 0.86, blue: 0.66) : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: 17))
                }
            }
        }
        .padding(7).background(cream.opacity(0.96)).clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
    }
}

struct PillStyle: ViewModifier {
    func body(content: Content) -> some View {
        content.padding(.horizontal, 12).padding(.vertical, 7)
            .background(Color.white.opacity(0.82)).clipShape(Capsule())
            .shadow(color: .black.opacity(0.07), radius: 4, y: 2)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View { ContentView() }
}
