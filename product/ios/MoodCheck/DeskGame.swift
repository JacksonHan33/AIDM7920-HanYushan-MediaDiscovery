import Foundation
import CoreGraphics

enum DeskComposition {
    struct Recipe {
        let x: Double
        let bottom: Double
        let width: Double
        let crop: CGRect
        var height: Double { width * crop.height / crop.width }
    }
    // Bounds are the visible sticker silhouettes within each 384x341 atlas cell.
    // Bottom anchors correspond to illustrated shelf surfaces / tabletop, not centers.
    static let recipes: [Recipe] = [
        .init(x: 0.56,bottom: 0.196,width: 0.18,crop: .init(x: 75,y: 29,width: 231,height: 302)),
        .init(x: 0.43,bottom: 0.675,width: 0.19,crop: .init(x: 41,y: 45,width: 287,height: 281)),
        .init(x: 0.76,bottom: 0.196,width: 0.22,crop: .init(x: 50,y: 27,width: 250,height: 308)),
        .init(x: 0.77,bottom: 0.80,width: 0.20,crop: .init(x: 28,y: 88,width: 296,height: 219)),
        .init(x: 0.17,bottom: 0.72,width: 0.26,crop: .init(x: 72,y: 11,width: 263,height: 319)),
        .init(x: 0.39,bottom: 0.81,width: 0.30,crop: .init(x: 14,y: 52,width: 354,height: 249)),
        .init(x: 0.56,bottom: 0.365,width: 0.20,crop: .init(x: 32,y: 52,width: 297,height: 246)),
        .init(x: 0.78,bottom: 0.71,width: 0.25,crop: .init(x: 3,y: 91,width: 347,height: 157)),
        .init(x: 0.92,bottom: 0.365,width: 0.11,crop: .init(x: 91,y: 45,width: 205,height: 257)),
        .init(x: 0.76,bottom: 0.365,width: 0.20,crop: .init(x: 13,y: 64,width: 337,height: 212)),
        .init(x: 0.61,bottom: 0.795,width: 0.14,crop: .init(x: 27,y: 61,width: 317,height: 199)),
        .init(x: 0.91,bottom: 0.196,width: 0.14,crop: .init(x: 51,y: 18,width: 255,height: 291))
    ]
    static func destination(_ id: Int) -> DeskPlacement {
        let r = recipes[id]
        return .init(id: id,x: r.x,y: r.bottom - r.height / 3)
    }
}

struct DeskLayout {
    let width: Double
    let height: Double
    var aspect: Double = 1.5
    var trayRows: Int = 2
    var trayHeight: Double { min(trayRows >= 3 ? Double(trayRows) * 54 : 144, height * (trayRows >= 3 ? 0.34 : 0.27)) }
    var boardHeight: Double { min(width * aspect, max(1, height - trayHeight - 12)) }
    var boardWidth: Double { boardHeight / aspect }
    var boardX: Double { (width - boardWidth) / 2 }
    var cellHeight: Double { trayHeight / Double(trayRows) }
    func trayCenter(_ id: Int) -> (x: Double,y: Double) {
        (width * (Double(id % 6) + 0.5) / 6,boardHeight + 12 + cellHeight * (Double(id / 6) + 0.5))
    }
    func normalized(x: Double,y: Double) -> (x: Double,y: Double) {
        ((x - boardX) / boardWidth,y / boardHeight)
    }
}

struct DeskPlacement: Codable, Equatable {
    var id: Int
    var x: Double
    var y: Double
}

enum DeskRules {
    static let count = 12
    static func valid(_ p: DeskPlacement) -> Bool {
        (0..<count).contains(p.id) && p.x.isFinite && p.y.isFinite && (0.08...0.92).contains(p.x) && (0.08...0.91).contains(p.y)
    }
    static func load(_ data: Data) throws -> [DeskPlacement] {
        let values = try JSONDecoder().decode([DeskPlacement].self, from: data)
        guard values.allSatisfy(valid), Set(values.map(\.id)).count == values.count else { throw CocoaError(.coderInvalidValue) }
        return values
    }
    static func near(x: Double, y: Double, targetX: Double, targetY: Double) -> Bool {
        hypot(x - targetX, (y - targetY) * 1.5) <= 0.19
    }
}
