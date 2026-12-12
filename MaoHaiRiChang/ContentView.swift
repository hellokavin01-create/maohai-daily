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
    @State private var memory2Player: AVPlayer?
    @State private var showAlbum = false
    @State private var showTrain = false
    @State private var showCatch = false
    @State private var showMemory = false
    @State private var idlePoseIndex = 0
    private let idlePoses = ["stand", "sit", "lie", "boardwalk", "snowface"]
    private let poseTimer = Timer.publish(every: 14, on: .main, in: .common).autoconnect()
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
                        if !store.signedInToday { signInBanner }
                        if tab == .home || tab == .walk {
                            sceneRow
                            stage(height: min(430, max(258, rootGeo.size.height * 0.42)))
                            actionRow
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
        .onReceive(poseTimer) { _ in
            guard !store.isSleeping, tab == .home || tab == .walk else { return }
            idlePoseIndex = (idlePoseIndex + 1) % idlePoses.count
            store.pose = idlePoses[idlePoseIndex]
        }
        .sheet(isPresented: $showAlbum) { AlbumView(store: store) }
        .sheet(isPresented: $showTrain) { TrainView(store: store) }
        .sheet(isPresented: $showCatch) { CatchGameView(store: store) }
        .sheet(isPresented: $showMemory) { MemoryGameView(store: store) }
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
                HStack(spacing: 6) {
                    pill(store.isNight ? "🌙 夜晚 · 星星犯困" : "☀️ 冬天 · 晴天")
                    Button { draftName = store.state.name; showRename = true } label: {
                        pill("🐾 \(store.state.name) Lv.\(store.state.level)")
                    }.buttonStyle(.plain)
                }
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
        // 五个场景整行五等分，每个按钮点击区足够大，不被名片遮挡/挤出
        HStack(spacing: 2) {
            ForEach(PetScene.allCases, id: \.self) { scene in
                Button {
                    store.switchScene(scene)
                    if store.state.soundOn { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
                } label: {
                    VStack(spacing: 2) {
                        Image(systemName: scene.icon).font(.system(size: 13, weight: .bold))
                        Text(scene.rawValue).font(.system(size: 12, weight: .bold)).lineLimit(1)
                    }
                    .frame(maxWidth: .infinity).frame(height: 44)
                    .contentShape(Rectangle())
                    .background(store.state.scene == scene ? brown : Color.clear)
                    .foregroundColor(store.state.scene == scene ? cream : brown)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3).background(Color.white.opacity(0.82)).clipShape(Capsule())
        .frame(maxWidth: .infinity)
    }

    private var signInBanner: some View {
        Button { store.signIn() } label: {
            HStack(spacing: 10) {
                Text("📅").font(.system(size: 24))
                VStack(alignment: .leading, spacing: 1) {
                    Text("每日签到").font(.system(size: 15, weight: .heavy, design: .rounded)).foregroundColor(brown)
                    Text("星星在等你，签到领金币 · 已连续 \(store.state.signInStreak) 天")
                        .font(.system(size: 12, weight: .semibold)).foregroundColor(brown.opacity(0.7))
                }
                Spacer()
                Text("签到").font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                    .padding(.horizontal, 16).padding(.vertical, 8)
                    .background(brown).clipShape(Capsule())
            }
            .padding(12).background(Color.white.opacity(0.88))
            .clipShape(RoundedRectangle(cornerRadius: 18))
        }.buttonStyle(.plain)
    }

    private var actionRow: some View {
        HStack(spacing: 8) {
            actionChip("🫧 洗澡") { store.bath() }
            actionChip("🪮 梳毛") { store.brush() }
            actionChip("🎓 训练") { showTrain = true }
            actionChip("🍖 接零食") { showCatch = true }
            actionChip("🧠 翻牌") { showMemory = true }
        }
    }
    private func actionChip(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.system(size: 13, weight: .bold, design: .rounded))
                .lineLimit(1).minimumScaleFactor(0.8)
                .foregroundColor(brown)
                .frame(maxWidth: .infinity).padding(.vertical, 11)
                .background(Color.white.opacity(0.9)).clipShape(Capsule())
                .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
        }.buttonStyle(.plain)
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
                if store.isNight { Color(red: 0.05, green: 0.08, blue: 0.25).opacity(0.38).allowsHitTesting(false) }
                friendView(size: geo.size)
                toyView(size: geo.size)
                effectOverlay(size: geo.size)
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
                            Button { store.cycleToy() } label: {
                                pill(store.state.activeToy.isEmpty ? "玩具 · 点我拿出来 ↗" : "玩具 · \(PetStore.toyDefs.first(where: { $0.id == store.state.activeToy })?.name ?? "") ↗")
                            }.buttonStyle(.plain)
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
                                  dogHeight: min(300, height * 0.82),
                                  accessory: store.state.equippedAccessory,
                                  bathToken: store.bathToken, brushToken: store.brushToken,
                                  trickToken: store.trickToken, trickName: store.currentTrick,
                                  parallaxX: $parallaxX)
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

    @ViewBuilder private func friendView(size: CGSize) -> some View {
        // 小伙伴：雪地来萨摩耶、花园来深棕朋友，点它互动
        let who: String? = store.state.scene == .snow ? "samoyed" : (store.state.scene == .garden ? "brown" : nil)
        if let who, let img = loadImage(who == "samoyed" ? "friend_samoyed" : "friend_brown", ext: "png") {
            Button { store.friendTap(who) } label: {
                Image(uiImage: img).resizable().scaledToFit()
                    .frame(width: 118, height: 118)
                    .shadow(color: .black.opacity(0.25), radius: 8, y: 6)
            }
            .buttonStyle(.plain)
            .position(x: 72, y: size.height - 78)
        }
    }


    @ViewBuilder private func toyView(size: CGSize) -> some View {
        if !store.state.activeToy.isEmpty {
            Button {
                dogTargetX = -size.width / 2 + 118
                store.playToy()
            } label: {
                ToyModelView(toy: store.state.activeToy, bounceToken: store.toyToken)
            }
            .buttonStyle(.plain)
            .position(x: 118, y: size.height - 52)
        }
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
            Text("星星一直都在，陪你把日子过成喜欢的样子。")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(brown.opacity(0.85)).multilineTextAlignment(.center)
            diaryCard
            Button { showAlbum = true } label: {
                HStack {
                    Text("📸 星星相册").font(.system(size: 17, weight: .heavy, design: .rounded))
                    Spacer()
                    Text("28 张回忆 + 我的珍藏 ›").font(.system(size: 13, weight: .semibold)).foregroundColor(brown.opacity(0.65))
                }.foregroundColor(brown)
                .padding(16).background(Color.white.opacity(0.88))
                .clipShape(RoundedRectangle(cornerRadius: 20))
            }.buttonStyle(.plain)
            achievementsCard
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
                if memory2Player == nil, let url = Bundle.main.url(forResource: "xingxing_memory2", withExtension: "mp4") {
                    memory2Player = AVPlayer(url: url)
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("🎬 回忆 · 第二段").font(.system(size: 16, weight: .heavy, design: .rounded)).foregroundColor(brown)
                if let player = memory2Player {
                    VideoPlayer(player: player).frame(height: 300)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .shadow(color: .black.opacity(0.16), radius: 8, y: 4)
                }
            }.frame(maxWidth: .infinity, alignment: .leading)
            Text("狗粮库存 \(store.state.foodCount) · 玩具库存 \(store.state.toyCount)")
                .font(.system(size: 14, weight: .semibold)).foregroundColor(brown.opacity(0.75))
        }
    }

    private var diaryCard: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("📔 星星日记 · 今天").font(.system(size: 17, weight: .heavy, design: .rounded)).foregroundColor(brown)
            Text(store.todayDiary)
                .font(.system(size: 14.5, weight: .medium, design: .rounded))
                .foregroundColor(brown.opacity(0.88)).lineSpacing(4)
            Text("—— 星星 🐾").font(.system(size: 13, weight: .semibold)).foregroundColor(brown.opacity(0.6))
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16).background(Color(red: 1.0, green: 0.98, blue: 0.93).opacity(0.95))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.07), radius: 6, y: 3)
    }
    private var achievementsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("🏆 成就徽章 \(store.state.achievements.count)/\(PetStore.achievementDefs.count)")
                .font(.system(size: 17, weight: .heavy, design: .rounded)).foregroundColor(brown)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 9) {
                ForEach(PetStore.achievementDefs, id: \.id) { def in
                    let got = store.state.achievements.contains(def.id)
                    HStack(spacing: 8) {
                        Text(def.icon).font(.system(size: 22)).opacity(got ? 1 : 0.3)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(def.title).font(.system(size: 13.5, weight: .bold))
                                .foregroundColor(got ? brown : brown.opacity(0.45))
                            Text(def.desc).font(.system(size: 11)).foregroundColor(brown.opacity(0.55)).lineLimit(1)
                        }
                        Spacer(minLength: 0)
                        if got { Image(systemName: "checkmark.circle.fill").foregroundColor(.green) }
                    }
                    .padding(10).background(Color.white.opacity(got ? 0.92 : 0.55))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
            Toggle(isOn: Binding(get: { store.state.soundOn }, set: { store.setSound($0) })) {
                Text("🔔 音效与震动反馈").font(.system(size: 14, weight: .semibold)).foregroundColor(brown)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16).background(Color.white.opacity(0.75))
        .clipShape(RoundedRectangle(cornerRadius: 20))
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
            Text("🎀 星星装扮").font(.system(size: 20, weight: .heavy, design: .rounded)).foregroundColor(brown)
                .frame(maxWidth: .infinity, alignment: .leading).padding(.top, 8)
            accessoryRow("scarf", "🧣", "红围巾", "冬天暖暖的", 80)
            accessoryRow("hat", "🎩", "蓝帽子", "帅气小绅士", 100)
            accessoryRow("glasses", "🕶️", "墨镜", "酷酷的星星", 120)
            accessoryRow("bow", "🎀", "粉蝴蝶结", "可爱满分", 60)
            Text("🧸 星星玩具（买后出现在场景地面）").font(.system(size: 20, weight: .heavy, design: .rounded)).foregroundColor(brown)
                .frame(maxWidth: .infinity, alignment: .leading).padding(.top, 8)
            ForEach(PetStore.toyDefs, id: \.id) { toy in
                toyRow(toy.id, toy.emoji, toy.name, toy.price)
            }
            Text("💎 钻石专区（限定）").font(.system(size: 20, weight: .heavy, design: .rounded)).foregroundColor(brown)
                .frame(maxWidth: .infinity, alignment: .leading).padding(.top, 8)
            Text("钻石来源：每日签到 +2、成就 +5、小游戏高分 +2，也可用金币兑换。")
                .font(.system(size: 12.5)).foregroundColor(brown.opacity(0.7))
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 10) {
                Button { store.exchangeCoinsToDiamonds() } label: {
                    Text("200 金币 → 5💎").font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                        .background(brown).clipShape(Capsule())
                }.buttonStyle(.plain)
                Button { store.exchangeDiamondsToCoins() } label: {
                    Text("5💎 → 180 金币").font(.system(size: 14, weight: .bold)).foregroundColor(brown)
                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                        .background(Color.white.opacity(0.9)).clipShape(Capsule())
                }.buttonStyle(.plain)
            }
            accessoryRow("crown", "👑", "小皇冠（限定）", "星星是小王子/小公主", 30, diamond: true)
            accessoryRow("wings", "🪽", "小翅膀（限定）", "像小天使一样", 45, diamond: true)
            toyRow("rainbowball", "🌈", "彩虹球（限定）", 25, diamond: true)
            ForEach(PetStore.frameDefs, id: \.id) { f in
                diamondRow("🖼️", f.name, "相册照片镶边框", f.price,
                           owned: store.state.ownedFrames.contains(f.id),
                           active: store.state.activeFrame == f.id) { store.buyOrSelectFrame(f.id) }
            }
            ForEach(PetStore.effectDefs, id: \.id) { e in
                diamondRow("✨", e.name, "场景氛围特效", e.price,
                           owned: store.state.ownedEffects.contains(e.id),
                           active: store.state.activeEffect == e.id) { store.buyOrSelectEffect(e.id) }
            }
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

    private func accessoryRow(_ id: String, _ emoji: String, _ title: String, _ desc: String, _ price: Int, diamond: Bool = false) -> some View {
        let owned = store.state.ownedAccessories.contains(id)
        let equipped = store.state.equippedAccessory == id
        return HStack(spacing: 13) {
            Text(emoji).font(.system(size: 34))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 17, weight: .bold)).foregroundColor(brown)
                Text(desc).font(.system(size: 13)).foregroundColor(brown.opacity(0.7))
            }
            Spacer()
            Button { store.buyOrEquipAccessory(id) } label: {
                Text(equipped ? "卸下" : (owned ? "戴上" : (diamond ? "💎 \(price)" : "🐾 \(price)")))
                    .font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                    .padding(.horizontal, 15).padding(.vertical, 9)
                    .background(equipped ? Color.orange : brown).clipShape(Capsule())
            }
        }
        .padding(15).background(Color.white.opacity(0.85)).clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func toyRow(_ id: String, _ emoji: String, _ title: String, _ price: Int, diamond: Bool = false) -> some View {
        let owned = store.state.ownedToys.contains(id)
        let active = store.state.activeToy == id
        return HStack(spacing: 13) {
            ToyModelView(toy: id, bounceToken: 0).frame(width: 64, height: 52)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 17, weight: .bold)).foregroundColor(brown)
                Text(owned ? (active ? "正在场景地面上" : "已拥有，点拿出来玩") : "买后出现在场景地面，点它星星跑过去玩")
                    .font(.system(size: 12.5)).foregroundColor(brown.opacity(0.7)).lineLimit(2)
            }
            Spacer()
            Button { store.buyOrSelectToy(id) } label: {
                Text(active ? "收起" : (owned ? "拿出来" : (diamond ? "💎 \(price)" : "🐾 \(price)")))
                    .font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                    .padding(.horizontal, 14).padding(.vertical, 9)
                    .background(active ? Color.orange : brown).clipShape(Capsule())
            }
        }
        .padding(13).background(Color.white.opacity(0.85)).clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func diamondRow(_ emoji: String, _ title: String, _ desc: String, _ price: Int,
                            owned: Bool, active: Bool, action: @escaping () -> Void) -> some View {
        HStack(spacing: 13) {
            Text(emoji).font(.system(size: 32))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 17, weight: .bold)).foregroundColor(brown)
                Text(desc).font(.system(size: 13)).foregroundColor(brown.opacity(0.7))
            }
            Spacer()
            Button(action: action) {
                Text(active ? "关闭" : (owned ? "开启" : "💎 \(price)"))
                    .font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                    .padding(.horizontal, 15).padding(.vertical, 9)
                    .background(active ? Color.orange : brown).clipShape(Capsule())
            }
        }
        .padding(15).background(Color.white.opacity(0.85)).clipShape(RoundedRectangle(cornerRadius: 20))
    }
    @ViewBuilder private func effectOverlay(size: CGSize) -> some View {
        if !store.state.activeEffect.isEmpty {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
                let t = context.date.timeIntervalSinceReferenceDate
                Canvas { ctx, canvasSize in
                    let symbol: String
                    switch store.state.activeEffect {
                    case "petals": symbol = "🌸"
                    case "fireflies": symbol = "✨"
                    default: symbol = "⭐"
                    }
                    for i in 0..<26 {
                        let seed = Double(i) * 41.3
                        let speed = 18.0 + Double(i % 4) * 7.0
                        let x = (seed * 11.7).truncatingRemainder(dividingBy: Double(canvasSize.width))
                            + sin(t * 0.8 + seed) * 16
                        let y = (seed * 5.9 + t * speed).truncatingRemainder(dividingBy: Double(canvasSize.height) + 24) - 12
                        let alpha = 0.45 + 0.4 * abs(sin(t * 1.6 + seed))
                        ctx.opacity = alpha
                        ctx.draw(Text(symbol).font(.system(size: 15 + CGFloat(i % 3) * 5)),
                                 at: CGPoint(x: x, y: y))
                    }
                }
            }.allowsHitTesting(false)
        }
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
            Button { store.signIn() } label: {
                HStack {
                    Text(store.signedInToday ? "✅ 今日已签到 · 连续 \(store.state.signInStreak) 天" : "📅 每日签到领金币")
                        .font(.system(size: 16, weight: .bold)).foregroundColor(brown)
                    Spacer()
                    if !store.signedInToday {
                        Text("签到").font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                            .padding(.horizontal, 16).padding(.vertical, 8)
                            .background(brown).clipShape(Capsule())
                    }
                }.padding(15).background(Color.white.opacity(0.88))
                .clipShape(RoundedRectangle(cornerRadius: 20))
            }.buttonStyle(.plain)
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
