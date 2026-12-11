import SwiftUI
import UIKit

struct DeskItem: Identifiable {
    var id: Int
    var name: String
    var x: Double
    var y: Double
    var scale: Double
}

enum DeskArt {
    // Standalone PNG resources are bundled files, not asset-catalog entries.
    // Resolve explicitly so a failed lookup cannot silently render an empty Image.
    static let background: UIImage? = {
        guard let url = Bundle.main.url(forResource: "DeskBackground", withExtension: "png") else { return nil }
        return UIImage(contentsOfFile: url.path)
    }()
    static let sprites: [UIImage] = {
        guard let image = UIImage(named: "DeskStickers")?.cgImage else { return [] }
        return (0..<12).compactMap { index in
            let w = image.width / 4, h = image.height / 3
            let r = DeskComposition.recipes[index].crop
            let rect = CGRect(x: Double((index % 4) * w) + r.minX,y: Double((index / 4) * h) + r.minY,width: r.width,height: r.height)
            guard let crop = image.cropping(to: rect) else { return nil }
            return UIImage(cgImage: crop)
        }
    }()
    static let items: [DeskItem] = [
        .init(id: 0,name: "竖排藏书",x: 0.56,y: 0.154,scale: 0.19),
        .init(id: 1,name: "绣球花瓶",x: 0.46,y: 0.60,scale: 0.24),
        .init(id: 2,name: "小帆船",x: 0.75,y: 0.145,scale: 0.23),
        .init(id: 3,name: "瓷杯与茶碟",x: 0.76,y: 0.80,scale: 0.27),
        .init(id: 4,name: "黄铜台灯",x: 0.20,y: 0.60,scale: 0.32),
        .init(id: 5,name: "植物手账",x: 0.39,y: 0.76,scale: 0.36),
        .init(id: 6,name: "灯塔明信片",x: 0.57,y: 0.32,scale: 0.22),
        .init(id: 7,name: "贝壳托盘",x: 0.78,y: 0.65,scale: 0.31),
        .init(id: 8,name: "玻璃香氛蜡烛",x: 0.92,y: 0.33,scale: 0.15),
        .init(id: 9,name: "横放书册",x: 0.76,y: 0.34,scale: 0.20),
        .init(id: 10,name: "金色钢笔",x: 0.49,y: 0.87,scale: 0.24),
        .init(id: 11,name: "多肉盆栽",x: 0.91,y: 0.155,scale: 0.17)
    ]
}

struct DeskSceneView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var placements: [DeskPlacement] = []
    @State private var selected: Int?
    @State private var dragging: Int?
    @State private var moving: CGPoint?
    @State private var grab = CGSize.zero
    @State private var free = false
    @State private var status = "选一件喜欢的物品，开始布置。"
    @State private var canSave = false
    @State private var confirmReset = false
    @State private var showSaved = false
    private let ocean = Color(red: 0.12,green: 0.35,blue: 0.34)
    private var file: URL { URL.documentsDirectory.appending(path: "mood-harbour-desk-v1.json") }
    private var complete: Bool { placements.count == DeskRules.count }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading,spacing: 14) {
                HStack {
                    VStack(alignment: .leading,spacing: 4) {
                        Text("SEASIDE STUDIO").font(.caption2.weight(.semibold)).tracking(2).foregroundStyle(ocean)
                        Text("把日常，贴成风景。").font(.title2.bold())
                    }
                    Spacer()
                    Text("\(placements.count) / 12").monospacedDigit().foregroundStyle(ocean)
                }
                Picker("玩法",selection: $free) { Text("轻整理").tag(false); Text("自由造景").tag(true) }.pickerStyle(.segmented)
                Text(free ? "点选贴纸后点场景任意位置，也可以直接拖动。" : "选中贴纸查看推荐位置；拖近、点亮起的位置，或使用帮我归位。")
                    .font(.caption).foregroundStyle(.secondary)
                GeometryReader { geo in
                    let w = geo.size.width
                    ZStack(alignment: .topLeading) {
                        background(width: w)
                            .frame(width: w,height: w * 1.5)
                            .clipShape(RoundedRectangle(cornerRadius: 22))
                            .position(x: w / 2,y: w * 0.75)
                            .onTapGesture { location in
                                guard let id = selected else { return }
                                place(id,at: CGPoint(x: location.x / w,y: location.y / (w * 1.5)))
                            }
                        RoundedRectangle(cornerRadius: 18).fill(Color(red: 0.94,green: 0.91,blue: 0.85))
                            .frame(width: w,height: w * 1.06).position(x: w / 2,y: w * 2.08)
                        if let id = selected, !free, let item = DeskArt.items.first(where: { $0.id == id }) {
                            RoundedRectangle(cornerRadius: 12).fill(.white.opacity(0.35))
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(ocean,style: StrokeStyle(lineWidth: 2,dash: [5,4])))
                                .frame(width: max(52,w * item.scale),height: max(48,w * item.scale * 2 / 3))
                                .position(x: item.x * w,y: item.y * w * 1.5)
                                .onTapGesture { settle(item) }
                                .accessibilityLabel("放置\(item.name)").accessibilityAddTraits(.isButton).accessibilityAction { settle(item) }
                        }
                        ForEach(DeskArt.items) { item in sticker(item, width: w) }
                    }.coordinateSpace(name: "desk")
                }.aspectRatio(1 / 2.62,contentMode: .fit)
                controls
            }.padding(16)
        }.scrollDisabled(dragging != nil)
            .background(Color(red: 0.97,green: 0.96,blue: 0.93)).tint(ocean)
            .navigationTitle("海边书桌").navigationBarTitleDisplayMode(.inline)
            .task { load() }
            .alert("布置已保存",isPresented: $showSaved) { Button("继续欣赏",role: .cancel) {} }
            .confirmationDialog("将所有物品放回托盘？",isPresented: $confirmReset,titleVisibility: .visible) {
                Button("重新布置",role: .destructive) { placements = []; selected = nil; save() }
                Button("保留布置",role: .cancel) {}
            }
    }
    @ViewBuilder private func background(width: CGFloat) -> some View {
        if let image = DeskArt.background {
            Image(uiImage: image).resizable().scaledToFill()
                .accessibilityLabel("海边书桌背景：窗外海景、两层书架和木质桌面")
                .accessibilityIdentifier("desk.background.loaded")
        } else {
            VStack(spacing: 12) {
                Image(systemName: "photo.badge.exclamationmark").font(.largeTitle)
                Text("书桌背景未能读取，请重新安装最新构建。")
            }.foregroundStyle(ocean).frame(width: width,height: width * 1.5)
                .background(Color.white)
                .accessibilityIdentifier("desk.background.failed")
        }
    }
    private func sticker(_ item: DeskItem, width w: CGFloat) -> some View {
                            let saved = placements.first { $0.id == item.id }
                            let center = saved.map { CGPoint(x: $0.x * w,y: $0.y * w * 1.5) } ?? tray(item.id,w)
                            let size = saved == nil ? w * 0.27 : w * item.scale
                            return VStack(spacing: 2) {
                                if DeskArt.sprites.count == 12 {
                                    Image(uiImage: DeskArt.sprites[item.id]).resizable().scaledToFit()
                                }
                                if saved == nil { Text(item.name).font(.caption2).foregroundStyle(ocean) }
                            }
                            .frame(width: size,height: saved == nil ? w * 0.28 : size * 2 / 3)
                            .background { if saved == nil { RoundedRectangle(cornerRadius: 12).fill(.white.opacity(selected == item.id ? 0.95 : 0.55)) } }
                            .overlay { if selected == item.id { RoundedRectangle(cornerRadius: 12).stroke(ocean.opacity(0.8),lineWidth: 2) } }
                            .contentShape(Rectangle())
                            .position(dragging == item.id ? moving ?? center : center)
                            .zIndex(dragging == item.id ? 100 : saved == nil ? 20 : 10 + (saved?.y ?? 0))
                            .onTapGesture { selected = item.id; status = "已选中\(item.name)。" }
                            .highPriorityGesture(DragGesture(minimumDistance: 6,coordinateSpace: .named("desk"))
                                .onChanged { value in
                                    if dragging == nil { grab = CGSize(width: value.startLocation.x - center.x,height: value.startLocation.y - center.y) }
                                    selected = item.id; dragging = item.id
                                    moving = CGPoint(x: value.location.x - grab.width,y: value.location.y - grab.height)
                                }
                                .onEnded { value in
                                    let p = CGPoint(x: (value.location.x - grab.width) / w,y: (value.location.y - grab.height) / (w * 1.5))
                                    place(item.id,at: p); dragging = nil; moving = nil
                                })
                            .accessibilityLabel("\(item.name)，\(saved == nil ? "未放置" : "已放置")")
                            .accessibilityAddTraits(.isButton)
                            .accessibilityAction { selected = item.id; status = "已选中\(item.name)，可使用帮我归位。" }
    }
    private var controls: some View {
        VStack(alignment: .leading, spacing: 14) {
                Text(status).font(.footnote).foregroundStyle(ocean).accessibilityAddTraits(.updatesFrequently)
                if let id = selected, let item = DeskArt.items.first(where: { $0.id == id }) {
                    HStack {
                        Button("帮我归位",systemImage: "sparkles") { settle(item) }.buttonStyle(.borderedProminent)
                        Button("放回托盘") { placements.removeAll { $0.id == id }; selected = nil; save() }.buttonStyle(.bordered)
                    }
                }
                if complete { Label("属于你的海边书桌，布置好了。",systemImage: "checkmark.seal.fill").font(.headline).foregroundStyle(ocean) }
                HStack {
                    Button("保存布置",systemImage: "bookmark") { showSaved = save() }.buttonStyle(.borderedProminent).disabled(!canSave)
                    Spacer()
                    Button("重新布置",systemImage: "arrow.counterclockwise") { confirmReset = true }.buttonStyle(.bordered)
                }
                Text("布置会自动保存在这台手机。不限时、不扣分，可随时离开再回来。") .font(.caption).foregroundStyle(.secondary)
        }
    }
    private func tray(_ id: Int,_ w: CGFloat) -> CGPoint { CGPoint(x: w * (0.17 + Double(id % 3) * 0.33),y: w * (1.70 + Double(id / 3) * 0.25)) }
    private func settle(_ item: DeskItem) { commit(.init(id: item.id,x: item.x,y: item.y)) }
    private func place(_ id: Int,at p: CGPoint) {
        guard let item = DeskArt.items.first(where: { $0.id == id }) else { return }
        if free && p.y >= 0 && p.y <= 1 {
            commit(.init(id: id,x: min(0.92,max(0.08,p.x)),y: min(0.91,max(0.08,p.y))))
        } else if DeskRules.near(x: p.x,y: p.y,targetX: item.x,targetY: item.y) { settle(item) }
        else { status = "可以再试试，或点“帮我归位”。" }
    }
    private func commit(_ p: DeskPlacement) {
        guard DeskRules.valid(p) else { return }
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { placements.removeAll { $0.id == p.id }; placements.append(p); selected = nil }
        UISelectionFeedbackGenerator().selectionChanged(); save()
    }
    @discardableResult private func save() -> Bool {
        guard canSave else { return false }
        do { try JSONEncoder().encode(placements).write(to: file,options: .atomic); status = "布置已保存在本机。"; return true }
        catch { status = "保存失败，请稍后再试。"; return false }
    }
    private func load() {
        guard !canSave else { return }
        do { if FileManager.default.fileExists(atPath: file.path) { placements = try DeskRules.load(Data(contentsOf: file)) }; canSave = true }
        catch { status = "历史布置无法读取，原文件已保留；暂不覆盖保存。" }
    }
}
