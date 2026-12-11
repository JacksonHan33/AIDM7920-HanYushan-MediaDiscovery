import SwiftUI
import Combine

struct BreathingSessionView: View {
    let checkIn: CheckIn
    let canSave: Bool
    let onSave: (SessionRecord)throws->Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var appPhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var timeline=BreathingTimeline(duration:60)
    @State private var now=Date()
    @State private var after: Double
    @State private var confirmClose=false
    @State private var saving=false
    @State private var errorMessage: String?
    private let ticker=Timer.publish(every:0.1,on:.main,in:.common).autoconnect()

    init(checkIn:CheckIn,canSave:Bool,onSave:@escaping (SessionRecord)throws->Void) {
        self.checkIn=checkIn;self.canSave=canSave;self.onSave=onSave
        _after=State(initialValue:Double(checkIn.stress))
    }
    private var elapsed:TimeInterval { timeline.elapsed(at:now) }
    private var complete:Bool { elapsed>=60 }
    private var started:Bool { timeline.isRunning || elapsed>0 }
    private var phaseTitle:String {
        if complete { return "这一分钟，留给了自己。" }
        if !started { return "准备好时，轻轻开始。" }
        if !timeline.isRunning { return "休息一下，随时继续。" }
        return elapsed.truncatingRemainder(dividingBy:10)<4 ? "轻轻吸气" : "缓缓呼气"
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing:22) {
                    VStack(spacing:7) {
                        Text("呼吸空间").font(.system(.largeTitle,design:.rounded,weight:.semibold))
                        Text("没有需要赶上的节奏，舒服最重要。")
                            .font(.subheadline).foregroundStyle(HarbourTheme.secondary)
                    }.padding(.top,14)
                    TimelineView(.animation(minimumInterval:1.0/30,paused:!timeline.isRunning)) { context in
                        let scale=reduceMotion || complete ? 1.0 : 0.82+0.18*timeline.expansion(at:context.date)
                        ZStack {
                            Circle().fill(HarbourTheme.softBlue.opacity(0.55)).frame(width:252,height:252)
                            Circle().stroke(HarbourTheme.accent.opacity(0.12),lineWidth:1).frame(width:230,height:230)
                            Circle().fill(LinearGradient(colors:[Color(red:0.62,green:0.84,blue:0.94),HarbourTheme.accent.opacity(0.85)],startPoint:.topLeading,endPoint:.bottomTrailing))
                                .frame(width:202,height:202).scaleEffect(scale)
                            VStack(spacing:10) {
                                Image(systemName:complete ? "checkmark" : "wind").font(.system(size:38,weight:.light))
                                Text(complete ? "完成" : timeline.isRunning ? "跟随呼吸" : "慢慢来").font(.headline)
                            }.foregroundStyle(.white)
                        }.frame(maxWidth:.infinity).padding(.vertical,8).accessibilityHidden(true)
                    }
                    VStack(spacing:12) {
                        Text(phaseTitle).font(.title3.weight(.semibold)).multilineTextAlignment(.center)
                        ProgressView(value:elapsed,total:60).tint(HarbourTheme.accent)
                        HStack {
                            Text(complete ? "练习已完成" : "吸气4秒 · 呼气6秒")
                            Spacer()
                            Text("\(min(60,Int(elapsed))) / 60秒").monospacedDigit()
                        }.font(.caption).foregroundStyle(HarbourTheme.secondary)
                    }
                    if complete {
                        HarbourCard {
                            VStack(alignment:.leading,spacing:14) {
                                Text("现在感觉怎么样？").font(.headline)
                                HStack {
                                    Text("自评压力").foregroundStyle(HarbourTheme.secondary)
                                    Spacer()
                                    Text("\(Int(after)) / 10").font(.title3.bold()).monospacedDigit()
                                }
                                Slider(value:$after,in:0...10,step:1).tint(HarbourTheme.accent)
                                    .accessibilityLabel("练习后自评压力")
                                Text("练习前 \(checkIn.stress)/10。无论感受如何变化，都可以如实记录。")
                                    .font(.caption).foregroundStyle(HarbourTheme.secondary)
                                if let errorMessage { Text(errorMessage).font(.footnote).foregroundStyle(.red) }
                                HarbourPrimaryButton(title:saving ? "正在保存…" : "保存这次停靠",icon:"checkmark",disabled:!canSave || saving) { save() }
                                if !canSave { Text("历史记录尚未成功读取，暂时不能覆盖保存。").font(.caption).foregroundStyle(HarbourTheme.secondary) }
                            }
                        }
                    } else {
                        HarbourPrimaryButton(title:timeline.isRunning ? "暂停一下" : started ? "继续这一分钟" : "开始我的一分钟",icon:timeline.isRunning ? "pause.fill" : "play.fill") {
                            now=Date()
                            if timeline.isRunning { timeline.pause(at:now) } else { timeline.start(at:now) }
                            HarbourTheme.selection()
                        }
                    }
                    Text("按舒适程度轻柔呼吸。若感到头晕或不适，随时停止。")
                        .font(.footnote).foregroundStyle(HarbourTheme.secondary).multilineTextAlignment(.center)
                    Text("仅用于日常自我关怀，不代表已证明的治疗效果。")
                        .font(.caption).foregroundStyle(HarbourTheme.secondary).multilineTextAlignment(.center)
                }.padding(24)
            }.background(HarbourTheme.background).foregroundStyle(HarbourTheme.ink)
                .toolbar {
                    ToolbarItem(placement:.topBarTrailing) {
                        Button("关闭") {
                            if started { confirmClose=true } else { dismiss() }
                        }
                    }
                }
                .interactiveDismissDisabled(started)
                .confirmationDialog("离开这次练习？",isPresented:$confirmClose,titleVisibility:.visible) {
                    Button("放弃本次未保存记录",role:.destructive) { timeline.pause(at:Date());dismiss() }
                    Button("留在这里",role:.cancel) { }
                } message: { Text("已保存的历史记录不受影响。") }
                .onReceive(ticker) { date in
                    guard timeline.isRunning else { return }
                    now=date
                    if timeline.elapsed(at:date)>=60 { timeline.pause(at:date);HarbourTheme.success() }
                }
                .onChange(of:appPhase) { _,phase in
                    if phase != .active { now=Date();timeline.pause(at:now) }
                }
                .onDisappear { timeline.pause(at:Date()) }
        }.tint(HarbourTheme.accent)
    }
    private func save() {
        guard !saving,complete,canSave else { return }
        saving=true
        do {
            try onSave(SessionRecord(checkIn:checkIn,afterStress:Int(after),seconds:60))
            HarbourTheme.success()
            dismiss()
        } catch {
            errorMessage="保存失败，请重试。\(error.localizedDescription)"
            saving=false
        }
    }
}
