import SwiftUI

private enum HarbourTab: Hashable { case home, films, relax, history }

struct ContentView: View {
    @State private var tab=HarbourTab.home
    @State private var filmSessionID = UUID()
    @Environment(\.scenePhase) private var scenePhase
    @State private var mood=3
    @State private var stress=5.0
    @State private var records: [SessionRecord]=[]
    @State private var loaded=false
    @State private var storageError: String?
    @State private var showBreathing=false
    @State private var showHealth=false
    @State private var toast: String?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let moodNames=["低落","不太好","平静","不错","愉快"]
    private let moodIcons=["cloud.rain","cloud","water.waves","cloud.sun","sun.max"]
    private var historyURL: URL { URL.documentsDirectory.appending(path:"moodharbor-history.json") }

    var body: some View {
        TabView(selection:$tab) {
            NavigationStack { home }
                .tabItem { Label("今日",systemImage:"sun.max") }.tag(HarbourTab.home)
            NavigationStack { FilmLibraryView() }.id(filmSessionID)
                .tabItem { Label("影视",systemImage:"film") }.tag(HarbourTab.films)
            NavigationStack { DecorSceneGalleryView() }
                .tabItem { Label("放松",systemImage:"water.waves") }.tag(HarbourTab.relax)
            NavigationStack { HarbourHistoryView(records:records,errorMessage:storageError) }
                .tabItem { Label("记录",systemImage:"chart.xyaxis.line") }.tag(HarbourTab.history)
        }
        .tint(HarbourTheme.accent)
        .toolbarBackground(HarbourTheme.card,for:.tabBar)
        .toolbarBackground(.visible,for:.tabBar)
        .toolbarColorScheme(.light,for:.tabBar)
        .sheet(isPresented:$showBreathing) {
            BreathingSessionView(checkIn:CheckIn(mood:mood,stress:Int(stress)),canSave:loaded) { record in
                try save(record)
            }
        }
        .sheet(isPresented:$showHealth) {
            NavigationStack {
                ScrollView {
                    VStack(alignment:.leading,spacing:20) {
                        Text("多一点了解，\n少一点猜测。")
                            .font(.system(.largeTitle,design:.rounded,weight:.semibold))
                        Text("由你决定是否连接。这里显示的是最近历史测量，不是实时压力判断。")
                            .font(.subheadline).foregroundStyle(HarbourTheme.secondary)
                        HarbourCard { HealthStatusView() }
                    }.padding(24)
                }.background(HarbourTheme.background).foregroundStyle(HarbourTheme.ink)
                    .navigationTitle("身体状态").navigationBarTitleDisplayMode(.inline).harbourNavigationStyle()
                    .toolbar { ToolbarItem(placement:.topBarTrailing) { Button("完成") { showHealth=false } } }
            }.tint(HarbourTheme.accent)
        }
        .overlay(alignment:.bottom) {
            if let toast {
                Label(toast,systemImage:"checkmark.circle.fill")
                    .font(.subheadline.weight(.medium)).foregroundStyle(HarbourTheme.ink)
                    .padding(.horizontal,18).padding(.vertical,14)
                    .background(.regularMaterial,in:Capsule())
                    .shadow(color:.black.opacity(0.07),radius:12,y:4)
                    .padding(.bottom,88).padding(.horizontal,18)
                    .transition(reduceMotion ? .opacity : .move(edge:.bottom).combined(with:.opacity))
                    .allowsHitTesting(false)
            }
        }
        .onChange(of:scenePhase) { _, phase in
            // Reset only the film browsing subtree, including open sheets/navigation.
            // Tab changes and transient inactive states do not start a new session.
            if phase == .background { filmSessionID = UUID() }
        }
        .task { loadHistory() }
        .task(id:toast) {
            guard toast != nil else { return }
            try? await Task.sleep(for:.seconds(2.5))
            guard !Task.isCancelled else { return }
            withAnimation(reduceMotion ? nil : .easeOut(duration:0.2)) { toast=nil }
        }
    }

    private var home: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:18) {
                HStack(alignment:.center) {
                    HarbourBrand()
                    Spacer(minLength:8)
                    Text(Date(),format:.dateTime.month().day())
                        .font(.caption.weight(.medium)).foregroundStyle(HarbourTheme.secondary)
                }.padding(.vertical,6)
                VStack(alignment:.leading,spacing:9) {
                    Text("今天，给自己\n一点轻盈的时间。")
                        .font(.system(.title,design:.rounded,weight:.semibold)).fixedSize(horizontal:false,vertical:true)
                    Text("选一个喜欢的方式，慢下来。")
                        .font(.subheadline).foregroundStyle(HarbourTheme.secondary)
                }.padding(24).frame(maxWidth:.infinity,minHeight:160,alignment:.leading)
                    .background {
                        GeometryReader { geo in
                            ZStack(alignment:.bottom) {
                                HarbourTheme.gradient
                                Circle().fill(HarbourTheme.sun.opacity(0.75)).frame(width:50,height:50)
                                    .position(x:geo.size.width*0.84,y:52)
                                HarbourWave(rise:8).fill(HarbourTheme.accent.opacity(0.06)).frame(height:75)
                                HarbourWave(rise:16).fill(.white.opacity(0.55)).frame(height:60)
                            }
                        }
                    }.clipShape(RoundedRectangle(cornerRadius:26))
                HarbourCard {
                    VStack(alignment:.leading,spacing:15) {
                        Text("此刻，感觉如何？").font(.headline)
                        HStack(spacing:4) {
                            ForEach(1...5,id:\.self) { value in
                                Button {
                                    withAnimation(reduceMotion ? nil : .easeOut(duration:0.18)) { mood=value }
                                    HarbourTheme.selection()
                                } label: {
                                    VStack(spacing:8) {
                                        Image(systemName:moodIcons[value-1]).font(.title3)
                                            .symbolVariant(mood==value ? .fill : .none)
                                        Text(moodNames[value-1]).font(.caption2).lineLimit(1)
                                    }.frame(maxWidth:.infinity,minHeight:66)
                                        .foregroundStyle(mood==value ? .white : HarbourTheme.secondary)
                                        .background(mood==value ? HarbourTheme.accent : HarbourTheme.softBlue.opacity(0.45),in:RoundedRectangle(cornerRadius:16))
                                }.buttonStyle(HarbourButtonStyle())
                                    .accessibilityLabel("心情：\(moodNames[value-1])")
                                    .accessibilityAddTraits(mood==value ? .isSelected : [])
                            }
                        }
                        HStack {
                            Text("此刻压力").font(.subheadline).foregroundStyle(HarbourTheme.secondary)
                            Spacer()
                            Text("\(Int(stress)) / 10").font(.subheadline.weight(.semibold)).monospacedDigit()
                        }
                        Slider(value:$stress,in:0...10,step:1) { editing in
                            if !editing { HarbourTheme.selection() }
                        }.tint(HarbourTheme.accent).accessibilityLabel("练习前自评压力")
                        Text("0没有压力，10非常强烈。开始状态会随呼吸练习一起保存。")
                            .font(.caption2).foregroundStyle(HarbourTheme.secondary)
                    }
                }
                Button {
                    showBreathing=true;HarbourTheme.selection()
                } label: {
                    HStack(spacing:16) {
                        Image(systemName:"wind").font(.system(size:28,weight:.light))
                            .frame(width:58,height:58).background(HarbourTheme.softBlue,in:RoundedRectangle(cornerRadius:18))
                        VStack(alignment:.leading,spacing:6) {
                            Text("呼吸一分钟").font(.headline)
                            Text("进入呼吸空间，跟随轻柔起伏。")
                                .font(.caption).foregroundStyle(HarbourTheme.secondary)
                        }
                        Spacer(minLength:0)
                        Image(systemName:"arrow.right.circle.fill").font(.title2)
                    }.padding(20).foregroundStyle(HarbourTheme.ink)
                        .frame(maxWidth:.infinity,alignment:.leading)
                        .background(.white,in:RoundedRectangle(cornerRadius:24))
                        .overlay(RoundedRectangle(cornerRadius:24).stroke(HarbourTheme.accent.opacity(0.13)))
                }.buttonStyle(HarbourButtonStyle())
                HStack(alignment:.top,spacing:12) {
                    activity("影视放松",subtitle:"给今晚选一个故事",icon:"film",tint:HarbourTheme.accent) { tab = .films }
                    activity("慢慢造景",subtitle:"安放喜欢的小物件",icon:"leaf",tint:HarbourTheme.teal) { tab = .relax }
                }
                Button { showHealth=true;HarbourTheme.selection() } label: {
                    HStack(spacing:12) {
                        Image(systemName:"heart.text.clipboard").font(.title3).foregroundStyle(HarbourTheme.teal)
                        VStack(alignment:.leading,spacing:5) {
                            Text("身体状态").font(.subheadline.weight(.semibold))
                            Text("查看Apple健康 · 数据仅在本机读取").font(.caption).foregroundStyle(HarbourTheme.secondary)
                        }
                        Spacer(minLength:0)
                        Image(systemName:"chevron.right").font(.caption).foregroundStyle(HarbourTheme.secondary)
                    }.padding(18).foregroundStyle(HarbourTheme.ink)
                        .background(.white.opacity(0.85),in:RoundedRectangle(cornerRadius:22))
                }.buttonStyle(HarbourButtonStyle())
                if let record=records.first {
                    Button { tab = .history;HarbourTheme.selection() } label: {
                        HStack(spacing:12) {
                            Image(systemName:"checkmark.circle").font(.title3).foregroundStyle(HarbourTheme.accent)
                            VStack(alignment:.leading,spacing:5) {
                                Text("最近一次停靠").font(.subheadline.weight(.semibold))
                                Text(record.date,format:.dateTime.month().day().hour().minute()).font(.caption).foregroundStyle(HarbourTheme.secondary)
                            }
                            Spacer()
                            Text("\(record.checkIn.stress) → \(record.afterStress)").font(.headline).monospacedDigit()
                        }.padding(18).foregroundStyle(HarbourTheme.ink)
                            .background(HarbourTheme.softBlue.opacity(0.55),in:RoundedRectangle(cornerRadius:22))
                    }.buttonStyle(HarbourButtonStyle())
                }
                if let storageError {
                    VStack(alignment:.leading,spacing:8) {
                        Text(storageError).font(.caption).foregroundStyle(.red)
                        Button("重试读取历史") { loadHistory() }.font(.caption.weight(.semibold))
                    }
                }
                Text("用于日常自我关怀，不作健康诊断。")
                    .font(.caption2).foregroundStyle(HarbourTheme.secondary).frame(maxWidth:.infinity).padding(.vertical,8)
            }.padding(.horizontal,20).padding(.bottom,24)
        }.background(HarbourTheme.background).foregroundStyle(HarbourTheme.ink)
            .toolbar(.hidden,for:.navigationBar)
    }
    private func activity(_ title:String,subtitle:String,icon:String,tint:Color,action:@escaping ()->Void)->some View {
        Button { action();HarbourTheme.selection() } label: {
            VStack(alignment:.leading,spacing:12) {
                Image(systemName:icon).font(.title2.weight(.light)).foregroundStyle(tint)
                Text(title).font(.headline).foregroundStyle(HarbourTheme.ink)
                Text(subtitle).font(.caption).foregroundStyle(HarbourTheme.secondary)
            }.frame(maxWidth:.infinity,minHeight:112,alignment:.leading).padding(18)
                .background(.white,in:RoundedRectangle(cornerRadius:24))
        }.buttonStyle(HarbourButtonStyle())
    }
    private func loadHistory() {
        guard !loaded else { return }
        do {
            if FileManager.default.fileExists(atPath:historyURL.path) {
                records=try JSONDecoder().decode([SessionRecord].self,from:Data(contentsOf:historyURL))
            }
            loaded=true;storageError=nil
        } catch { storageError="无法读取历史，原文件已保留。\(error.localizedDescription)" }
    }
    private func save(_ record:SessionRecord)throws {
        guard loaded,record.checkIn.isValid,(0...10).contains(record.afterStress),record.seconds==60 else {
            throw CocoaError(.fileWriteUnknown)
        }
        let next=[record]+records
        try JSONEncoder().encode(next).write(to:historyURL,options:.atomic)
        records=next
        withAnimation(reduceMotion ? nil : .easeOut(duration:0.2)) { toast="已保存到心情轨迹" }
    }
}
