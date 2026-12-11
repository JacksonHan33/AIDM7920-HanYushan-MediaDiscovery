import Foundation
let scenes=DecorScene.all
precondition(scenes.count == 3 && Set(scenes.map(\.id)).count == 3)
precondition(Set(scenes.map(\.saveName)).count == 3,"Each scene must have an independent save file")
precondition(DecorScene.seaside.saveName == "mood-harbour-sticker-desk-v2.json","Preserve seaside saved progress")
precondition(DecorScene.flowerShop.items.count == 18 && DecorScene.cafe.items.count == 23)
for scene in scenes {
    precondition(scene.items.map(\.id) == Array(0..<scene.items.count))
    let targets=scene.items.map(\.target)
    precondition(targets.allSatisfy(scene.valid))
    let full=try scene.restoring(JSONEncoder().encode(targets))
    precondition(full == targets,"Completed scene must survive relaunch")
    let empty=try scene.restoring(Data("[]".utf8))
    precondition(empty.isEmpty,"Reset must leave no loose objects placed")
    for invalid in [[targets[0],targets[0]],[DeskPlacement(id:99,x:0.5,y:0.5)],[DeskPlacement(id:0,x:1.1,y:0.5)]] {
        do { _=try scene.restoring(JSONEncoder().encode(invalid)); fatalError("Invalid scene save accepted") }
        catch { }
    }
    for item in scene.items {
        precondition(item.x-item.width/2 >= 0 && item.x+item.width/2 <= 1,"Sticker outside horizontal board bounds")
        precondition(item.imageBottom-item.height/1.25 >= 0 && item.imageBottom <= 1,"Sticker outside vertical board bounds")
    }
    for size in [(320.0,560.0),(393.0,650.0),(430.0,740.0)] {
        let layout=DeskLayout(width:size.0,height:size.1,aspect:1.25,trayRows:scene.trayRows)
        for item in scene.items {
            let tray=layout.trayCenter(item.id)
            precondition(tray.y+layout.cellHeight/2 <= size.1+0.001)
            let target=item.target
            let p=layout.normalized(x:layout.boardX+target.x*layout.boardWidth,y:target.y*layout.boardHeight)
            precondition(abs(p.x-target.x)<0.001 && abs(p.y-target.y)<0.001)
        }
    }
}
let flowers=DecorScene.flowerShop.items
precondition((0...5).allSatisfy { abs(flowers[$0].bottom-0.575)<0.0001 },"Flower buckets must rest on the bench")
precondition(flowers[10].height/flowers[10].width < 0.5,"Scissors lie flat")
let cafe=DecorScene.cafe.items
// Saves from the previous layout must adopt corrected shelf contacts. Free
// arrangements are not globally snapped or reset by this migration.
let oldShelves: [(DecorScene,[(Int,Double,Double,Double,Double)])] = [
    (.flowerShop,[(7,0.90,0.354,0.16,245.0/253),(8,0.61,0.354,0.20,204.0/239),
                  (9,0.62,0.216,0.18,196.0/254),(13,0.86,0.216,0.17,234.0/224),
                  (15,0.58,0.692,0.12,234.0/240),(16,0.73,0.692,0.075,280.0/153),
                  (17,0.88,0.692,0.10,262.0/193)]),
    (.cafe,[(8,0.29,0.482,0.14,171.0/232),(11,0.70,0.482,0.17,225.0/250),
            (12,0.46,0.214,0.18,244.0/236),(13,0.69,0.353,0.19,211.0/228),
            (14,0.67,0.214,0.22,202.0/228),(15,0.48,0.482,0.18,204.0/237),
            (17,0.265,0.214,0.17,250.0/238),(20,0.29,0.353,0.12,170.0/230),
            (21,0.46,0.353,0.12,170.0/230)])
]
for (scene,old) in oldShelves {
    let before=old.map { id,x,bottom,width,ratio in DeskPlacement(id:id,x:x,y:bottom-width*ratio/2.5) }
    let after=try scene.restoring(JSONEncoder().encode(before))
    precondition(after == old.map { scene.items[$0.0].target },"Previous floating shelf targets must migrate")
    let free=[DeskPlacement(id:7,x:0.50,y:0.80)]
    let stillFree=try scene.restoring(JSONEncoder().encode(free))
    precondition(stillFree == free,"Free arrangements must not move")
}
precondition(cafe[9].depth > cafe[4].depth && cafe[19].depth > cafe[0].depth,"Glass covers render over their contents")
precondition(cafe[6].depth > cafe[7].depth,"Cup in front of saucer")
for (food,stand,cover) in [(4,10,9),(0,18,19)] {
    precondition(abs(cafe[food].x-cafe[stand].x)<0.001 && abs(cafe[cover].x-cafe[stand].x)<0.001)
    precondition(cafe[food].width < cafe[stand].width && cafe[cover].width <= cafe[stand].width)
    precondition(cafe[food].bottom <= cafe[cover].bottom && cafe[cover].bottom < cafe[stand].bottom)
}
print("PASS: 3 scenes, independent persistence, empty reset, invalid-save rejection, all targets/tray rows, flower bench and café support/depth")
