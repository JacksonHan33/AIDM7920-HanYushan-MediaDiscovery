//
//  MoodCheckApp.swift
//  MoodCheck
//
//  Created by 韩雨杉 on 2026/11/18.
//

import SwiftUI

@main
struct MoodCheckApp: App {
    init() { HarbourTheme.configureSystemAppearance() }
    var body: some Scene {
        WindowGroup {
            HarbourLaunchRoot()
                .preferredColorScheme(.light)
                .tint(HarbourTheme.accent)
        }
    }
}
