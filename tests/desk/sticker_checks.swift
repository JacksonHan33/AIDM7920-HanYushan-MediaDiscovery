import Foundation
let all=StickerSceneModel.items
precondition(all[20].height/all[20].width < 0.45, "Open journal must lie flat in tabletop perspective")
precondition(all[20].bottom <= 0.91 && all[9].bottom <= 0.93, "Journal and pen must clear the front desk edge")
precondition(all[9].height/all[9].width < 0.25, "Pen must lie along the tabletop")
precondition(all[8].bottom < 0.89, "Envelope must rest on the desk, above its front edge")
precondition(all[7].height/all[7].width < 0.5, "Desk postcard needs a flat perspective")
precondition(all[8].height/all[8].width < 0.4, "Envelope needs a flat perspective")
precondition(all[11].correctedArt, "Lamp must use the right-facing art")
precondition(boundsForBooksOverlap(), "Upper books must touch the lower stack")
func boundsForBooksOverlap()->Bool {
    let lower=all[0], upper=all[3]
    return upper.bottom > lower.bottom-lower.height/1.25 && upper.bottom < lower.bottom
}
let previousEnvelope = DeskPlacement(id:8,x:0.22,y:0.91-0.11*(148.0/209)/2.5)
let migrated = try StickerSceneModel.restoring(JSONEncoder().encode([previousEnvelope]))
precondition(migrated == [all[8].target], "Old snap positions must adopt corrected layout")
let freelyPlaced = DeskPlacement(id:8,x:0.40,y:0.70)
let untouched = try StickerSceneModel.restoring(JSONEncoder().encode([freelyPlaced]))
precondition(untouched == [freelyPlaced], "Preserve free arrangements")
let oldWritingPositions: [DeskPlacement] = [
    .init(id:9,x:0.60,y:0.955-0.09*(217.0/206)/2.5),
    .init(id:20,x:0.42,y:0.94-0.30*(249.0/354)/2.5)
]
let migratedWriting=try StickerSceneModel.restoring(JSONEncoder().encode(oldWritingPositions))
precondition(migratedWriting == [all[9].target,all[20].target], "Old writing positions must migrate")
precondition(all.count==22 && Set(all.map(\.id)).count==22)
precondition(all.allSatisfy { StickerSceneModel.valid($0.target) })
let data=try JSONEncoder().encode(all.map(\.target))
let roundTrip=try StickerSceneModel.restoring(data)
precondition(roundTrip.count==22)
let empty=try StickerSceneModel.restoring(Data("[]".utf8))
precondition(empty.isEmpty)
for id in 12...15 { precondition(all[21].depth < all[id].depth, "Case must be behind its contents") }
for item in all {
    precondition(item.x-item.width/2 >= 0 && item.x+item.width/2 <= 1)
    precondition(item.bottom-item.height/1.25 >= 0 && item.bottom <= 1)
}
// The candle and vase must not sit on the open journal. These were visible
// collisions in the student's full-scene screenshot, not arbitrary spacing.
func bounds(_ id:Int)->CGRect {
    let item=all[id]
    return CGRect(x:item.x-item.width/2,y:item.bottom-item.height/1.25,width:item.width,height:item.height/1.25)
}
// Independent safe interior polygons measured from the empty case art (after
// its 145,80 crop). Test full sticker rectangles, not just their centers.
let caseInteriors: [[CGPoint]] = [
    [.init(x:220,y:125),.init(x:595,y:125),.init(x:565,y:345),.init(x:185,y:345)],
    [.init(x:695,y:125),.init(x:1070,y:125),.init(x:1030,y:345),.init(x:665,y:345)],
    [.init(x:175,y:455),.init(x:550,y:455),.init(x:515,y:690),.init(x:125,y:690)],
    [.init(x:640,y:455),.init(x:1015,y:455),.init(x:980,y:690),.init(x:605,y:690)]
]
let caseBounds=bounds(21)
let oldShellTargets: [DeskPlacement] = [
    .init(id:12,x:0.80,y:0.665-0.06*(213.0/240)/2.5),
    .init(id:13,x:0.92,y:0.665-0.06*(173.0/221)/2.5),
    .init(id:14,x:0.81,y:0.73-0.06*(220.0/229)/2.5),
    .init(id:15,x:0.93,y:0.73-0.06*(221.0/234)/2.5)
]
let migratedShells=try StickerSceneModel.restoring(JSONEncoder().encode(oldShellTargets))
precondition(migratedShells == (12...15).map { all[$0].target }, "Migrate all four former shell targets")
for id in 12...15 {
    let r=bounds(id), polygon=caseInteriors[id-12]
    for point in [CGPoint(x:r.minX,y:r.minY),CGPoint(x:r.maxX,y:r.minY),CGPoint(x:r.maxX,y:r.maxY),CGPoint(x:r.minX,y:r.maxY)] {
        let local=CGPoint(x:(point.x-caseBounds.minX)/caseBounds.width*1225,
                          y:(point.y-caseBounds.minY)/caseBounds.height*865)
        for edge in polygon.indices {
            let a=polygon[edge], b=polygon[(edge+1)%polygon.count]
            let cross=(b.x-a.x)*(local.y-a.y)-(b.y-a.y)*(local.x-a.x)
            precondition(cross >= 0, "\(all[id].name) extends outside its compartment")
        }
    }
}
precondition(!bounds(20).intersects(bounds(17)), "Candle overlaps the writing area")
precondition(!bounds(20).intersects(bounds(19)), "Vase overlaps the open journal")
for size in [(320.0,560.0),(393.0,650.0),(430.0,740.0)] {
    let layout=DeskLayout(width:size.0,height:size.1,aspect:1.25,trayRows:4)
    for id in 0..<22 {
        let p=layout.trayCenter(id)
        precondition(p.y+layout.cellHeight/2<=size.1+0.001)
        let target=all[id].target
        let q=layout.normalized(x:layout.boardX+target.x*layout.boardWidth,y:target.y*layout.boardHeight)
        precondition(abs(q.x-target.x)<0.001 && abs(q.y-target.y)<0.001)
    }
}
print("PASS: 22 movable items, empty reset state, case layering, target bounds, persistence and 4 tray rows fit screen")
print("PASS: all four shell rectangles inside perspective compartments; old shell positions migrate")
