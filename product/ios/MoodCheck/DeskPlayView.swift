import SwiftUI
import UIKit
import AVFoundation

enum StickerSceneArt {
    private static let backgrounds: [String:UIImage] = Dictionary(uniqueKeysWithValues: DecorScene.all.compactMap { scene in
        guard let url=Bundle.main.url(forResource:scene.background,withExtension:"png"),
              let image=UIImage(contentsOfFile:url.path) else { return nil }
        return (scene.id,image)
    })
    static func background(for scene:DecorScene) -> UIImage? { backgrounds[scene.id] }
    private static let themedImages: [String:[UIImage]] = Dictionary(uniqueKeysWithValues: DecorScene.all.filter { $0.id != "seaside" }.map { scene in
        var sources: [String:CGImage] = [:]
        for name in Set(scene.items.compactMap(\.atlasResource)) {
            if let url=Bundle.main.url(forResource:name,withExtension:"png"),let image=UIImage(contentsOfFile:url.path)?.cgImage { sources[name]=image }
        }
        let images=scene.items.compactMap { item -> UIImage? in
            guard let name=item.atlasResource,let cropped=sources[name]?.cropping(to:item.crop) else { return nil }
            return UIImage(cgImage:cropped)
        }
        return (scene.id,images)
    })
    static func images(for scene:DecorScene) -> [UIImage] {
        scene.id == "seaside" ? images : themedImages[scene.id] ?? []
    }
    static let shellCase:UIImage? = {
        guard let url=Bundle.main.url(forResource:"SeasideShellCaseV2",withExtension:"png"),let image=UIImage(contentsOfFile:url.path)?.cgImage,
              let cropped=image.cropping(to:CGRect(x:145,y:80,width:1225,height:865)) else { return nil }
        return UIImage(cgImage:cropped)
    }()
    static let background: UIImage? = {
        guard let url = Bundle.main.url(forResource:"SeasideBackdropV2",withExtension:"png") else { return nil }
        return UIImage(contentsOfFile:url.path)
    }()
    static let images: [UIImage] = {
        guard let url=Bundle.main.url(forResource:"SeasideAtlasV2",withExtension:"png"),let atlas=UIImage(contentsOfFile:url.path)?.cgImage else { return [] }
        let corrected = Bundle.main.url(forResource:"SeasideDeskCorrections",withExtension:"png")
            .flatMap { UIImage(contentsOfFile:$0.path)?.cgImage }
        let writing = Bundle.main.url(forResource:"SeasideWritingItems",withExtension:"png")
            .flatMap { UIImage(contentsOfFile:$0.path)?.cgImage }
        return StickerSceneModel.items.compactMap { item in
            if item.writingArt {
                guard let image=writing?.cropping(to:item.crop) else { return nil }
                return UIImage(cgImage:image)
            }
            if let index = item.legacyIndex {
                return DeskArt.sprites.indices.contains(index) ? DeskArt.sprites[index] : nil
            }
            if item.isShellCase { return shellCase }
            if item.correctedArt {
                guard let image=corrected?.cropping(to:item.crop) else { return nil }
                return UIImage(cgImage:image)
            }
            guard let image=atlas.cropping(to:item.crop) else { return nil }
            return UIImage(cgImage:image)
        }
    }()
}

// A fixed viewport keeps all targets and the complete tray reachable while dragging.
struct DeskPlayView: View {
    let scene: DecorScene
    init(scene:DecorScene = .seaside) { self.scene=scene }
    private var items: [StickerSceneModel.Item] { scene.items }
    private var images: [UIImage] { StickerSceneArt.images(for:scene) }
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var appPhase
    @AppStorage("moodHarbour.decorMusicEnabled") private var musicEnabled = false
    @StateObject private var music = SceneMusicPlayer()
    @State private var sceneVisible = false
    @State private var placements: [DeskPlacement] = []
    @State private var selected: Int?
    @State private var dragging: Int?
    @State private var moving: CGPoint?
    @State private var grab = CGSize.zero
    @State private var free = false
    @State private var status = "点选物品，再点亮起的位置；所有物品均可移动。"
    @State private var ready = false
    @State private var resetDialog = false
    private let ocean = Color(red: 0.12,green: 0.35,blue: 0.34)
    private var file: URL { URL.documentsDirectory.appending(path:scene.saveName) }
    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Picker("玩法",selection: $free) { Text("轻整理").tag(false); Text("自由造景").tag(true) }.pickerStyle(.segmented)
                Text("\(placements.count)/\(items.count)").font(.caption.monospacedDigit()).foregroundStyle(ocean)
            }
            GeometryReader { geo in
                let layout = DeskLayout(width: geo.size.width,height: geo.size.height,aspect:1.25,trayRows:scene.trayRows)
                playfield(layout)
            }
            footer
        }.padding(.horizontal,12).padding(.bottom,4)
            .background(Color(red: 0.97,green: 0.96,blue: 0.93)).tint(ocean)
            .navigationTitle(scene.title).navigationBarTitleDisplayMode(.inline).harbourNavigationStyle()
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        musicEnabled.toggle()
                    } label: {
                        Label(musicEnabled ? "音乐开" : "音乐关",systemImage:musicEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                            .font(.caption).labelStyle(.titleAndIcon)
                    }
                    .accessibilityLabel(musicEnabled ? "关闭背景音乐" : "开启背景音乐")
                    .accessibilityValue(musicEnabled ? "已开启" : "已关闭")
                    .accessibilityHint("音乐开关会自动记住")
                    Menu {
                        Toggle("背景音乐",isOn:$musicEnabled)
                        Button("保存布置",systemImage: "bookmark") { save() }.disabled(!ready)
                        Button("开始新一轮 · 全部放回托盘",systemImage: "arrow.counterclockwise",role: .destructive) { resetDialog = true }
                    } label: { Image(systemName: "ellipsis.circle") }
                }
            }
            .confirmationDialog("将物品放回托盘？",isPresented: $resetDialog,titleVisibility: .visible) {
                Button("重新布置",role: .destructive) { placements = []; selected = nil; dragging = nil; moving = nil; save() }
            }
            .task { load() }
            .onAppear { sceneVisible=true; updateMusic() }
            .onDisappear { sceneVisible=false; updateMusic() }
            .onChange(of:musicEnabled) { _,enabled in
                if enabled { music.resumeAfterUserAction() }
                updateMusic()
            }
            .onChange(of:appPhase) { _,_ in updateMusic() }
            .onChange(of:music.errorMessage) { _,message in
                if let message { status=message }
            }
            .onReceive(NotificationCenter.default.publisher(for:AVAudioSession.interruptionNotification)) {
                music.handleInterruption($0)
            }
            .onReceive(NotificationCenter.default.publisher(for:AVAudioSession.routeChangeNotification)) { notification in
                let reason=notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
                if sceneVisible && reason == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue {
                    musicEnabled=false
                }
            }
    }
    private func updateMusic() {
        music.update(sceneID:scene.id,enabled:musicEnabled,visible:sceneVisible,active:appPhase == .active)
    }
    private func playfield(_ layout: DeskLayout) -> some View {
        ZStack(alignment: .topLeading) {
            Group {
                if let image = StickerSceneArt.background(for:scene) { Image(uiImage: image).resizable() }
                else { Color.white.overlay(Text("背景未能读取")) }
            }
            .frame(width: layout.boardWidth,height: layout.boardHeight)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .position(x: layout.width / 2,y: layout.boardHeight / 2)
            .gesture(SpatialTapGesture(coordinateSpace:.named("fixedDesk")).onEnded { event in
                guard let id=selected else { return }
                let p=layout.normalized(x:event.location.x,y:event.location.y)
                place(id,x:p.x,y:p.y)
            })
            RoundedRectangle(cornerRadius: 16).fill(Color(red: 0.92,green: 0.88,blue: 0.80))
                .frame(width: layout.width,height: layout.trayHeight)
                .position(x: layout.width / 2,y: layout.boardHeight + 12 + layout.trayHeight / 2)
            if let id = selected, !free, images.count == items.count, let item = items.first(where: { $0.id == id }) {
                let p = destination(item)
                Image(uiImage: images[item.id]).resizable().scaledToFit()
                    .opacity(0.30)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(ocean.opacity(0.6),style: StrokeStyle(lineWidth: 1,dash: [3,3])))
                    .frame(width:item.width * layout.boardWidth,height:item.height * layout.boardWidth)
                    .position(x: layout.boardX + p.x * layout.boardWidth,y: p.y * layout.boardHeight)
                    .onTapGesture { commit(p) }
                    .zIndex(90)
                    .accessibilityLabel("放置\(item.name)").accessibilityAddTraits(.isButton).accessibilityAction { commit(p) }
            }
            ForEach(items) { item in piece(item,layout) }
        }.coordinateSpace(name: "fixedDesk")
            .frame(width: layout.width,height: layout.height,alignment: .topLeading)
    }
    private func piece(_ item: StickerSceneModel.Item,_ layout: DeskLayout) -> some View {
        let saved = placements.first { $0.id == item.id }
        let t = layout.trayCenter(item.id)
        let center = saved.map { CGPoint(x: layout.boardX + $0.x * layout.boardWidth,y: $0.y * layout.boardHeight) } ?? CGPoint(x: t.x,y: t.y)
        let recipe = item
        let width = saved == nil && dragging != item.id ? layout.width / 6 - 4 : recipe.width * layout.boardWidth
        let height = saved == nil && dragging != item.id ? layout.cellHeight - 4 : recipe.height * layout.boardWidth
        return Group {
            if images.count == items.count { Image(uiImage: images[item.id]).resizable().scaledToFit() }
            else { Image(systemName: "photo") }
        }
        .frame(width: width,height: height)
        .shadow(color: .black.opacity(saved == nil ? 0 : 0.14),radius: 1.5,x: 1,y: 2)
        .background { if saved == nil && dragging != item.id { RoundedRectangle(cornerRadius: 10).fill(.white.opacity(0.65)) } }
        .overlay { if selected == item.id { RoundedRectangle(cornerRadius: 10).stroke(ocean.opacity(0.7),lineWidth: 1.5) } }
        .contentShape(Rectangle())
        .position(dragging == item.id ? moving ?? center : center)
        .zIndex(dragging == item.id ? 100 : saved == nil ? 30 : item.depth)
        .onTapGesture { selected = item.id; status = item.name + " · 点亮起的位置或帮我归位" }
        .simultaneousGesture(DragGesture(minimumDistance: 8,coordinateSpace: .named("fixedDesk"))
            .onChanged { value in
                if dragging == nil { grab = CGSize(width: value.startLocation.x - center.x,height: value.startLocation.y - center.y) }
                dragging = item.id; selected = item.id
                moving = CGPoint(x: value.location.x - grab.width,y: value.location.y - grab.height)
            }.onEnded { value in
                let p = layout.normalized(x: value.location.x - grab.width,y: value.location.y - grab.height)
                place(item.id,x: p.x,y: p.y); moving = nil; dragging = nil
            })
        .accessibilityLabel(item.name + (saved == nil ? "，未放置" : "，已放置"))
        .accessibilityAddTraits(.isButton).accessibilityAction { selected = item.id }
    }
    private var footer: some View {
        VStack(spacing: 2) {
            if let id = selected, let item = items.first(where: { $0.id == id }) {
                HStack {
                    Text(item.name).font(.caption).lineLimit(1)
                    Spacer()
                    Button("帮我归位") { commit(destination(item)) }.buttonStyle(.borderedProminent)
                    Button("放回") { placements.removeAll { $0.id == id }; selected = nil; save() }.buttonStyle(.bordered)
                }.font(.caption).controlSize(.small)
            } else { Text(placements.count == items.count ? "\(items.count)件物品布置完成，可从右上角开始新一轮。" : status).font(.caption).lineLimit(2) }
        }.frame(height: 38)
    }
    private func destination(_ item: StickerSceneModel.Item) -> DeskPlacement {
        item.target
    }
    private func place(_ id: Int,x: Double,y: Double) {
        guard let item = items.first(where: { $0.id == id }) else { return }
        if free && (0...1).contains(x) && (0...1).contains(y) {
            commit(.init(id: id,x: min(0.92,max(0.08,x)),y: min(0.91,max(0.08,y))))
        } else {
            let target = destination(item)
            if DeskRules.near(x: x,y: y,targetX: target.x,targetY: target.y) { commit(target) }
            else { status = "点选物品，再点亮起的位置也可以。" }
        }
    }
    private func commit(_ p: DeskPlacement) {
        guard scene.valid(p) else { return }
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { placements.removeAll { $0.id == p.id }; placements.append(p); selected = nil }
        UISelectionFeedbackGenerator().selectionChanged(); save()
    }
    private func save() {
        guard ready else { return }
        do { try JSONEncoder().encode(placements).write(to: file,options: .atomic); status = "已自动保存。" }
        catch { status = "保存失败，请稍后再试。" }
    }
    private func load() {
        guard !ready else { return }
        do {
            if FileManager.default.fileExists(atPath: file.path) { placements = try scene.restoring(Data(contentsOf:file)) }
            ready = true
        } catch { status = "布置无法读取，原文件保留，暂不覆盖。" }
    }
}
