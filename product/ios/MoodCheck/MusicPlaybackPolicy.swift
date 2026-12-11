import Foundation

struct MusicPlaybackPolicy {
    let enabled: Bool
    let visible: Bool
    let active: Bool
    let interrupted: Bool
    var shouldPlay: Bool { enabled && visible && active && !interrupted }
}

enum SceneMusicTrack: String, CaseIterable {
    case seaside
    case flowerShop = "flower-shop"
    case cafe

    var resource: String {
        switch self {
        case .seaside: "MusicSeaside"
        case .flowerShop: "MusicFlowerShop"
        case .cafe: "MusicCafe"
        }
    }
}
