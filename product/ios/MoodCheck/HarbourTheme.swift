import SwiftUI
import UIKit

enum HarbourTheme {
    static let background=Color(red:242/255.0,green:248/255.0,blue:253/255.0)
    static let ink=Color(red:25/255.0,green:59/255.0,blue:87/255.0)
    // Slightly deeper than the mockup blue so small controls clear 4.5:1 on soft blue.
    static let accent=Color(red:33/255.0,green:111/255.0,blue:168/255.0)
    static let secondary=Color(red:72/255.0,green:97/255.0,blue:120/255.0)
    static let softBlue=Color(red:223/255.0,green:240/255.0,blue:251/255.0)
    static let teal=Color(red:0.27,green:0.66,blue:0.68)
    static let sun=Color(red:1,green:0.83,blue:0.62)
    static let card=Color.white
    static let gradient=LinearGradient(colors:[Color(red:0.84,green:0.94,blue:0.99),.white],startPoint:.topLeading,endPoint:.bottomTrailing)


    /// Configure system chrome before any navigation/tab/search controls are created.
    /// The product currently has one approved light coastal theme.
    @MainActor static func configureSystemAppearance() {
        let navigation = UINavigationBarAppearance()
        navigation.configureWithOpaqueBackground()
        navigation.backgroundColor = UIColor(background)
        navigation.shadowColor = .clear
        navigation.titleTextAttributes = [.foregroundColor: UIColor(ink)]
        navigation.largeTitleTextAttributes = [.foregroundColor: UIColor(ink)]
        let bar = UINavigationBar.appearance()
        bar.standardAppearance = navigation
        bar.scrollEdgeAppearance = navigation
        bar.compactAppearance = navigation
        bar.compactScrollEdgeAppearance = navigation
        bar.tintColor = UIColor(accent)

        let tabs = UITabBarAppearance()
        tabs.configureWithOpaqueBackground()
        tabs.backgroundColor = UIColor(card)
        tabs.shadowColor = UIColor(ink.opacity(0.08))
        for layout in [tabs.stackedLayoutAppearance, tabs.inlineLayoutAppearance, tabs.compactInlineLayoutAppearance] {
            layout.normal.iconColor = UIColor(secondary)
            layout.normal.titleTextAttributes = [.foregroundColor: UIColor(secondary)]
            layout.selected.iconColor = UIColor(accent)
            layout.selected.titleTextAttributes = [.foregroundColor: UIColor(accent)]
        }
        let tabBar = UITabBar.appearance()
        tabBar.standardAppearance = tabs
        tabBar.scrollEdgeAppearance = tabs
        tabBar.tintColor = UIColor(accent)
        tabBar.unselectedItemTintColor = UIColor(secondary)

        let search = UISearchTextField.appearance()
        search.textColor = UIColor(ink)
        search.tintColor = UIColor(accent)
        search.backgroundColor = UIColor(softBlue)
        UISwitch.appearance().onTintColor = UIColor(accent)
    }

    @MainActor static func selection() { UISelectionFeedbackGenerator().selectionChanged() }
    @MainActor static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}

struct HarbourCard<Content:View>: View {
    @ViewBuilder let content: Content
    var body: some View {
        content.padding(20).frame(maxWidth:.infinity,alignment:.leading)
            .background(HarbourTheme.card,in:RoundedRectangle(cornerRadius:24))
            .overlay(RoundedRectangle(cornerRadius:24).stroke(HarbourTheme.accent.opacity(0.07)))
            .shadow(color:HarbourTheme.ink.opacity(0.035),radius:12,x:0,y:5)
    }
}

struct HarbourButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration:Configuration)->some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.88 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.975 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration:0.15),value:configuration.isPressed)
    }
}

struct HarbourPrimaryButton: View {
    let title: String
    var icon: String = "arrow.right"
    var disabled = false
    let action: ()->Void
    var body: some View {
        Button(action:action) {
            HStack(spacing:9) { Text(title); Image(systemName:icon) }
                .font(.headline).foregroundStyle(.white).frame(maxWidth:.infinity,minHeight:52)
                .background(disabled ? HarbourTheme.secondary.opacity(0.35) : HarbourTheme.accent,in:RoundedRectangle(cornerRadius:18))
        }.buttonStyle(HarbourButtonStyle()).disabled(disabled)
    }
}

struct HarbourBrand: View {
    var compact = false
    var body: some View {
        HStack(spacing:10) {
            HarbourLogoView()
                .frame(width:compact ? 42 : 54)
                .accessibilityHidden(true)
            VStack(alignment:.leading,spacing:2) {
                Text("Mood Harbour").font(.system(compact ? .headline : .title3,design:.rounded,weight:.semibold))
                if !compact { Text("给心情，一个靠岸的地方").font(.caption).foregroundStyle(HarbourTheme.secondary) }
            }
        }.foregroundStyle(HarbourTheme.ink)
    }
}

struct HarbourWave: Shape {
    var rise: CGFloat = 0
    func path(in rect:CGRect)->Path {
        var p=Path()
        p.move(to:.init(x:0,y:rect.height*0.45+rise))
        p.addCurve(to:.init(x:rect.width,y:rect.height*0.38+rise),control1:.init(x:rect.width*0.38,y:rect.height*0.04),control2:.init(x:rect.width*0.57,y:rect.height*0.83))
        p.addLine(to:.init(x:rect.width,y:rect.height));p.addLine(to:.init(x:0,y:rect.height));p.closeSubpath()
        return p
    }
}


extension View {
    /// Keep SwiftUI-managed toolbars in the same scheme as our opaque light surfaces.
    func harbourNavigationStyle() -> some View {
        self.toolbarColorScheme(.light, for: .navigationBar)
            .toolbarBackground(HarbourTheme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
    }
}
