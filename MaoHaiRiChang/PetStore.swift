import Foundation
import SwiftUI

/// 场景：小窝 / 花园 / 小镇
enum PetScene: String, CaseIterable, Codable {
    case home = "小窝"
    case garden = "花园"
    case town = "小镇"
    case snow = "雪地"

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .garden: return "leaf.fill"
        case .town: return "building.2.fill"
        case .snow: return "snowflake"
        }
    }

    var subtitle: String {
        switch self {
        case .home: return "客厅 · 悠闲陪伴"
        case .garden: return "花园 · 晒太阳打滚"
        case .town: return "小镇 · 黄昏散步"
        case .snow: return "雪地 · 扑雪撒欢"
        }
    }
    var backgroundName: String {
        switch self { case .home: return "bg_home"; case .garden: return "bg_garden"; case .town: return "bg_town"; case .snow: return "bg_snow" }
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
        }
    }

    var groundColor: Color {
        switch self {
        case .home: return Color(red: 0.96, green: 0.82, blue: 0.62)
        case .garden: return Color(red: 0.62, green: 0.85, blue: 0.55)
        case .town: return Color(red: 0.92, green: 0.86, blue: 0.74)
        case .snow: return Color(red: 0.97, green: 0.98, blue: 1.0)
        }
    }

    var decorations: [String] {
        switch self {
        case .home: return ["🪴", "🛋️", "🧸"]
        case .garden: return ["🌻", "🌷", "🦋"]
        case .town: return ["🏠", "🌳", "☁️"]
        case .snow: return ["❄️", "⛄", "🌲"]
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

    var level: Int { experience / 100 + 1 }
    var levelProgress: Double { Double(experience % 100) / 100.0 }

    var scene: PetScene {
        get { PetScene(rawValue: sceneRaw) ?? .home }
        set { sceneRaw = newValue.rawValue }
    }
    enum CodingKeys: String, CodingKey { case name, experience, fullness, energy, intimacy, happiness, coins, sceneRaw, lastSeen, totalInteractions, diamonds, grooming, stamina, intelligence, activity, charm, gentleness, dailyDate, dailyPet, dailyFeed, dailyBall, dailyWalk, claimedTasks, foodCount, toyCount }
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
            state.dailyPet += 1; state.gentleness += 1; state.charm += 1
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
