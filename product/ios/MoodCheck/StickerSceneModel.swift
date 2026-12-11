import Foundation
import CoreGraphics

enum StickerSceneModel {
    struct Item: Identifiable {
        let id: Int
        let name: String
        let crop: CGRect
        let x: Double
        let bottom: Double
        let width: Double
        // These sources share the same placement, persistence and reset lifecycle.
        var legacyIndex: Int? = nil
        var isShellCase: Bool = false
        var correctedArt: Bool = false
        var writingArt: Bool = false
        var atlasResource: String? = nil
        var drawDepth: Double? = nil
        // The support point is the vessel/foot, which may differ from the
        // lowest visible pixel (e.g. hanging ivy) or the PNG's transparent edge.
        var footFraction: Double = 1
        var depth: Double {
            if let drawDepth { return drawDepth }
            if isShellCase { return 10 }
            if (12...15).contains(id) { return 12 }
            return 11 + bottom
        }
        var height: Double { width * crop.height / crop.width }
        var imageBottom: Double { bottom + height / 1.25 * (1-footFraction) }
        var target: DeskPlacement { .init(id: id,x: x,y: imageBottom - height / (2 * 1.25)) }
    }
    static let items: [Item] = [
        .init(id: 0,name: "蓝色叠书",crop: .init(x:50,y:164,width:420,height:248),x:0.265,bottom:0.805,width:0.21,correctedArt:true),
        .init(id: 1,name: "绿皮书",crop: .init(x:313,y:71,width:192,height:253),x:0.72,bottom:0.375,width:0.10),
        .init(id: 2,name: "植物笔记本",crop: .init(x:550,y:78,width:193,height:242),x:0.60,bottom:0.375,width:0.10),
        .init(id: 3,name: "暖色叠书",crop: .init(x:565,y:174,width:412,height:238),x:0.265,bottom:0.775,width:0.205,correctedArt:true),
        .init(id: 4,name: "竖排书册",crop: .init(x:1033,y:76,width:222,height:243),x:0.88,bottom:0.375,width:0.18),
        .init(id: 5,name: "灯塔明信片",crop: .init(x:1267,y:93,width:248,height:198),x:0.62,bottom:0.52,width:0.16),
        .init(id: 6,name: "海岸明信片",crop: .init(x:33,y:410,width:232,height:204),x:0.81,bottom:0.52,width:0.16),
        .init(id: 7,name: "桌面明信片",crop: .init(x:565,y:695,width:405,height:165),x:0.90,bottom:0.91,width:0.14,correctedArt:true),
        .init(id: 8,name: "信封",crop: .init(x:42,y:704,width:424,height:146),x:0.205,bottom:0.845,width:0.095,correctedArt:true),
        .init(id: 9,name: "钢笔",crop: .init(x:946,y:526,width:533,height:59),x:0.645,bottom:0.914,width:0.14,writingArt:true),
        .init(id: 10,name: "花纹杯碟",crop: .init(x:1013,y:428,width:237,height:177),x:0.77,bottom:0.88,width:0.20),
        .init(id: 11,name: "黄铜台灯",crop: .init(x:1097,y:60,width:380,height:412),x:0.13,bottom:0.815,width:0.23,correctedArt:true),
        .init(id: 12,name: "扇贝",crop: .init(x:29,y:719,width:240,height:213),x:0.824,bottom:0.663,width:0.043),
        .init(id: 13,name: "海螺",crop: .init(x:294,y:741,width:221,height:173),x:0.919,bottom:0.663,width:0.043),
        .init(id: 14,name: "海星",crop: .init(x:525,y:706,width:229,height:220),x:0.814,bottom:0.719,width:0.043),
        .init(id: 15,name: "珊瑚摆件",crop: .init(x:772,y:710,width:234,height:221),x:0.908,bottom:0.719,width:0.043),
        .init(id: 16,name: "灯塔相框",crop: .init(x:1014,y:692,width:239,height:267),x:0.64,bottom:0.755,width:0.16),
        .init(id: 17,name: "香氛蜡烛",crop: .init(x:1288,y:715,width:208,height:234),x:0.625,bottom:0.85,width:0.09),
        .init(id: 18,name: "帆船模型",crop: .init(x:0,y:0,width:250,height:308),x:0.82,bottom:0.18,width:0.15,legacyIndex:2),
        .init(id: 19,name: "绣球花瓶",crop: .init(x:0,y:0,width:287,height:281),x:0.44,bottom:0.755,width:0.20,legacyIndex:1),
        .init(id: 20,name: "打开的手账",crop: .init(x:46,y:405,width:833,height:305),x:0.405,bottom:0.90,width:0.33,writingArt:true),
        .init(id: 21,name: "贝壳收纳盒",crop: .init(x:145,y:80,width:1225,height:865),x:0.87,bottom:0.75,width:0.25,isShellCase:true)
    ]
    static func valid(_ p: DeskPlacement) -> Bool {
        (0..<items.count).contains(p.id) && p.x.isFinite && p.y.isFinite && (0.04...0.96).contains(p.x) && (0.04...0.96).contains(p.y)
    }
    static func restoring(_ data: Data) throws -> [DeskPlacement] {
        let decoded = try JSONDecoder().decode([DeskPlacement].self,from:data)
        guard decoded.allSatisfy(valid),Set(decoded.map(\.id)).count==decoded.count else { throw CocoaError(.coderInvalidValue) }
        // Update exact former snap positions only. Keep freely arranged positions.
        // Tuple: ID, center X, bottom, width, original image aspect (height/width).
        let previous: [(Int,Double,Double,Double,Double)] = [
            (0,0.26,0.75,0.16,201.0/264), (0,0.29,0.83,0.16,201.0/264),
            (3,0.26,0.69,0.16,196.0/242), (3,0.26,0.675,0.16,196.0/242),
            (3,0.29,0.75,0.16,196.0/242),
            (7,0.92,0.91,0.12,198.0/236), (8,0.22,0.91,0.11,148.0/209),
            (9,0.60,0.955,0.09,217.0/206), (9,0.62,0.95,0.09,217.0/206),
            (11,0.105,0.82,0.18,266.0/219),
            (12,0.80,0.665,0.06,213.0/240), (13,0.92,0.665,0.06,173.0/221),
            (14,0.81,0.73,0.06,220.0/229), (15,0.93,0.73,0.06,221.0/234),
            (16,0.64,0.78,0.16,267.0/239),
            (17,0.58,0.86,0.10,234.0/208), (17,0.61,0.85,0.09,234.0/208),
            (20,0.42,0.94,0.30,249.0/354)
        ]
        return decoded.map { placement in
            let wasSnapped = previous.contains { id,x,bottom,width,ratio in
                placement.id == id && abs(placement.x-x) < 0.00001 &&
                abs(placement.y-(bottom-width*ratio/2.5)) < 0.00001
            }
            return wasSnapped ? items[placement.id].target : placement
        }
    }
}
