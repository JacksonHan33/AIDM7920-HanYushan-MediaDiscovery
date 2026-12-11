import SwiftUI

/// Mounted once by the app root. The home view remains alive beneath the overlay.
struct HarbourLaunchRoot: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var showingLaunch = true

    var body: some View {
        ZStack {
            ContentView()
                .allowsHitTesting(!showingLaunch)
                .accessibilityHidden(showingLaunch)
            if showingLaunch {
                HarbourLaunchView(onFinish: finish)
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        // An interrupted introduction never blocks the return to the app.
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { showingLaunch = false }
        }
    }

    private func finish() {
        guard showingLaunch else { return }
        withAnimation(.easeOut(duration: reduceMotion ? 0.15 : 0.38)) {
            showingLaunch = false
        }
    }
}

struct HarbourLaunchView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @State private var revealed = false
    @AccessibilityFocusState private var brandFocused: Bool
    let onFinish: () -> Void
    private let letters = Array("Mood Harbour")

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(colors:[Color(red:0.91,green:0.97,blue:1),HarbourTheme.background,.white],startPoint:.topLeading,endPoint:.bottomTrailing)
                    .ignoresSafeArea()
                VStack(spacing: 0) {
                    Spacer()
                    VStack(spacing:28) {
                        HarbourLogoView(sunRise: revealed || reduceMotion ? 1 : 0)
                            .frame(width:min(236, geometry.size.width * 0.6))
                            .shadow(color:HarbourTheme.accent.opacity(0.08),radius:20,y:10)
                            .animation(reduceMotion ? nil : .timingCurve(0.22,0.75,0.25,1,duration:1.15),value:revealed)
                        HStack(spacing:0) {
                            ForEach(letters.indices,id:\.self) { index in
                                Text(String(letters[index]))
                                    .opacity(revealed ? 1 : 0)
                                    .offset(y:revealed || reduceMotion ? 0 : 9)
                                    .blur(radius:revealed || reduceMotion ? 0 : 2)
                                    .animation(.easeOut(duration:reduceMotion ? 0.15 : 0.4)
                                        .delay(reduceMotion ? 0 : 0.35 + Double(index) * 0.055),value:revealed)
                            }
                        }
                        .font(.system(size: min(32,geometry.size.width * 0.079),weight:.semibold,design:.rounded))
                        .foregroundStyle(HarbourTheme.ink)
                        .fixedSize()
                        .accessibilityHidden(true)
                        Text("给心情，一个靠岸的地方")
                            .font(.subheadline).tracking(2)
                            .foregroundStyle(HarbourTheme.secondary)
                            .opacity(revealed ? 1 : 0)
                            .animation(.easeOut(duration:0.4).delay(reduceMotion ? 0 : 1.1),value:revealed)
                    }
                    .accessibilityElement(children:.ignore)
                    .accessibilityLabel("Mood Harbour，给心情，一个靠岸的地方")
                    .accessibilityFocused($brandFocused)
                    Spacer()
                    Button(action:onFinish) {
                        Text("轻触进入").font(.footnote)
                            .foregroundStyle(HarbourTheme.ink.opacity(0.8))
                            .frame(minWidth:100,minHeight:44)
                    }
                    .buttonStyle(HarbourButtonStyle())
                    .padding(.bottom,12)
                }
                .padding(.horizontal,20)
            }
        }
        .task(id:voiceOver) {
            revealed = true
            if voiceOver {
                brandFocused = true
                return // Give speech and the entry button as much time as needed.
            }
            do {
                try await Task.sleep(for:.seconds(reduceMotion ? 0.6 : 2.25))
                try Task.checkCancellation()
                onFinish()
            } catch { /* Skip/disappearance cancels the pending finish. */ }
        }
    }
}
