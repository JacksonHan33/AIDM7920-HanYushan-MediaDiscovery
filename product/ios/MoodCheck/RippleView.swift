import SwiftUI

private struct HarbourRipple: Identifiable {
    let id = UUID()
    let point: CGPoint
    let born: Date
}

struct RippleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var ripples: [HarbourRipple] = []
    @State private var paused = false
    private let ocean = Color(red: 0.12, green: 0.35, blue: 0.34)
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Label("A MOMENT BY THE WATER", systemImage: "water.waves")
                    .font(.caption.weight(.semibold)).tracking(1).foregroundStyle(ocean)
                Text("让思绪，慢慢散开。")
                    .font(.system(.title, design: .rounded, weight: .semibold))
                Text("轻点水面，看涟漪慢慢消散。没有分数，也不用赶时间。")
                    .foregroundStyle(.secondary)
                TimelineView(.animation(minimumInterval: 1.0 / 30, paused: paused || scenePhase != .active || reduceMotion)) { context in
                    Canvas { drawing, size in
                        for ripple in ripples {
                            let age = max(0, context.date.timeIntervalSince(ripple.born))
                            guard reduceMotion || age < 3 else { continue }
                            let progress = reduceMotion ? 0.3 : age / 3
                            for ring in 0..<3 {
                                let radius = 12 + progress * 95 + Double(ring) * 16
                                let center = CGPoint(x: ripple.point.x * size.width, y: ripple.point.y * size.height)
                                let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
                                drawing.stroke(Path(ellipseIn: rect), with: .color(ocean.opacity((1 - progress) * (0.55 - Double(ring) * 0.12))), lineWidth: 2)
                            }
                        }
                    }.background(LinearGradient(colors: [Color(red: 0.80, green: 0.89, blue: 0.85), Color(red: 0.93, green: 0.95, blue: 0.89)], startPoint: .topLeading, endPoint: .bottomTrailing))
                }
                .frame(height: 340).clipShape(RoundedRectangle(cornerRadius: 28))
                .overlay {
                    GeometryReader { geometry in
                        Color.clear.contentShape(Rectangle())
                            .onTapGesture { location in
                                guard !paused else { return }
                                addRipple(x: location.x / max(1, geometry.size.width), y: location.y / max(1, geometry.size.height))
                            }
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("港湾水面")
                .accessibilityHint("轻点两下，在水面中央生成涟漪")
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { if !paused { addRipple(x: 0.5, y: 0.5) } }
                HStack {
                    Button(paused ? "继续" : "暂停", systemImage: paused ? "play" : "pause") { paused.toggle(); ripples.removeAll() }
                        .buttonStyle(.bordered)
                    Spacer()
                    Button("结束并清空", systemImage: "arrow.counterclockwise") { paused = true; ripples.removeAll() }
                        .buttonStyle(.bordered)
                }
                if paused { Text("已暂停，准备好后可以继续。").font(.footnote).foregroundStyle(.secondary) }
                if reduceMotion { Text("已跟随系统“减少动态效果”设置，使用静态涟漪。").font(.caption).foregroundStyle(.secondary) }
                Text("一次轻量互动，你可以随时离开。是否感觉放松，由你自己判断。")
                    .font(.footnote).foregroundStyle(.secondary)
            }.padding(22)
        }.background(Color(red: 0.97, green: 0.96, blue: 0.93))
            .navigationTitle("港湾涟漪").tint(ocean)
            .onChange(of: scenePhase) { _, value in if value != .active { paused = true; ripples.removeAll() } }
            .onDisappear { paused = true; ripples.removeAll() }
    }
    private func addRipple(x: Double, y: Double) {
        let now = Date()
        ripples.removeAll { now.timeIntervalSince($0.born) > 3 }
        if reduceMotion { ripples.removeAll() }
        if ripples.count >= 16 { ripples.removeFirst() }
        ripples.append(HarbourRipple(point: CGPoint(x: x, y: y), born: now))
    }
}
