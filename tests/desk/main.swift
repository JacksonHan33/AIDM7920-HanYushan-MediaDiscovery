import Foundation
func check(_ value: Bool) { precondition(value) }
let saved = [DeskPlacement(id: 0,x: 0.5,y: 0.3), DeskPlacement(id: 11,x: 0.8,y: 0.7)]
let roundTrip = try DeskRules.load(JSONEncoder().encode(saved))
check(roundTrip == saved)
check(!DeskRules.valid(DeskPlacement(id: 12,x: 0.5,y: 0.3)))
check(!DeskRules.valid(DeskPlacement(id: 1,x: .nan,y: 0.3)))
check(DeskRules.near(x: 0.55,y: 0.32,targetX: 0.5,targetY: 0.3))
check(!DeskRules.near(x: 0.9,y: 0.8,targetX: 0.5,targetY: 0.3))
do { _ = try DeskRules.load(JSONEncoder().encode([saved[0], saved[0]])); fatalError("duplicate accepted") } catch {}
print("PASS: desk save/restore, invalid positions, unique IDs, snap distance")
for size in [(320.0,560.0),(393.0,650.0),(430.0,740.0)] {
    let layout = DeskLayout(width: size.0,height: size.1)
    check(layout.boardHeight + layout.trayHeight + 12 <= size.1)
    check(layout.boardWidth <= size.0)
    for id in 0..<12 {
        let point = layout.trayCenter(id)
        check(point.y >= layout.boardHeight && point.y + layout.cellHeight / 2 <= size.1)
        check(point.x >= 0 && point.x <= size.0)
    }
    let normalized = layout.normalized(x: layout.boardX + layout.boardWidth / 2,y: layout.boardHeight / 2)
    check(abs(normalized.x - 0.5) < 0.001 && abs(normalized.y - 0.5) < 0.001)
}
print("PASS: scene and 12 tray items fit one viewport; drag coordinates round trip")
for id in 0..<12 {
    let r = DeskComposition.recipes[id]
    let p = DeskComposition.destination(id)
    check(abs(p.y + r.height / 3 - r.bottom) < 0.00001)
    check(p.x - r.width / 2 >= 0 && p.x + r.width / 2 <= 1)
    if [0,2,11].contains(id) { check(abs(r.bottom - 0.196) < 0.001) }
    if [6,8,9].contains(id) { check(abs(r.bottom - 0.365) < 0.001) }
    if [1,3,4,5,7,10].contains(id) { check(r.bottom <= 0.81) }
}
check(DeskComposition.recipes[10].width < DeskComposition.recipes[5].width / 2)
print("PASS: visible object bottoms align with shelves/table; pen scale is proportional")
