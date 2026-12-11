import SwiftUI
import UIKit

private struct SailPiece: Identifiable {
    let id: Int
    let name: String
    let points: [CGPoint]
    let color: Color
    var bounds: CGRect { points.reduce(CGRect.null) { $0.union(CGRect(origin: $1, size: CGSize(width: 0.001, height: 0.001))) } }
}
private struct SailShape: Shape {
    let points: [CGPoint]
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.addLines(points.map { CGPoint(x: rect.minX + $0.x * rect.width, y: rect.minY + $0.y * rect.height) }); p.closeSubpath()
        }
    }
}

struct SeaGlassView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var placed: Set<Int> = []
    @State private var selected: Int?
    @State private var moving: CGPoint?
    @State private var grab: CGSize = .zero
    @State private var dragging: Int?
    @State private var message = "先选一片玻璃，对应轮廓会亮起。"
    private let ocean = Color(red: 0.12, green: 0.35, blue: 0.34)
    private let pieces: [SailPiece] = [
        SailPiece(id: 0, name: "高高的青色主帆", points: [.init(x: 0.47,y: 0.12),.init(x: 0.47,y: 0.46),.init(x: 0.23,y: 0.46)], color: .teal),
        SailPiece(id: 1, name: "浅绿下帆", points: [.init(x: 0.22,y: 0.48),.init(x: 0.47,y: 0.48),.init(x: 0.47,y: 0.60),.init(x: 0.13,y: 0.60)], color: Color(red: 0.51,green: 0.72,blue: 0.60)),
        SailPiece(id: 2, name: "蓝色三角帆", points: [.init(x: 0.51,y: 0.24),.init(x: 0.82,y: 0.60),.init(x: 0.51,y: 0.60)], color: Color(red: 0.37,green: 0.62,blue: 0.76)),
        SailPiece(id: 3, name: "琥珀色船身", points: [.init(x: 0.13,y: 0.65),.init(x: 0.85,y: 0.65),.init(x: 0.72,y: 0.79),.init(x: 0.27,y: 0.79)], color: Color(red: 0.76,green: 0.52,blue: 0.32)),
        SailPiece(id: 4, name: "金色小旗", points: [.init(x: 0.51,y: 0.10),.init(x: 0.70,y: 0.15),.init(x: 0.51,y: 0.21)], color: Color(red: 0.85,green: 0.70,blue: 0.38))
    ]
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("一叶风帆").font(.largeTitle.bold())
                Text("五片海玻璃，拼成一艘小帆船。拖到亮起的轮廓附近，或选中玻璃后点一下轮廓。") .foregroundStyle(.secondary)
                Text(message).font(.subheadline).foregroundStyle(ocean).accessibilityAddTraits(.updatesFrequently)
                GeometryReader { geo in
                    let w = geo.size.width
                    ZStack(alignment: .topLeading) {
                        RoundedRectangle(cornerRadius: 24).fill(Color.white)
                        // Mast and sea provide an immediately recognizable scene.
                        Path { p in p.move(to: .init(x: w * 0.49,y: w * 0.10)); p.addLine(to: .init(x: w * 0.49,y: w * 0.65)) }.stroke(ocean.opacity(0.5), lineWidth: 3)
                        Path { p in
                            p.move(to: .init(x: w * 0.12,y: w * 0.86))
                            p.addQuadCurve(to: .init(x: w * 0.88,y: w * 0.86), control: .init(x: w * 0.5,y: w * 0.92))
                        }.stroke(ocean.opacity(0.25),lineWidth: 3)
                        ForEach(pieces) { piece in
                            let b = piece.bounds
                            let destination = CGPoint(x: b.midX * w,y: b.midY * w)
                            let origin = tray(piece.id,w)
                            let local = piece.points.map { CGPoint(x: ($0.x - b.minX) / b.width,y: ($0.y - b.minY) / b.height) }
                            SailShape(points: local)
                                .fill(piece.color.opacity(selected == piece.id ? 0.24 : 0.07))
                                .overlay(SailShape(points: local).stroke(selected == piece.id ? ocean : ocean.opacity(0.22),style: StrokeStyle(lineWidth: selected == piece.id ? 2.5 : 1,dash: [5,3])))
                                .frame(width: b.width * w,height: b.height * w)
                                .contentShape(Rectangle()).position(destination)
                                .onTapGesture { if selected == piece.id { settle(piece) } else { selected = piece.id; message = "已选中\(piece.name)，再点轮廓即可放入。" } }
                                .accessibilityLabel("放置\(piece.name)").accessibilityAddTraits(.isButton)
                                .accessibilityAction { settle(piece) }
                            SailShape(points: local)
                                .fill(LinearGradient(colors: [piece.color.opacity(0.55),piece.color],startPoint: .topLeading,endPoint: .bottomTrailing))
                                .overlay(SailShape(points: local).stroke(.white.opacity(0.85),lineWidth: 2))
                                .shadow(color: ocean.opacity(0.18),radius: 4,y: 3)
                                .frame(width: b.width * w,height: b.height * w)
                                .contentShape(Rectangle())
                                .position(placed.contains(piece.id) ? destination : dragging == piece.id ? moving ?? origin : origin)
                                .zIndex(dragging == piece.id ? 10 : placed.contains(piece.id) ? 1 : 2)
                                .onTapGesture { if !placed.contains(piece.id) { selected = piece.id; message = "已选中\(piece.name)，点亮起的轮廓即可。" } }
                                .highPriorityGesture(DragGesture(minimumDistance: 5,coordinateSpace: .named("glassBoard"))
                                    .onChanged { value in
                                        guard !placed.contains(piece.id) else { return }
                                        if dragging == nil { grab = CGSize(width: value.startLocation.x - origin.x,height: value.startLocation.y - origin.y) }
                                        dragging = piece.id; selected = piece.id
                                        moving = CGPoint(x: value.location.x - grab.width,y: value.location.y - grab.height)
                                    }.onEnded { value in
                                        guard !placed.contains(piece.id) else { return }
                                        let center = CGPoint(x: value.location.x - grab.width,y: value.location.y - grab.height)
                                        let tolerance = max(48, w * 0.16)
                                        if hypot(center.x - destination.x,center.y - destination.y) <= tolerance { settle(piece) }
                                        else { message = "没关系，点一下亮起的轮廓，也能放进去。" }
                                        dragging = nil; moving = nil
                                    })
                                .accessibilityLabel("\(piece.name)，\(placed.contains(piece.id) ? "已完成" : "轻点两下放置")")
                                .accessibilityAddTraits(.isButton).accessibilityAction { settle(piece) }
                        }
                        Text("海 玻 璃 托 盘").font(.caption).foregroundStyle(ocean.opacity(0.6)).position(x: w / 2,y: w * 1.00)
                    }.coordinateSpace(name: "glassBoard")
                }.aspectRatio(1 / 2.15,contentMode: .fit)
                if placed.count == pieces.count { Label("小船已靠岸。谢谢你给自己的这段时间。",systemImage: "checkmark.seal.fill").foregroundStyle(ocean) }
                Button("重新拼一次",systemImage: "arrow.counterclockwise") { placed.removeAll(); selected = nil; dragging = nil; moving = nil; message = "先选一片玻璃，对应轮廓会亮起。" }.buttonStyle(.bordered)
            }.padding(20)
        }.background(Color(red: 0.97,green: 0.96,blue: 0.93)).tint(ocean).navigationTitle("海玻璃拼贴").navigationBarTitleDisplayMode(.inline)
    }
    private func tray(_ id: Int,_ width: CGFloat) -> CGPoint {
        let positions: [CGPoint] = [.init(x: 0.24,y: 1.30),.init(x: 0.72,y: 1.18),.init(x: 0.72,y: 1.53),.init(x: 0.50,y: 1.92),.init(x: 0.24,y: 1.67)]
        return CGPoint(x: positions[id].x * width,y: positions[id].y * width)
    }
    private func settle(_ piece: SailPiece) {
        guard !placed.contains(piece.id) else { return }
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.25)) { placed.insert(piece.id); selected = nil }
        UISelectionFeedbackGenerator().selectionChanged()
        message = placed.count == pieces.count ? "完成了，一艘乘风的小船。" : "\(piece.name)已落位。还有\(pieces.count - placed.count)片，不用着急。"
    }
}
