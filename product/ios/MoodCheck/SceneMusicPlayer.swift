import AVFoundation
import Combine

@MainActor
final class SceneMusicPlayer: ObservableObject {
    @Published private(set) var errorMessage: String?
    private var player: AVAudioPlayer?
    private var loadedTrack: SceneMusicTrack?
    private var requestedTrack: SceneMusicTrack?
    private var enabled = false
    private var visible = false
    private var active = false
    private var interrupted = false
    private var sessionActive = false

    func update(sceneID: String, enabled: Bool, visible: Bool, active: Bool) {
        requestedTrack=SceneMusicTrack(rawValue:sceneID)
        self.enabled=enabled
        self.visible=visible
        self.active=active
        reconcile()
    }

    func resumeAfterUserAction() {
        interrupted=false
        errorMessage=nil
    }

    func handleInterruption(_ notification: Notification) {
        guard let raw=notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type=AVAudioSession.InterruptionType(rawValue:raw) else { return }
        if type == .began {
            interrupted=true
            stop()
        } else if type == .ended {
            let options=(notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt) ?? 0
            if AVAudioSession.InterruptionOptions(rawValue:options).contains(.shouldResume) {
                interrupted=false
                reconcile()
            }
        }
    }

    private func reconcile() {
        let policy=MusicPlaybackPolicy(enabled:enabled,visible:visible,active:active,interrupted:interrupted)
        guard policy.shouldPlay else { stop(); return }
        guard let track=requestedTrack else { stop(); return }
        if loadedTrack == track, let player, player.isPlaying { return }
        stop()
        do {
            guard let url=Bundle.main.url(forResource:track.resource,withExtension:"wav") else {
                throw NSError(domain:"MoodHarbourMusic",code:1,userInfo:[NSLocalizedDescriptionKey:"音乐文件未能读取，请重新安装最新版本。"])
            }
            let session=AVAudioSession.sharedInstance()
            // Ambient respects silent mode and does not interrupt the user's audio.
            try session.setCategory(.ambient,mode:.default,options:[.mixWithOthers])
            try session.setActive(true)
            sessionActive=true
            let next=try AVAudioPlayer(contentsOf:url)
            next.numberOfLoops = -1
            next.volume=0
            next.prepareToPlay()
            guard next.play() else {
                throw NSError(domain:"MoodHarbourMusic",code:2,userInfo:[NSLocalizedDescriptionKey:"音乐暂时无法播放，可稍后重新开启。"])
            }
            player=next
            loadedTrack=track
            next.setVolume(0.18,fadeDuration:0.7)
            errorMessage=nil
        } catch {
            stop()
            errorMessage=error.localizedDescription
        }
    }

    private func stop() {
        player?.stop()
        player=nil
        loadedTrack=nil
        if sessionActive {
            try? AVAudioSession.sharedInstance().setActive(false,options:[.notifyOthersOnDeactivation])
            sessionActive=false
        }
    }
}
