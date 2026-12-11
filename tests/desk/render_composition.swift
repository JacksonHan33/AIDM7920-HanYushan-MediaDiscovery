// Offscreen QA rendering using the same composition recipe and art as the iOS view.
import AppKit
import ImageIO
let root = URL(fileURLWithPath: CommandLine.arguments[1])
func cg(_ filename: String) -> CGImage {
    let src = CGImageSourceCreateWithURL(root.appendingPathComponent(filename) as CFURL,nil)!
    return CGImageSourceCreateImageAtIndex(src,0,nil)!
}
let bg = cg("DeskBackground.png"), atlas = cg("DeskStickers.png")
let w = 768.0, h = 1152.0
let canvas = NSImage(size: NSSize(width: w,height: h))
canvas.lockFocus()
NSImage(cgImage: bg,size: .zero).draw(in: NSRect(x: 0,y: 0,width: w,height: h))
for id in (0..<12).sorted(by: { DeskComposition.recipes[$0].bottom < DeskComposition.recipes[$1].bottom }) {
    let r = DeskComposition.recipes[id]
    let crop = CGRect(x: Double(id % 4) * 384 + r.crop.minX,y: Double(id / 4) * 341 + r.crop.minY,width: r.crop.width,height: r.crop.height)
    let sprite = atlas.cropping(to: crop)!
    let frame = NSRect(x: (r.x-r.width/2)*w,y: (1-r.bottom)*h,width: r.width*w,height: r.height*w)
    NSImage(cgImage: sprite,size: .zero).draw(in: frame)
}
let bitmap = NSBitmapImageRep(focusedViewRect: NSRect(x: 0,y: 0,width: w,height: h))!
canvas.unlockFocus()
try bitmap.representation(using: .png,properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[2]))
print("Rendered actual composition recipe for visual inspection")
