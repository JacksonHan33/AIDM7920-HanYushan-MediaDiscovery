import Foundation
import ImageIO

for path in CommandLine.arguments.dropFirst() {
    guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
        fatalError("Background image decode failed: \(path)")
    }
    precondition(image.width == 1024 && image.height == 1536)
    print("PASS: ImageIO decoded background 1024 x 1536 (\(URL(fileURLWithPath: path).lastPathComponent))")
}
