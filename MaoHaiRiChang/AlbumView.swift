import SwiftUI
import UIKit
import PhotosUI

/// 内置相册：28 张星星照片拼在 7 张图集里（每张 2x2，单格 640x800）
struct AlbumItem: Identifiable {
    let id: Int
    let caption: String
    var sheet: Int { id / 4 + 1 }
    var cell: Int { id % 4 }
}

enum AlbumData {
    static let captions: [String] = [
        "秋天里站得笔直，笑得最灿烂",
        "秋叶林里的侧脸，风都温柔了",
        "溪边看水，耳朵被风吹起来",
        "乖乖坐好，等一颗肉骨头",
        "桌子底下趴着睡，梦里也有你",
        "夜晚的星星，眼睛亮亮的",
        "小时候的星星，奶乎乎的",
        "雪地里笑开花，谁家星星这么可爱呀",
        "雪地里吐舌头，玩得满身雪",
        "狗聚会！星星和朋友们一起玩",
        "趴在雪地里，看着好朋友",
        "和萨摩耶贴贴，两个毛团子",
        "前爪搭着栏杆，想出来玩啦",
        "俯拍视角，和朋友们凑在一起",
        "雪地公园撒欢，跑成一团金色",
        "室内闻闻边牧，交个新朋友",
        "雪地泳池边，木屋和蓝天",
        "鼻子上沾了雪，凉凉的",
        "雪地里的小伙伴，认真闻雪",
        "刨雪刨得专心致志",
        "从上面看，星星在雪里挖宝藏",
        "和最爱的人合照，笑得最甜",
        "踩着雪向你走来",
        "坐在车尾箱边，看一望无际的雪原",
        "甩甩毛，雪花飞起来啦",
        "盐湖边站立，蓝天和湖水",
        "盐湖日落，晚风吹过耳朵",
        "木栈道上回头，湖水在身后发光",
    ]
    static var items: [AlbumItem] { captions.enumerated().map { AlbumItem(id: $0.offset, caption: $0.element) } }

    private static var sheetCache: [Int: UIImage] = [:]
    static func image(for item: AlbumItem) -> UIImage? {
        let sheetImg: UIImage?
        if let cached = sheetCache[item.sheet] {
            sheetImg = cached
        } else {
            let name = "album_sheet\(item.sheet)"
            var img = UIImage(named: "\(name).jpg")
            if img == nil, let p = Bundle.main.path(forResource: name, ofType: "jpg") {
                img = UIImage(contentsOfFile: p)
            }
            sheetCache[item.sheet] = img
            sheetImg = img
        }
        guard let sheet = sheetImg, let cg = sheet.cgImage else { return nil }
        let w = cg.width / 2, h = cg.height / 2
        let x = (item.cell % 2) * w, y = (item.cell / 2) * h
        guard let cropped = cg.cropping(to: CGRect(x: x, y: y, width: w, height: h)) else { return nil }
        return UIImage(cgImage: cropped)
    }
}

// MARK: - 导入照片（恬恬自己添加，存 Documents）
struct ImportedPhoto: Codable, Identifiable {
    var id: String
    var file: String
    var caption: String
}

@MainActor
final class ImportedAlbumStore: ObservableObject {
    @Published var photos: [ImportedPhoto] = []
    private let key = "xingxing.importedPhotos.v1"

    init() { load() }

    private var docs: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let list = try? JSONDecoder().decode([ImportedPhoto].self, from: data) {
            photos = list.filter { FileManager.default.fileExists(atPath: docs.appendingPathComponent($0.file).path) }
        }
    }
    private func persist() {
        if let data = try? JSONEncoder().encode(photos) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
    func image(for photo: ImportedPhoto) -> UIImage? {
        UIImage(contentsOfFile: docs.appendingPathComponent(photo.file).path)
    }
    func add(imageData: Data) {
        guard let img = UIImage(data: imageData) else { return }
        // 压缩：长边 1200，JPEG 0.82
        let maxSide: CGFloat = 1200
        let scale = min(1, maxSide / max(img.size.width, img.size.height))
        let size = CGSize(width: img.size.width * scale, height: img.size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: size)
        let resized = renderer.image { _ in img.draw(in: CGRect(origin: .zero, size: size)) }
        guard let jpeg = resized.jpegData(compressionQuality: 0.82) else { return }
        let id = UUID().uuidString
        let file = "imported_\(id).jpg"
        do {
            try jpeg.write(to: docs.appendingPathComponent(file))
            photos.insert(ImportedPhoto(id: id, file: file, caption: ""), at: 0)
            persist()
        } catch { }
    }
    func delete(_ photo: ImportedPhoto) {
        try? FileManager.default.removeItem(at: docs.appendingPathComponent(photo.file))
        photos.removeAll { $0.id == photo.id }
        persist()
    }
    func setCaption(_ photo: ImportedPhoto, caption: String) {
        if let i = photos.firstIndex(where: { $0.id == photo.id }) {
            photos[i].caption = caption
            persist()
        }
    }
}

// MARK: - 相册界面
struct AlbumView: View {
    @ObservedObject var store: PetStore
    @StateObject private var imported = ImportedAlbumStore()
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var selectedBuiltin: AlbumItem?
    @State private var selectedImported: ImportedPhoto?
    @State private var captionDraft = ""
    @Environment(\.dismiss) private var dismiss
    private let brown = Color(red: 0.36, green: 0.25, blue: 0.16)
    @ViewBuilder private var frameBorder: some View {
        switch store.state.activeFrame {
        case "gold":
            RoundedRectangle(cornerRadius: 14).stroke(
                LinearGradient(colors: [Color(red: 1.0, green: 0.84, blue: 0.30), Color(red: 0.85, green: 0.62, blue: 0.15)],
                               startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 5)
        case "sakura":
            RoundedRectangle(cornerRadius: 14).stroke(Color(red: 0.98, green: 0.62, blue: 0.75), lineWidth: 5)
        case "starry":
            RoundedRectangle(cornerRadius: 14).stroke(Color(red: 0.25, green: 0.35, blue: 0.75), lineWidth: 5)
        default:
            EmptyView()
        }
    }
    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10),
                           GridItem(.flexible(), spacing: 10)]

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("星星一直都在，陪你把日子过成喜欢的样子。")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(brown.opacity(0.8))
                    HStack {
                        Text("💛 我的珍藏").font(.system(size: 18, weight: .heavy, design: .rounded)).foregroundColor(brown)
                        Spacer()
                        PhotosPicker(selection: $pickerItems, maxSelectionCount: 20, matching: .images) {
                            Label("添加照片", systemImage: "plus.circle.fill")
                                .font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                                .padding(.horizontal, 14).padding(.vertical, 8)
                                .background(brown).clipShape(Capsule())
                        }
                    }
                    if imported.photos.isEmpty {
                        Text("把你手机里的星星照片加进来吧，它们会一直保存在这里。")
                            .font(.system(size: 13)).foregroundColor(brown.opacity(0.65))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14).background(Color.white.opacity(0.7))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    } else {
                        LazyVGrid(columns: columns, spacing: 10) {
                            ForEach(imported.photos) { photo in
                                Button { selectedImported = photo; captionDraft = photo.caption } label: {
                                    ZStack(alignment: .bottomLeading) {
                                        if let img = imported.image(for: photo) {
                                            Image(uiImage: img).resizable().scaledToFill()
                                        } else { Color.gray.opacity(0.3) }
                                        Text("我的珍藏").font(.system(size: 10, weight: .bold)).foregroundColor(.white)
                                            .padding(.horizontal, 7).padding(.vertical, 3)
                                            .background(Color.black.opacity(0.45)).clipShape(Capsule()).padding(6)
                                    }
                                    .frame(height: 130).clipShape(RoundedRectangle(cornerRadius: 14))
                                }
                            }
                        }
                    }
                    Text("📸 星星相册").font(.system(size: 18, weight: .heavy, design: .rounded)).foregroundColor(brown)
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(AlbumData.items) { item in
                            Button {
                                selectedBuiltin = item
                                store.markAlbumViewed(item.id)
                            } label: {
                                if let img = AlbumData.image(for: item) {
                                    Image(uiImage: img).resizable().scaledToFill()
                                        .frame(height: 130).clipShape(RoundedRectangle(cornerRadius: 14))
                                        .overlay(frameBorder)
                                } else {
                                    Color.orange.opacity(0.25).frame(height: 130)
                                        .clipShape(RoundedRectangle(cornerRadius: 14))
                                }
                            }
                        }
                    }
                    Text("已看 \(store.state.albumViewed.count)/28 张 · 看完全部解锁成就「回忆收藏家」")
                        .font(.system(size: 12, weight: .semibold)).foregroundColor(brown.opacity(0.6))
                }
                .padding(16)
            }
            .background(Color(red: 1.0, green: 0.96, blue: 0.89).ignoresSafeArea())
            .navigationTitle("星星相册")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("完成") { dismiss() } } }
        }
        .onChange(of: pickerItems) { items in
            guard !items.isEmpty else { return }
            Task {
                for item in items {
                    if let data = try? await item.loadTransferable(type: Data.self) {
                        imported.add(imageData: data)
                    }
                }
                pickerItems = []
            }
        }
        .sheet(item: $selectedBuiltin) { item in
            AlbumDetailView(store: store, startIndex: item.id)
        }
        .sheet(item: $selectedImported) { photo in
            VStack(spacing: 14) {
                if let img = imported.image(for: photo) {
                    Image(uiImage: img).resizable().scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                }
                TextField("给这张照片写句话…", text: $captionDraft)
                    .textFieldStyle(.roundedBorder)
                HStack(spacing: 12) {
                    Button("保存配文") { imported.setCaption(photo, caption: captionDraft); selectedImported = nil }
                        .font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                        .padding(.horizontal, 18).padding(.vertical, 11)
                        .background(brown).clipShape(Capsule())
                    Button(role: .destructive) { imported.delete(photo); selectedImported = nil } label: {
                        Text("删除照片").font(.system(size: 15, weight: .bold))
                            .padding(.horizontal, 18).padding(.vertical, 11)
                            .background(Color.red.opacity(0.12)).clipShape(Capsule())
                    }
                }
                Spacer()
            }
            .padding(18)
            .background(Color(red: 1.0, green: 0.96, blue: 0.89).ignoresSafeArea())
        }
    }
}

struct AlbumDetailView: View {
    @ObservedObject var store: PetStore
    @State var index: Int
    @Environment(\.dismiss) private var dismiss
    init(store: PetStore, startIndex: Int) { self.store = store; _index = State(initialValue: startIndex) }
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            TabView(selection: $index) {
                ForEach(AlbumData.items) { item in
                    VStack(spacing: 16) {
                        if let img = AlbumData.image(for: item) {
                            Image(uiImage: img).resizable().scaledToFit()
                                .clipShape(RoundedRectangle(cornerRadius: 18))
                        }
                        Text(item.caption)
                            .font(.system(size: 17, weight: .semibold, design: .rounded))
                            .foregroundColor(.white).multilineTextAlignment(.center)
                        Text("\(item.id + 1) / 28").font(.system(size: 13)).foregroundColor(.white.opacity(0.6))
                    }
                    .padding(20).tag(item.id)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            VStack {
                HStack { Spacer(); Button("关闭") { dismiss() }.foregroundColor(.white).padding() }
                Spacer()
            }
        }
        .onChange(of: index) { i in store.markAlbumViewed(i) }
    }
}
