import Foundation
import CoreGraphics

/// A scene owns its item IDs, artwork and persistence namespace.
struct DecorScene: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let background: String
    let saveName: String
    let items: [StickerSceneModel.Item]
    var trayRows: Int { (items.count + 5) / 6 }

    func valid(_ p: DeskPlacement) -> Bool {
        items.indices.contains(p.id) && p.x.isFinite && p.y.isFinite &&
        (0.04...0.96).contains(p.x) && (0.04...0.96).contains(p.y)
    }
    func restoring(_ data: Data) throws -> [DeskPlacement] {
        if id == "seaside" { return try StickerSceneModel.restoring(data) }
        let values = try JSONDecoder().decode([DeskPlacement].self,from:data)
        guard values.allSatisfy(valid), Set(values.map(\.id)).count == values.count else {
            throw CocoaError(.coderInvalidValue)
        }
        // Migrate only exact former snap targets; preserve free arrangements.
        let previous: [(Int,Double,Double,Double,Double)]
        if id == "flower-shop" {
            previous = [
                (7,0.90,0.354,0.16,245.0/253), (8,0.61,0.354,0.20,204.0/239),
                (9,0.62,0.216,0.18,196.0/254), (13,0.86,0.216,0.17,234.0/224),
                (15,0.58,0.692,0.12,234.0/240), (16,0.73,0.692,0.075,280.0/153),
                (17,0.88,0.692,0.10,262.0/193)
            ]
        } else {
            previous = [
                (8,0.29,0.482,0.14,171.0/232), (11,0.70,0.482,0.17,225.0/250),
                (12,0.46,0.214,0.18,244.0/236), (13,0.69,0.353,0.19,211.0/228),
                (14,0.67,0.214,0.22,202.0/228), (15,0.48,0.482,0.18,204.0/237),
                (17,0.265,0.214,0.17,250.0/238),
                (20,0.29,0.353,0.12,170.0/230), (21,0.46,0.353,0.12,170.0/230)
            ]
        }
        return values.map { p in
            let oldSnap=previous.contains { itemID,x,bottom,width,ratio in
                p.id == itemID && abs(p.x-x)<0.00001 && abs(p.y-(bottom-width*ratio/2.5))<0.00001
            }
            return oldSnap ? items[p.id].target : p
        }
    }

    static let seaside = DecorScene(id:"seaside",title:"海边书桌",subtitle:"把海风与书香，收进一张小书桌。",
        background:"SeasideBackdropV2",saveName:"mood-harbour-sticker-desk-v2.json",items:StickerSceneModel.items)

    private static func flower(_ id:Int,_ name:String,_ crop:CGRect,_ x:Double,_ bottom:Double,_ width:Double) -> StickerSceneModel.Item {
        let support: [Int:Double] = [7:0.363,8:0.363,9:0.222,15:0.697,16:0.697,17:0.697]
        let feet: [Int:Double] = [7:236.0/245,8:201.0/204,9:188.0/196,15:227.0/234,16:273.0/280,17:255.0/262]
        let y=support[id] ?? bottom
        return .init(id:id,name:name,crop:crop,x:x,bottom:y,width:width,atlasResource:"FlowerShopAtlas",drawDepth:11+y,footFraction:feet[id] ?? 1)
    }
    static let flowerShop = DecorScene(id:"flower-shop",title:"街角花店",subtitle:"整理花束、丝带和工具，照料自己的小花店。",
        background:"FlowerShopBackdrop",saveName:"mood-harbour-flower-shop-v1.json",items:[
            flower(0,"向日葵花桶",.init(x:16,y:38,width:248,height:282),0.20,0.575,0.155),
            flower(1,"绣球花桶",.init(x:281,y:39,width:233,height:281),0.35,0.575,0.15),
            flower(2,"玫瑰花桶",.init(x:529,y:39,width:230,height:281),0.50,0.575,0.15),
            flower(3,"百合花桶",.init(x:769,y:25,width:249,height:295),0.65,0.575,0.15),
            flower(4,"薰衣草花桶",.init(x:1038,y:16,width:230,height:304),0.80,0.575,0.145),
            flower(5,"郁金香花桶",.init(x:1293,y:37,width:235,height:283),0.935,0.575,0.12),
            flower(6,"满天星花瓶",.init(x:15,y:369,width:238,height:271),0.91,0.81,0.14),
            flower(7,"绿植盆栽",.init(x:265,y:377,width:253,height:245),0.90,0.354,0.16),
            flower(8,"花卉图谱",.init(x:518,y:405,width:239,height:204),0.61,0.354,0.20),
            flower(9,"浇水壶",.init(x:766,y:402,width:254,height:196),0.62,0.216,0.18),
            flower(10,"平放的剪刀",.init(x:1034,y:448,width:240,height:112),0.61,0.811,0.15),
            flower(11,"园艺手套",.init(x:1284,y:395,width:242,height:215),0.76,0.832,0.16),
            flower(12,"丝带架",.init(x:8,y:746,width:255,height:206),0.39,0.819,0.20),
            .init(id:13,name:"陶土花盆",crop:.init(x:228,y:160,width:1320,height:616),x:0.86,bottom:0.222,width:0.23,atlasResource:"FlowerPotsAligned",drawDepth:11.222,footFraction:609.0/616),
            flower(14,"包装纸桶",.init(x:528,y:672,width:226,height:302),0.155,0.827,0.16),
            flower(15,"空花桶",.init(x:785,y:725,width:240,height:234),0.58,0.692,0.12),
            flower(16,"玻璃花瓶",.init(x:1075,y:685,width:153,height:280),0.73,0.692,0.075),
            flower(17,"奶油陶瓷花瓶",.init(x:1299,y:706,width:193,height:262),0.88,0.692,0.10)
        ])

    private static func coffee(_ id:Int,_ name:String,_ crop:CGRect,_ x:Double,_ bottom:Double,_ width:Double,_ depth:Double? = nil) -> StickerSceneModel.Item {
        let support: [Int:Double] = [8:0.487,11:0.487,12:0.221,13:0.3585,14:0.221,15:0.487,17:0.221,20:0.3585,21:0.3585]
        let feet: [Int:Double] = [8:164.0/171,11:221.0/225,12:237.0/244,13:204.0/211,14:195.0/202,15:197.0/204,17:227.0/250,20:161.0/170,21:161.0/170]
        let y=support[id] ?? bottom
        return .init(id:id,name:name,crop:crop,x:x,bottom:y,width:width,atlasResource:"CafeAtlas",drawDepth:depth ?? 11+y,footFraction:feet[id] ?? 1)
    }
    static let cafe = DecorScene(id:"cafe",title:"午后咖啡馆",subtitle:"让糕点、杯碟与暖光，各自找到舒服的位置。",
        background:"CafeBackdrop",saveName:"mood-harbour-cafe-v1.json",items:[
            coffee(0,"可颂",.init(x:16,y:108,width:242,height:158),0.55,0.723,0.13,14),
            coffee(1,"巧克力酥",.init(x:278,y:106,width:230,height:163),0.71,0.771,0.12),
            coffee(2,"蓝莓麦芬",.init(x:536,y:70,width:210,height:218),0.73,0.695,0.105),
            coffee(3,"莓果挞",.init(x:780,y:106,width:232,height:170),0.775,0.835,0.115),
            coffee(4,"草莓蛋糕",.init(x:1046,y:64,width:223,height:227),0.29,0.715,0.115,14),
            coffee(5,"巧克力曲奇",.init(x:1302,y:117,width:214,height:144),0.665,0.842,0.08),
            coffee(6,"咖啡杯",.init(x:20,y:431,width:230,height:170),0.10,0.819,0.14,16),
            coffee(7,"咖啡碟",.init(x:262,y:446,width:240,height:145),0.10,0.835,0.17,12),
            coffee(8,"餐盘叠放",.init(x:524,y:432,width:232,height:171),0.29,0.482,0.14),
            coffee(9,"左侧玻璃罩",.init(x:775,y:402,width:243,height:209),0.29,0.725,0.25,20),
            coffee(10,"左侧蛋糕架",.init(x:1034,y:432,width:238,height:179),0.29,0.82,0.27,10),
            coffee(11,"餐巾篮",.init(x:1281,y:391,width:250,height:225),0.70,0.482,0.17),
            coffee(12,"咖啡豆纸袋",.init(x:16,y:710,width:236,height:244),0.46,0.214,0.18),
            coffee(13,"糖浆瓶",.init(x:274,y:728,width:228,height:211),0.69,0.353,0.19),
            coffee(14,"咖啡豆罐",.init(x:528,y:738,width:228,height:202),0.67,0.214,0.22),
            coffee(15,"零食玻璃罐",.init(x:780,y:736,width:237,height:204),0.48,0.482,0.18),
            coffee(16,"今日菜单",.init(x:1045,y:711,width:226,height:245),0.91,0.827,0.14),
            coffee(17,"绿植盆栽",.init(x:1280,y:706,width:238,height:250),0.265,0.214,0.17),
            coffee(18,"右侧蛋糕架",.init(x:1034,y:432,width:238,height:179),0.55,0.82,0.26,10),
            coffee(19,"右侧玻璃罩",.init(x:775,y:402,width:243,height:209),0.55,0.725,0.24,20),
            coffee(20,"架上咖啡杯一",.init(x:20,y:431,width:230,height:170),0.29,0.353,0.12),
            coffee(21,"架上咖啡杯二",.init(x:20,y:431,width:230,height:170),0.46,0.353,0.12),
            .init(id:22,name:"柜台鲜花",crop:.init(x:15,y:369,width:238,height:271),x:0.91,bottom:0.735,width:0.17,atlasResource:"FlowerShopAtlas",drawDepth:11.735)
        ])

    static let all: [DecorScene] = [seaside,flowerShop,cafe]
}
