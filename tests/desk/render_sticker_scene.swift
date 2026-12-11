import AppKit
import ImageIO
let root=URL(fileURLWithPath:CommandLine.arguments[1])
let scene=DecorScene.all.first { $0.id == (CommandLine.arguments.count > 3 ? CommandLine.arguments[3] : "seaside") } ?? .seaside
func cg(_ name:String)->CGImage { CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(root.appendingPathComponent(name) as CFURL,nil)!,0,nil)! }
let w=800.0,h=1000.0
let canvas=NSImage(size:.init(width:w,height:h))
canvas.lockFocus()
NSImage(cgImage:cg(scene.background+".png"),size:.zero).draw(in:.init(x:0,y:0,width:w,height:h))
func draw(_ image:CGImage,x:Double,bottom:Double,width:Double) {
    let height=width*Double(image.height)/Double(image.width)
    NSImage(cgImage:image,size:.zero).draw(in:.init(x:(x-width/2)*w,y:(1-bottom)*h,width:width*w,height:height*w))
}
if !CommandLine.arguments.contains("empty") {
    let atlas=cg("SeasideAtlasV2.png")
    let old=cg("DeskStickers.png")
    for item in scene.items.sorted(by: { $0.depth < $1.depth }) {
        let image: CGImage
        if let resource=item.atlasResource {
            image=cg(resource+".png").cropping(to:item.crop)!
        } else if item.writingArt {
            image=cg("SeasideWritingItems.png").cropping(to:item.crop)!
        } else if let id=item.legacyIndex {
            let r=DeskComposition.recipes[id].crop
            image=old.cropping(to:.init(x:Double(id%4)*384+r.minX,y:Double(id/4)*341+r.minY,width:r.width,height:r.height))!
        } else if item.isShellCase {
            image=cg("SeasideShellCaseV2.png").cropping(to:item.crop)!
        } else if item.correctedArt {
            image=cg("SeasideDeskCorrections.png").cropping(to:item.crop)!
        } else { image=atlas.cropping(to:item.crop)! }
        draw(image,x:item.x,bottom:item.imageBottom,width:item.width)
    }
}
let bitmap=NSBitmapImageRep(focusedViewRect:.init(x:0,y:0,width:w,height:h))!
canvas.unlockFocus()
try bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:CommandLine.arguments[2]))
print("Rendered sticker-scene composition using production models")
