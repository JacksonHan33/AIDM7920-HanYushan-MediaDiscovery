import Foundation

struct BreathingTimeline {
    let duration: TimeInterval
    private var accumulated: TimeInterval = 0
    private var startedAt: Date?
    init(duration:TimeInterval) { self.duration=duration }
    var isRunning: Bool { startedAt != nil }
    func elapsed(at date:Date)->TimeInterval {
        min(duration,max(0,accumulated + (startedAt.map { max(0,date.timeIntervalSince($0)) } ?? 0)))
    }
    func expansion(at date:Date)->Double {
        let phase=elapsed(at:date).truncatingRemainder(dividingBy:10)
        if phase < 4 { return (1-cos(.pi*phase/4))/2 }
        return (1+cos(.pi*(phase-4)/6))/2
    }
    mutating func start(at date:Date) {
        guard !isRunning,elapsed(at:date)<duration else { return }
        startedAt=date
    }
    mutating func pause(at date:Date) { accumulated=elapsed(at:date);startedAt=nil }
    mutating func reset() { accumulated=0;startedAt=nil }
}
