import AppKit
import ImageIO

let root=URL(fileURLWithPath:CommandLine.arguments[1])
// Shelf-plane bands measured on the EMPTY 1402px-high backdrops. Actual opaque
// vessel/foot pixels are read from the source PNGs, independently of model anchors.
let checks: [(DecorScene,Int,Double,Double,Double,Double)] = [
    (.flowerShop,9,0.36,0.73,306,317),
    (.flowerShop,13,0.0,0.39,306,317),
    (.flowerShop,13,0.42,0.66,306,317),
    (.flowerShop,13,0.70,1.0,306,317),
    (.flowerShop,7,0.40,0.73,505,516),
    (.flowerShop,8,0.0,1.0,505,516),
    (.flowerShop,15,0.2,0.8,972,985),
    (.flowerShop,16,0.2,0.8,972,985),
    (.flowerShop,17,0.2,0.8,972,985),
    (.cafe,17,0.42,0.80,304,318),
    (.cafe,12,0.0,1.0,304,318),
    (.cafe,14,0.0,1.0,304,318),
    (.cafe,13,0.0,1.0,498,511),
    (.cafe,20,0.2,0.7,498,511),
    (.cafe,21,0.2,0.7,498,511),
    (.cafe,8,0.2,0.8,679,691),
    (.cafe,11,0.2,0.8,679,691),
    (.cafe,15,0.0,1.0,679,691)
]
for (scene,id,left,right,planeMin,planeMax) in checks {
    let item=scene.items[id]
    let url=root.appendingPathComponent(item.atlasResource!+".png")
    let source=CGImageSourceCreateWithURL(url as CFURL,nil)!
    let image=CGImageSourceCreateImageAtIndex(source,0,nil)!.cropping(to:item.crop)!
    let bitmap=NSBitmapImageRep(cgImage:image)
    var foot: Int?
    for row in stride(from:image.height-1,through:0,by:-1) {
        let count=(Int(Double(image.width)*left)..<Int(Double(image.width)*right)).filter {
            (bitmap.colorAt(x:$0,y:row)?.alphaComponent ?? 0) >= 0.88
        }.count
        if count >= 5 { foot=row+1; break }
    }
    guard let foot else { fatalError("Cannot measure vessel/foot: \(item.name)") }
    let renderedHeight=item.height/1.25
    let top=item.target.y-renderedHeight/2
    let actualFoot=(top+renderedHeight*Double(foot)/Double(image.height))*1402
    precondition((planeMin...planeMax).contains(actualFoot),
                 "\(scene.title) \(item.name) floats/sinks: visible foot=\(actualFoot), shelf=\(planeMin)...\(planeMax)")
}
print("PASS: 18 visible vessel/foot checks contact measured shelf planes, including all three terracotta pots and plant pots rather than hanging leaves")
