import Foundation
import SwiftUI

/// 场景：小窝 / 花园 / 小镇
enum PetScene: String, CaseIterable, Codable {
    case home = "小窝"
    case garden = "花园"
    case town = "小镇"
    case snow = "雪地"
    case saltlake = "盐湖"

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .garden: return "leaf.fill"
        case .town: return "building.2.fill"
        case .snow: return "snowflake"
        case .saltlake: return "sunset.fill"
        }
    }

    var subtitle: String {
        switch self {
        case .home: return "客厅 · 悠闲陪伴"
        case .garden: return "花园 · 晒太阳打滚"
        case .town: return "小镇 · 黄昏散步"
        case .snow: return "雪地 · 扑雪撒欢"
        case .saltlake: return "盐湖 · 日落晚风"
        }
    }
    var backgroundName: String {
        switch self { case .home: return "bg_home"; case .garden: return "bg_garden"; case .town: return "bg_town"; case .snow: return "bg_snow"; case .saltlake: return "bg_saltlake" }
    }

    var skyColors: [Color] {
        switch self {
        case .home:
            return [Color(red: 1.0, green: 0.93, blue: 0.82),
                    Color(red: 1.0, green: 0.85, blue: 0.68)]
        case .garden:
            return [Color(red: 0.78, green: 0.93, blue: 1.0),
                    Color(red: 0.82, green: 0.97, blue: 0.80)]
        case .town:
            return [Color(red: 0.72, green: 0.88, blue: 1.0),
                    Color(red: 1.0, green: 0.90, blue: 0.78)]
        case .snow:
            return [Color(red: 0.82, green: 0.90, blue: 1.0),
                    Color(red: 0.96, green: 0.98, blue: 1.0)]
        case .saltlake:
            return [Color(red: 1.0, green: 0.72, blue: 0.45),
                    Color(red: 0.55, green: 0.80, blue: 0.88)]
        }
    }

    var groundColor: Color {
        switch self {
        case .home: return Color(red: 0.96, green: 0.82, blue: 0.62)
        case .garden: return Color(red: 0.62, green: 0.85, blue: 0.55)
        case .town: return Color(red: 0.92, green: 0.86, blue: 0.74)
        case .snow: return Color(red: 0.97, green: 0.98, blue: 1.0)
        case .saltlake: return Color(red: 0.92, green: 0.88, blue: 0.80)
        }
    }

    var decorations: [String] {
        switch self {
        case .home: return ["🪴", "🛋️", "🧸"]
        case .garden: return ["🌻", "🌷", "🦋"]
        case .town: return ["🏠", "🌳", "☁️"]
        case .snow: return ["❄️", "⛄", "🌲"]
        case .saltlake: return ["🌅", "🦩", "🌊"]
        }
    }
}

/// 可持久化的宠物状态
struct PetState: Codable {
    var name: String = "星星"
    var experience: Int = 0          // 总经验
    var fullness: Double = 80        // 饱足 0-100
    var energy: Double = 80          // 精神 0-100
    var intimacy: Double = 30        // 亲密 0-100
    var happiness: Double = 75       // 快乐 0-100
    var coins: Int = 120             // 金币
    var sceneRaw: String = PetScene.home.rawValue
    var lastSeen: Date = Date()
    var totalInteractions: Int = 0
    var diamonds: Int = 41
    var grooming: Double = 69
    var stamina: Int = 181
    var intelligence: Int = 51
    var activity: Int = 28
    var charm: Int = 100
    var gentleness: Int = 85
    var dailyDate: String = ""
    var dailyPet: Int = 0
    var dailyFeed: Int = 0
    var dailyBall: Int = 0
    var dailyWalk: Int = 0
    var claimedTasks: [String] = []
    var foodCount: Int = 0
    var toyCount: Int = 0
    var ownedAccessories: [String] = []
    var equippedAccessory: String = ""
    var trickLevels: [String: Int] = [:]
    var achievements: [String] = []
    var signInDate: String = ""
    var signInStreak: Int = 0
    var albumViewed: [Int] = []
    var soundOn: Bool = true
    var petCount: Int = 0
    var bathCount: Int = 0
    var catchBest: Int = 0
    var memoryBest: Int = 0
    var ownedToys: [String] = []
    var activeToy: String = ""
    var ownedFrames: [String] = []
    var activeFrame: String = ""
    var ownedEffects: [String] = []
    var activeEffect: String = ""

    var level: Int { experience / 100 + 1 }
    var levelProgress: Double { Double(experience % 100) / 100.0 }

    var scene: PetScene {
        get { PetScene(rawValue: sceneRaw) ?? .home }
        set { sceneRaw = newValue.rawValue }
    }
    enum CodingKeys: String, CodingKey { case name, experience, fullness, energy, intimacy, happiness, coins, sceneRaw, lastSeen, totalInteractions, diamonds, grooming, stamina, intelligence, activity, charm, gentleness, dailyDate, dailyPet, dailyFeed, dailyBall, dailyWalk, claimedTasks, foodCount, toyCount, ownedAccessories, equippedAccessory, trickLevels, achievements, signInDate, signInStreak, albumViewed, soundOn, petCount, bathCount, catchBest, memoryBest, ownedToys, activeToy, ownedFrames, activeFrame, ownedEffects, activeEffect }
    init() {}
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? "星星"
        experience = try c.decodeIfPresent(Int.self, forKey: .experience) ?? 0
        fullness = try c.decodeIfPresent(Double.self, forKey: .fullness) ?? 80
        energy = try c.decodeIfPresent(Double.self, forKey: .energy) ?? 80
        intimacy = try c.decodeIfPresent(Double.self, forKey: .intimacy) ?? 30
        happiness = try c.decodeIfPresent(Double.self, forKey: .happiness) ?? 75
        coins = try c.decodeIfPresent(Int.self, forKey: .coins) ?? 120
        sceneRaw = try c.decodeIfPresent(String.self, forKey: .sceneRaw) ?? PetScene.home.rawValue
        lastSeen = try c.decodeIfPresent(Date.self, forKey: .lastSeen) ?? Date()
        totalInteractions = try c.decodeIfPresent(Int.self, forKey: .totalInteractions) ?? 0
        diamonds = try c.decodeIfPresent(Int.self, forKey: .diamonds) ?? 41
        grooming = try c.decodeIfPresent(Double.self, forKey: .grooming) ?? 69
        stamina = try c.decodeIfPresent(Int.self, forKey: .stamina) ?? 181
        intelligence = try c.decodeIfPresent(Int.self, forKey: .intelligence) ?? 51
        activity = try c.decodeIfPresent(Int.self, forKey: .activity) ?? 28
        charm = try c.decodeIfPresent(Int.self, forKey: .charm) ?? 100
        gentleness = try c.decodeIfPresent(Int.self, forKey: .gentleness) ?? 85
        dailyDate = try c.decodeIfPresent(String.self, forKey: .dailyDate) ?? ""
        dailyPet = try c.decodeIfPresent(Int.self, forKey: .dailyPet) ?? 0
        dailyFeed = try c.decodeIfPresent(Int.self, forKey: .dailyFeed) ?? 0
        dailyBall = try c.decodeIfPresent(Int.self, forKey: .dailyBall) ?? 0
        dailyWalk = try c.decodeIfPresent(Int.self, forKey: .dailyWalk) ?? 0
        claimedTasks = try c.decodeIfPresent([String].self, forKey: .claimedTasks) ?? []
        foodCount = try c.decodeIfPresent(Int.self, forKey: .foodCount) ?? 0
        toyCount = try c.decodeIfPresent(Int.self, forKey: .toyCount) ?? 0
        ownedAccessories = try c.decodeIfPresent([String].self, forKey: .ownedAccessories) ?? []
        equippedAccessory = try c.decodeIfPresent(String.self, forKey: .equippedAccessory) ?? ""
        trickLevels = try c.decodeIfPresent([String: Int].self, forKey: .trickLevels) ?? [:]
        achievements = try c.decodeIfPresent([String].self, forKey: .achievements) ?? []
        signInDate = try c.decodeIfPresent(String.self, forKey: .signInDate) ?? ""
        signInStreak = try c.decodeIfPresent(Int.self, forKey: .signInStreak) ?? 0
        albumViewed = try c.decodeIfPresent([Int].self, forKey: .albumViewed) ?? []
        soundOn = try c.decodeIfPresent(Bool.self, forKey: .soundOn) ?? true
        petCount = try c.decodeIfPresent(Int.self, forKey: .petCount) ?? 0
        bathCount = try c.decodeIfPresent(Int.self, forKey: .bathCount) ?? 0
        catchBest = try c.decodeIfPresent(Int.self, forKey: .catchBest) ?? 0
        memoryBest = try c.decodeIfPresent(Int.self, forKey: .memoryBest) ?? 0
        ownedToys = try c.decodeIfPresent([String].self, forKey: .ownedToys) ?? []
        activeToy = try c.decodeIfPresent(String.self, forKey: .activeToy) ?? ""
        ownedFrames = try c.decodeIfPresent([String].self, forKey: .ownedFrames) ?? []
        activeFrame = try c.decodeIfPresent(String.self, forKey: .activeFrame) ?? ""
        ownedEffects = try c.decodeIfPresent([String].self, forKey: .ownedEffects) ?? []
        activeEffect = try c.decodeIfPresent(String.self, forKey: .activeEffect) ?? ""
    }
}

enum PetAction {
    case pet, feed, playBall, rest
}

@MainActor
final class PetStore: ObservableObject {
    @Published private(set) var state: PetState
    @Published var speech: String = "汪！我是星星，今天也要一起玩哦！"
    @Published var isSleeping: Bool = false
    @Published var bounceToken: Int = 0        // 触发跳跃动画
    @Published var heartToken: Int = 0         // 触发爱心动画
    @Published var ballToken: Int = 0          // 触发玩球动画
    @Published var pose: String = "stand"      // stand / sit / sleep
    @Published var walkToken: Int = 0
    @Published var bathToken: Int = 0
    @Published var brushToken: Int = 0
    @Published var trickToken: Int = 0
    @Published var currentTrick: String = ""
    @Published var friendSpeech: String = ""
    @Published var toyToken: Int = 0

    private let storageKey = "maohai.petState.v1"
    private var lastTick: Date = Date()

    init() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(PetState.self, from: data) {
            state = decoded
        } else {
            state = PetState()
        }
        applyOfflineDecay()
        resetDailyIfNeeded()
        refreshSpeechForMood()
    }

    // MARK: - 持久化

    private func save() {
        state.lastSeen = Date()
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    // MARK: - 数值衰减

    /// 离线期间按小时衰减，封顶 48 小时，避免一觉醒来数值清零
    private func applyOfflineDecay() {
        let elapsed = min(Date().timeIntervalSince(state.lastSeen), 48 * 3600)
        guard elapsed > 60 else { return }
        let hours = elapsed / 3600
        state.fullness = clamp(state.fullness - hours * 3.0)
        state.happiness = clamp(state.happiness - hours * 1.5)
        // 离线时算休息，精神缓慢恢复
        state.energy = clamp(state.energy + hours * 2.0)
        save()
    }

    /// 前台每分钟 tick 一次
    func tick() {
        let now = Date()
        let minutes = now.timeIntervalSince(lastTick) / 60
        guard minutes >= 0.5 else { return }
        lastTick = now
        state.fullness = clamp(state.fullness - minutes * 0.15)
        state.happiness = clamp(state.happiness - minutes * 0.05)
        if isSleeping {
            state.energy = clamp(state.energy + minutes * 1.2)
            if state.energy >= 100 {
                isSleeping = false
                speech = "睡饱啦！星星满血复活！"
            }
        } else {
            state.energy = clamp(state.energy - minutes * 0.08)
        }
        save()
    }

    // MARK: - 互动

    func perform(_ action: PetAction) {
        if isSleeping && action != .rest {
            speech = "呼噜呼噜……星星在睡觉，点「休息」叫醒我吧"
            return
        }
        state.totalInteractions += 1
        switch action {
        case .pet:
            state.intimacy = clamp(state.intimacy + 4)
            state.happiness = clamp(state.happiness + 5)
            gainExperience(6)
            heartToken += 1
            bounceToken += 1
            state.dailyPet += 1; state.petCount += 1; state.gentleness += 1; state.charm += 1
            speech = pick(["好舒服呀，再摸摸星星嘛～",
                           "嘿嘿，主人的手最温暖了！",
                           "汪汪！星星最喜欢你了！",
                           "尾巴摇得停不下来啦！"])
        case .feed:
            if state.coins >= 10 {
                state.coins -= 10
                state.fullness = clamp(state.fullness + 25)
                state.happiness = clamp(state.happiness + 4)
                gainExperience(8)
                bounceToken += 1
                state.dailyFeed += 1; state.stamina += 2; showPose("sit")
                speech = pick(["啊呜啊呜，太好吃啦！",
                               "星星吃饱饱，长得壮壮的！",
                               "谢谢主人投喂，金毛的胃口可是很大的！"])
            } else {
                speech = "金币不够啦，陪星星玩球赚金币吧！"
            }
        case .playBall:
            if state.energy < 10 {
                speech = "星星没力气啦，先休息一下吧……"
                return
            }
            state.energy = clamp(state.energy - 8)
            state.fullness = clamp(state.fullness - 4)
            state.happiness = clamp(state.happiness + 10)
            state.intimacy = clamp(state.intimacy + 3)
            state.coins += 15
            gainExperience(12)
            ballToken += 1
            bounceToken += 1
            state.dailyBall += 1; state.activity += 2; state.intelligence += 1; showPose("sit")
            speech = pick(["球球！星星叼回来啦！",
                           "再扔一次再扔一次！",
                           "金毛寻回犬，寻回是我的看家本领！",
                           "跑起来耳朵都飞起来啦！"])
        case .rest:
            if isSleeping {
                isSleeping = false; pose = "stand"
                speech = "唔……星星醒啦，陪我玩吧！"
            } else {
                isSleeping = true; pose = "sleep"
                speech = "晚安，星星要做个有肉骨头的梦……"
            }
            gainExperience(2)
        }
        save()
    }

    func switchScene(_ scene: PetScene) {
        state.scene = scene
        switch scene {
        case .home: speech = "回到小窝啦，星星的专属地毯最舒服！"
        case .garden: speech = "花园的太阳暖洋洋，星星想打滚！"
        case .town: speech = "去小镇散步咯，星星走路带风！"
        case .snow: speech = "下雪啦！星星要在雪地里扑雪打滚！"
        case .saltlake: speech = "盐湖的日落好美，星星陪你慢慢看。"
        }
        bounceToken += 1
        save()
    }

    func showPose(_ p: String) {
        pose = p
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) { [weak self] in
            guard let self, !self.isSleeping else { return }
            self.pose = "stand"
        }
    }
    func walk() {
        resetDailyIfNeeded()
        state.dailyWalk += 1; state.activity += 1; state.stamina += 1
        walkToken += 1; bounceToken += 1
        speech = pick(["散步咯，星星闻闻路边的味道！", "走走走，星星带路！", "地板好凉快，星星小跑一下！"])
        gainExperience(4); save()
    }
    func resetDailyIfNeeded() {
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        let today = f.string(from: Date())
        if state.dailyDate != today {
            state.dailyDate = today; state.dailyPet = 0; state.dailyFeed = 0; state.dailyBall = 0; state.dailyWalk = 0; state.claimedTasks = []
        }
    }
    func claimTask(_ id: String, reward: Int) {
        resetDailyIfNeeded()
        guard !state.claimedTasks.contains(id) else { return }
        state.claimedTasks.append(id); state.coins += reward
        speech = "任务完成！奖励 \(reward) 金币，星星开心！"
        heartToken += 1; save()
    }
    func buy(item: String) {
        switch item {
        case "food":
            guard state.coins >= 30 else { speech = "金币不够啦，玩球赚金币吧！"; return }
            state.coins -= 30; state.foodCount += 1; state.fullness = clamp(state.fullness + 15); speech = "买了美味狗粮，星星先尝一口！"
        case "toy":
            guard state.coins >= 50 else { speech = "金币不够啦，玩球赚金币吧！"; return }
            state.coins -= 50; state.toyCount += 1; state.happiness = clamp(state.happiness + 12); state.charm += 2; speech = "新玩具！星星叼着不撒嘴！"
        case "groom":
            guard state.coins >= 40 else { speech = "金币不够啦，玩球赚金币吧！"; return }
            state.coins -= 40; state.grooming = clamp(state.grooming + 30); state.charm += 3; speech = "梳毛美容完成，星星闪闪发亮！"
        case "diamond":
            guard state.coins >= 100 else { speech = "金币不够啦，玩球赚金币吧！"; return }
            state.coins -= 100; state.diamonds += 5; speech = "换到 5 颗钻石，星星的宝藏！"
        default: return
        }
        gainExperience(5); heartToken += 1; save()
    }

    // MARK: - 洗澡 / 梳毛 / 训练
    func bath() {
        guard !isSleeping else { speech = "呼噜……洗澡等星星醒来再说"; return }
        state.bathCount += 1; state.totalInteractions += 1
        state.grooming = 100; state.happiness = clamp(state.happiness + 8)
        state.intimacy = clamp(state.intimacy + 3); state.charm += 2
        bathToken += 1; heartToken += 1; gainExperience(8)
        speech = pick(["泡泡好多！星星变成香香狗啦🫧", "甩甩水！星星洗得干干净净！", "洗完澡毛毛蓬蓬的，快摸摸！"])
        checkAchievements(); save()
    }
    func brush() {
        guard !isSleeping else { speech = "星星睡着啦，梳毛轻一点……"; return }
        state.totalInteractions += 1
        state.grooming = clamp(state.grooming + 18); state.happiness = clamp(state.happiness + 5)
        state.intimacy = clamp(state.intimacy + 3); state.charm += 1
        brushToken += 1; heartToken += 1; gainExperience(5)
        speech = pick(["梳得好舒服，星星要睡着了～", "金毛的长毛梳顺啦，闪闪发亮！", "再梳两下，星星最喜欢梳毛了"])
        checkAchievements(); save()
    }
    func train(_ trick: String) {
        guard !isSleeping else { speech = "星星在睡觉，训练等一会儿吧"; return }
        guard state.energy >= 5 else { speech = "星星没力气训练啦，先休息"; return }
        state.totalInteractions += 1
        state.energy = clamp(state.energy - 5); state.fullness = clamp(state.fullness - 2)
        let lv = (state.trickLevels[trick] ?? 0) + 1
        state.trickLevels[trick] = lv
        state.intelligence += 2; state.happiness = clamp(state.happiness + 6)
        currentTrick = trick; trickToken += 1
        let reward = 8 + min(20, lv * 2)
        state.coins += reward; gainExperience(10)
        switch trick {
        case "handshake": speech = "握手！星星的爪爪给你，熟练度 Lv.\(lv)，奖励 \(reward) 金币"
        case "spin": speech = "转圈圈！星星转得尾巴都飞起来，熟练度 Lv.\(lv)，奖励 \(reward) 金币"
        case "playdead": speech = "装死……星星演得像不像？熟练度 Lv.\(lv)，奖励 \(reward) 金币"
        default: speech = "训练完成！奖励 \(reward) 金币"
        }
        checkAchievements(); save()
    }
    func friendTap(_ who: String) {
        state.totalInteractions += 1; state.happiness = clamp(state.happiness + 4)
        heartToken += 1; gainExperience(4)
        friendSpeech = who == "samoyed"
            ? pick(["萨摩耶：星星！一起在雪地里打滚呀！", "萨摩耶笑得眼睛眯成一条线", "两个毛团子贴贴，暖和极了"])
            : pick(["深棕小伙伴：星星，球球分你一半！", "它摇着尾巴，粉围巾一晃一晃", "好朋友就是要一起晒太阳"])
        speech = friendSpeech
        save()
    }
    // MARK: - 装扮
    static let accessoryPrices: [String: Int] = ["scarf": 80, "hat": 100, "glasses": 120, "bow": 60]
    static let accessoryDiamondPrices: [String: Int] = ["crown": 30, "wings": 45]
    func buyOrEquipAccessory(_ id: String) {
        if state.ownedAccessories.contains(id) {
            state.equippedAccessory = state.equippedAccessory == id ? "" : id
            speech = state.equippedAccessory.isEmpty ? "装扮卸下来啦，星星还是本来的样子" : "戴好啦！星星今天超帅的！"
            heartToken += 1; save(); return
        }
        if let dPrice = Self.accessoryDiamondPrices[id] {
            guard state.diamonds >= dPrice else { speech = "钻石不够啦（需要 \(dPrice)💎），签到、成就和小游戏都能赚钻石哦"; return }
            state.diamonds -= dPrice
        } else {
            let price = Self.accessoryPrices[id] ?? 999
            guard state.coins >= price else { speech = "金币不够啦，陪星星玩小游戏赚金币吧！"; return }
            state.coins -= price
        }
        state.ownedAccessories.append(id); state.equippedAccessory = id
        state.charm += 5; gainExperience(6); heartToken += 1
        speech = "新装扮到手！星星戴上啦，快看看！"
        checkAchievements(); save()
    }
    // MARK: - 签到 / 相册 / 游戏
    var signedInToday: Bool { state.signInDate == Self.todayString() }
    static func todayString() -> String {
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"; return f.string(from: Date())
    }
    func signIn() {
        guard !signedInToday else { speech = "今天已经签到啦，明天星星还等你"; return }
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        state.signInStreak = state.signInDate == f.string(from: yesterday) ? state.signInStreak + 1 : 1
        state.signInDate = Self.todayString()
        let reward = 30 + min(70, state.signInStreak * 10)
        state.coins += reward; state.diamonds += 2; state.happiness = clamp(state.happiness + 6)
        heartToken += 1; gainExperience(6)
        speech = "签到成功！连续 \(state.signInStreak) 天，奖励 \(reward) 金币 + 2💎。星星一直都在哦"
        checkAchievements(); save()
    }
    func markAlbumViewed(_ index: Int) {
        if !state.albumViewed.contains(index) {
            state.albumViewed.append(index); checkAchievements(); save()
        }
    }
    func gameReward(coins: Int, score: Int, game: String) {
        state.coins += coins
        if score >= 15 || (game == "memory" && score <= 12) { state.diamonds += 2 }
        state.happiness = clamp(state.happiness + 8)
        state.activity += 2; gainExperience(10)
        if game == "catch" { state.catchBest = max(state.catchBest, score) }
        if game == "memory" { state.memoryBest = state.memoryBest == 0 ? score : min(state.memoryBest, score) }
        speech = "游戏结束！得了 \(score) 分，奖励 \(coins) 金币，星星玩得超开心！"
        heartToken += 1; checkAchievements(); save()
    }
    func setSound(_ on: Bool) { state.soundOn = on; save() }
    // MARK: - 成就
    static let achievementDefs: [(id: String, icon: String, title: String, desc: String)] = [
        ("pet10", "🤲", "摸摸头", "摸摸星星 10 次"),
        ("pet100", "💛", "最亲的人", "摸摸星星 100 次"),
        ("level5", "⭐", "茁壮成长", "星星达到 Lv.5"),
        ("level10", "🌟", "闪闪发光", "星星达到 Lv.10"),
        ("albumAll", "📸", "回忆收藏家", "看完星星的全部照片"),
        ("bath5", "🫧", "香香狗", "给星星洗澡 5 次"),
        ("trick10", "🎓", "小明星", "任一技能熟练度 Lv.10"),
        ("sign7", "📅", "天天见", "连续签到 7 天"),
        ("dress", "🎀", "时尚达人", "给星星买一件装扮"),
        ("catch20", "🎾", "接球高手", "接零食小游戏得 20 分"),
    ]
    func checkAchievements() {
        var newly: [String] = []
        func unlock(_ id: String, _ cond: Bool) {
            if cond && !state.achievements.contains(id) { state.achievements.append(id); newly.append(id) }
        }
        unlock("pet10", state.petCount >= 10)
        unlock("pet100", state.petCount >= 100)
        unlock("level5", state.level >= 5)
        unlock("level10", state.level >= 10)
        unlock("albumAll", state.albumViewed.count >= 28)
        unlock("bath5", state.bathCount >= 5)
        unlock("trick10", (state.trickLevels.values.max() ?? 0) >= 10)
        unlock("sign7", state.signInStreak >= 7)
        unlock("dress", !state.ownedAccessories.isEmpty)
        unlock("catch20", state.catchBest >= 20)
        if let first = newly.first,
           let def = Self.achievementDefs.first(where: { $0.id == first }) {
            state.coins += 50; state.diamonds += 5
            speech = "🏆 成就解锁「\(def.title)」！奖励 50 金币 + 5💎"
        }
    }
    // MARK: - 星星日记
    var todayDiary: String {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let lines = [
            "今天的风很轻，我在草地上打了个滚，毛上沾了草籽。想你的时候，我就看看天上的云。",
            "雪地里跑了一大圈，鼻子上沾了雪，凉凉的，好开心。下次还要一起踩雪。",
            "盐湖边的日落是橘子色的，我坐在木栈道上看了很久。好看的东西，要记下来给你看。",
            "今天和朋友们玩了一下午，萨摩耶笑起来眼睛都不见了。我也笑，尾巴摇个不停。",
            "午睡做了个梦，梦里有肉骨头和你的声音。醒来伸个懒腰，今天也是好日子。",
            "下雨天适合趴在小窝里听雨。你不用担心我，我把自己照顾得很好，毛都梳顺了。",
            "今天学会了新本领，练了好多遍。等你来看，我表演给你看，你一定会夸我。",
            "路边的花开了，我凑过去闻了闻，香香的。春天到了，日子慢慢变暖了。",
            "夜里星星很多，我数了数，数到一半睡着了。晚安，明天见。",
            "今天吃了好吃的，肚子圆圆的。吃饱了就想靠着你眯一会儿。",
            "我在雪地里刨了个小坑，藏了我的宝贝。其实宝贝就是今天的快乐，藏起来慢慢回味。",
            "风把耳朵吹得飞起来，我跑得更快了。自由的感觉，就是耳朵和尾巴一起飞。",
        ]
        var text = lines[day % lines.count]
        if state.fullness < 30 { text += "（肚子有点饿，想吃东西了）" }
        else if state.happiness > 85 { text += "（今天特别开心，因为你在）" }
        else if state.energy < 30 { text += "（有点困，想早点休息）" }
        return text
    }
    var isNight: Bool {
        let h = Calendar.current.component(.hour, from: Date())
        return h >= 20 || h < 6
    }


    // MARK: - 玩具模型
    static let toyDefs: [(id: String, emoji: String, name: String, price: Int)] = [
        ("tennis", "🎾", "网球", 40), ("frisbee", "🥏", "飞盘", 70),
        ("bone", "🦴", "大骨头", 50), ("duck", "🦆", "毛绒鸭", 90),
        ("rope", "🪢", "绳结", 60),
    ]
    static let toyDiamondPrices: [String: Int] = ["rainbowball": 25]
    func buyOrSelectToy(_ id: String) {
        if state.ownedToys.contains(id) {
            state.activeToy = state.activeToy == id ? "" : id
            speech = state.activeToy.isEmpty ? "玩具收起来啦" : "把玩具放到地上了，点它星星就跑过去玩！"
            save(); return
        }
        if let dPrice = Self.toyDiamondPrices[id] {
            guard state.diamonds >= dPrice else { speech = "钻石不够啦（需要 \(dPrice)💎），签到、成就和小游戏都能赚钻石哦"; return }
            state.diamonds -= dPrice
        } else {
            let price = Self.toyDefs.first(where: { $0.id == id })?.price ?? 999
            guard state.coins >= price else { speech = "金币不够啦，陪星星玩小游戏赚金币吧！"; return }
            state.coins -= price
        }
        state.ownedToys.append(id); state.activeToy = id
        state.toyCount += 1; state.happiness = clamp(state.happiness + 10)
        gainExperience(6); heartToken += 1; toyToken += 1
        speech = "新玩具！已经放到场景地面上了，点它试试！"
        checkAchievements(); save()
    }
    func cycleToy() {
        guard !state.ownedToys.isEmpty else { speech = "还没有玩具，去商店给星星买一个吧！"; return }
        if let i = state.ownedToys.firstIndex(of: state.activeToy) {
            let next = i + 1
            state.activeToy = next < state.ownedToys.count ? state.ownedToys[next] : ""
        } else {
            state.activeToy = state.ownedToys.first ?? ""
        }
        speech = state.activeToy.isEmpty ? "玩具都收起来啦" : "换了一个玩具在地上，点它玩！"
        save()
    }
    func playToy() {
        guard !isSleeping else { speech = "星星睡着啦，玩具等醒来再玩"; return }
        state.totalInteractions += 1
        state.happiness = clamp(state.happiness + 9); state.intimacy = clamp(state.intimacy + 3)
        state.energy = clamp(state.energy - 4); state.activity += 2
        toyToken += 1; heartToken += 1; bounceToken += 1; gainExperience(8)
        let name = Self.toyDefs.first(where: { $0.id == state.activeToy })?.name ?? "玩具"
        speech = pick(["星星叼起\(name)，尾巴摇成螺旋桨！", "扑住\(name)啦！星星得意地看你", "\(name)最好玩了，再来一次！"])
        checkAchievements(); save()
    }


    // MARK: - 钻石经济：兑换 / 相框 / 场景特效
    func exchangeCoinsToDiamonds() {
        guard state.coins >= 200 else { speech = "200 金币换 5💎，金币还不够哦"; return }
        state.coins -= 200; state.diamonds += 5
        speech = "兑换成功！+5💎，钻石可以买限定装扮和特效"
        heartToken += 1; save()
    }
    func exchangeDiamondsToCoins() {
        guard state.diamonds >= 5 else { speech = "5💎 换 180 金币，钻石还不够哦"; return }
        state.diamonds -= 5; state.coins += 180
        speech = "兑换成功！+180 金币"
        heartToken += 1; save()
    }
    static let frameDefs: [(id: String, name: String, price: Int)] = [
        ("gold", "金色相框", 15), ("sakura", "樱花相框", 20), ("starry", "星空相框", 25),
    ]
    func buyOrSelectFrame(_ id: String) {
        if state.ownedFrames.contains(id) {
            state.activeFrame = state.activeFrame == id ? "" : id
            speech = state.activeFrame.isEmpty ? "相框收起来啦" : "相框装上啦，去相册看看照片吧！"
            save(); return
        }
        let price = Self.frameDefs.first(where: { $0.id == id })?.price ?? 999
        guard state.diamonds >= price else { speech = "钻石不够啦（需要 \(price)💎），签到、成就和小游戏都能赚钻石哦"; return }
        state.diamonds -= price; state.ownedFrames.append(id); state.activeFrame = id
        speech = "相框买好啦，相册照片都镶上边框了！"
        heartToken += 1; save()
    }
    static let effectDefs: [(id: String, name: String, price: Int)] = [
        ("starlight", "星光特效", 20), ("petals", "花瓣特效", 20), ("fireflies", "萤火虫特效", 30),
    ]
    func buyOrSelectEffect(_ id: String) {
        if state.ownedEffects.contains(id) {
            state.activeEffect = state.activeEffect == id ? "" : id
            speech = state.activeEffect.isEmpty ? "特效关掉啦" : "特效开启！场景变得梦幻啦"
            save(); return
        }
        let price = Self.effectDefs.first(where: { $0.id == id })?.price ?? 999
        guard state.diamonds >= price else { speech = "钻石不够啦（需要 \(price)💎），签到、成就和小游戏都能赚钻石哦"; return }
        state.diamonds -= price; state.ownedEffects.append(id); state.activeEffect = id
        speech = "特效买好啦，回到场景看看！"
        heartToken += 1; save()
    }

    func rename(to newName: String) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        state.name = String(trimmed.prefix(8))
        speech = "好耶，以后就叫我\(state.name)啦！"
        save()
    }

    // MARK: - 工具

    private func gainExperience(_ amount: Int) {
        let oldLevel = state.level
        state.experience += amount
        if state.level > oldLevel {
            state.coins += 50
            speech = "升级啦！星星现在是 Lv.\(state.level)，奖励 50 金币！"
            heartToken += 1
        }
    }

    private func refreshSpeechForMood() {
        if state.fullness < 25 {
            speech = "肚子咕咕叫……星星想吃东西"
        } else if state.energy < 25 {
            speech = "好困呀，星星想眯一会儿……"
        } else if state.happiness < 30 {
            speech = "主人陪星星玩一会儿嘛"
        }
    }

    private func clamp(_ value: Double) -> Double {
        min(100, max(0, value))
    }

    private func pick(_ lines: [String]) -> String {
        lines.randomElement() ?? lines[0]
    }
}
