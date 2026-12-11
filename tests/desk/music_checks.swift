import Foundation

precondition(MusicPlaybackPolicy(enabled:true,visible:true,active:true,interrupted:false).shouldPlay,
             "Enabled scene music must be eligible while decorating")
for enabled in [false,true] {
    for visible in [false,true] {
        for active in [false,true] {
            for interrupted in [false,true] {
                let policy=MusicPlaybackPolicy(enabled:enabled,visible:visible,active:active,interrupted:interrupted)
                precondition(policy.shouldPlay == (enabled && visible && active && !interrupted),
                             "Music must stop when disabled, hidden, inactive or interrupted")
            }
        }
    }
}
precondition(Set(SceneMusicTrack.allCases.map(\.resource)).count == 3)
precondition(SceneMusicTrack(rawValue:"flower-shop") == .flowerShop)
precondition(SceneMusicTrack(rawValue:"cafe") == .cafe)
precondition(SceneMusicTrack(rawValue:"seaside") == .seaside)
precondition(SceneMusicTrack(rawValue:"unknown") == nil)
print("PASS: all 16 playback lifecycle states and three unique scene music tracks")
