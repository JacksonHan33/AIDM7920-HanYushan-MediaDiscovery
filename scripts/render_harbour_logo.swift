import AppKit

// Compile with HarbourLogoGeometry.swift; no generated-board pixels are cropped.
func renderLogo(to path:String, dimension:Int, icon:Bool) throws {
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let context = CGContext(data:nil,width:dimension,height:dimension,bitsPerComponent:8,bytesPerRow:dimension*4,space:colorSpace,bitmapInfo:CGImageAlphaInfo.noneSkipLast.rawValue)!
    context.translateBy(x:0,y:CGFloat(dimension))
    context.scaleBy(x:1,y:-1)
    let side = CGFloat(dimension)
    let background = CGGradient(colorsSpace:colorSpace,colors:[CGColor(red:0.88,green:0.96,blue:1,alpha:1),CGColor(red:0.96,green:0.985,blue:1,alpha:1)] as CFArray,locations:[0,1])!
    context.drawLinearGradient(background,start:.zero,end:CGPoint(x:side,y:side),options:[])
    let width=side*(icon ? 0.78 : 0.84)
    let height=width*320/612
    let bounds=CGRect(x:(side-width)/2,y:(side-height)/2,width:width,height:height)
    func fill(_ path:CGPath,_ top:CGColor,_ bottom:CGColor) {
        context.saveGState()
        context.addPath(HarbourLogoGeometry.fitted(path,in:bounds))
        context.clip()
        let gradient=CGGradient(colorsSpace:colorSpace,colors:[top,bottom] as CFArray,locations:[0,1])!
        context.drawLinearGradient(gradient,start:CGPoint(x:bounds.minX,y:bounds.minY),end:CGPoint(x:bounds.maxX,y:bounds.maxY),options:[.drawsBeforeStartLocation,.drawsAfterEndLocation])
        context.restoreGState()
    }
    fill(HarbourLogoGeometry.sun(),CGColor(red:1,green:0.82,blue:0.56,alpha:1),CGColor(red:1,green:0.75,blue:0.43,alpha:1))
    fill(HarbourLogoGeometry.leftBank,CGColor(red:0.23,green:0.64,blue:0.80,alpha:1),CGColor(red:0.16,green:0.55,blue:0.73,alpha:1))
    fill(HarbourLogoGeometry.rightBank,CGColor(red:0.60,green:0.85,blue:0.94,alpha:1),CGColor(red:0.43,green:0.75,blue:0.88,alpha:1))
    let image=context.makeImage()!
    let bitmap=NSBitmapImageRep(cgImage:image)
    try bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:path))
    print("Exported \(dimension)×\(dimension): \(path)")
}

@main struct LogoExport {
    static func main() throws {
        let root=CommandLine.arguments[1]
        try renderLogo(to:root+"/product/ios/MoodCheck/Assets.xcassets/AppIcon.appiconset/AppIcon.png",dimension:1024,icon:true)
        try renderLogo(to:root+"/product/ios/MoodCheck/Assets.xcassets/HarbourMark.imageset/HarbourMark.png",dimension:512,icon:true)
        try renderLogo(to:root+"/docs/brand/MoodHarbour-bay-logo.png",dimension:1024,icon:true)
    }
}
