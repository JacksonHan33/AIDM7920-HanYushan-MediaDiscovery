import CoreGraphics

/// Approved bay silhouette, in a 612 × 320 coordinate space (positive Y down).
/// Shared by the native animated mark and the reproducible app-icon renderer.
enum HarbourLogoGeometry {
    static let size = CGSize(width: 612, height: 320)
    static var leftBank: CGPath {
        let p = CGMutablePath()
        p.move(to: CGPoint(x: 330, y: 173))
        p.addCurve(to: CGPoint(x: 173, y: 54), control1: CGPoint(x: 279, y: 132), control2: CGPoint(x: 239, y: 54))
        p.addCurve(to: CGPoint(x: 0, y: 264), control1: CGPoint(x: 102, y: 54), control2: CGPoint(x: 12, y: 164))
        p.addCurve(to: CGPoint(x: 92, y: 314), control1: CGPoint(x: -6, y: 318), control2: CGPoint(x: 22, y: 324))
        p.addCurve(to: CGPoint(x: 185, y: 287), control1: CGPoint(x: 156, y: 308), control2: CGPoint(x: 204, y: 296))
        p.addCurve(to: CGPoint(x: 171, y: 239), control1: CGPoint(x: 176, y: 274), control2: CGPoint(x: 159, y: 262))
        p.addCurve(to: CGPoint(x: 330, y: 173), control1: CGPoint(x: 192, y: 207), control2: CGPoint(x: 262, y: 183))
        p.closeSubpath()
        return p
    }
    static var rightBank: CGPath {
        let p = CGMutablePath()
        p.move(to: CGPoint(x: 330, y: 173))
        p.addCurve(to: CGPoint(x: 470, y: 67), control1: CGPoint(x: 379, y: 126), control2: CGPoint(x: 420, y: 67))
        p.addCurve(to: CGPoint(x: 611, y: 262), control1: CGPoint(x: 544, y: 67), control2: CGPoint(x: 594, y: 163))
        p.addCurve(to: CGPoint(x: 537, y: 315), control1: CGPoint(x: 617, y: 311), control2: CGPoint(x: 593, y: 325))
        p.addCurve(to: CGPoint(x: 402, y: 280), control1: CGPoint(x: 476, y: 310), control2: CGPoint(x: 394, y: 300))
        p.addCurve(to: CGPoint(x: 438, y: 221), control1: CGPoint(x: 408, y: 263), control2: CGPoint(x: 451, y: 243))
        p.addCurve(to: CGPoint(x: 330, y: 173), control1: CGPoint(x: 425, y: 199), control2: CGPoint(x: 378, y: 178))
        p.closeSubpath()
        return p
    }
    static func sun(rise: CGFloat = 1) -> CGPath {
        let progress = min(1, max(0, rise))
        return CGPath(ellipseIn: CGRect(x: 276, y: (1 - progress) * 166, width: 108, height: 108), transform: nil)
    }
    static func fitted(_ path: CGPath, in rect: CGRect) -> CGPath {
        let scale = min(rect.width / size.width, rect.height / size.height)
        var transform = CGAffineTransform(translationX: rect.midX - size.width * scale / 2,
                                         y: rect.midY - size.height * scale / 2)
            .scaledBy(x: scale, y: scale)
        return path.copy(using: &transform)!
    }
}
