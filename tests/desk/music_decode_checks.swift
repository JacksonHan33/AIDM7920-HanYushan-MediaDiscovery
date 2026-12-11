import AVFoundation
import Foundation

let root=URL(fileURLWithPath:CommandLine.arguments[1])
for track in SceneMusicTrack.allCases {
    let url=root.appendingPathComponent(track.resource+".wav")
    let file=try AVAudioFile(forReading:url)
    precondition(file.fileFormat.channelCount == 2 && file.fileFormat.sampleRate == 22050)
    let duration=Double(file.length)/file.fileFormat.sampleRate
    precondition((35...55).contains(duration))
    let buffer=AVAudioPCMBuffer(pcmFormat:file.processingFormat,frameCapacity:4096)!
    try file.read(into:buffer)
    precondition(buffer.frameLength == 4096)
    print("PASS: AVFoundation decoded \(track.resource), \(String(format:"%.2f",duration)) seconds stereo")
}
