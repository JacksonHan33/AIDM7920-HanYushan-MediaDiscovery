import SwiftUI

private struct HarbourBankShape: Shape {
    var right = false
    func path(in rect: CGRect) -> Path {
        Path(HarbourLogoGeometry.fitted(right ? HarbourLogoGeometry.rightBank : HarbourLogoGeometry.leftBank, in: rect))
    }
}

private struct HarbourSunShape: Shape {
    var rise: CGFloat
    var animatableData: CGFloat {
        get { rise }
        set { rise = newValue }
    }
    func path(in rect: CGRect) -> Path {
        Path(HarbourLogoGeometry.fitted(HarbourLogoGeometry.sun(rise: rise), in: rect))
    }
}

struct HarbourLogoView: View {
    var sunRise: CGFloat = 1
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                HarbourSunShape(rise: sunRise)
                    .fill(LinearGradient(colors: [Color(red:1,green:0.82,blue:0.56), Color(red:1,green:0.75,blue:0.43)], startPoint:.topLeading,endPoint:.bottomTrailing))
                    .mask(alignment:.top) { Rectangle().frame(height:proxy.size.height * 0.54) }
                HarbourBankShape()
                    .fill(LinearGradient(colors:[Color(red:0.23,green:0.64,blue:0.80),Color(red:0.16,green:0.55,blue:0.73)],startPoint:.topLeading,endPoint:.bottomTrailing))
                HarbourBankShape(right:true)
                    .fill(LinearGradient(colors:[Color(red:0.60,green:0.85,blue:0.94),Color(red:0.43,green:0.75,blue:0.88)],startPoint:.topLeading,endPoint:.bottomTrailing))
            }
        }
        .aspectRatio(612.0 / 320.0, contentMode:.fit)
        .accessibilityHidden(true)
    }
}
