import SwiftUI

struct HarbourHistoryView: View {
    let records: [SessionRecord]
    let errorMessage: String?
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:18) {
                VStack(alignment:.leading,spacing:8) {
                    Text("每一次停靠，\n都值得被记住。")
                        .font(.system(.largeTitle,design:.rounded,weight:.semibold))
                    Text("这里留下真实感受，不需要每次都有变好。")
                        .font(.subheadline).foregroundStyle(HarbourTheme.secondary)
                }.padding(.vertical,8)
                if let errorMessage { Text(errorMessage).font(.footnote).foregroundStyle(.red) }
                if records.isEmpty {
                    HarbourCard {
                        VStack(alignment:.leading,spacing:12) {
                            Image(systemName:"book.closed").font(.largeTitle).foregroundStyle(HarbourTheme.accent)
                            Text("你的第一段记录，正在路上。").font(.headline)
                            Text("在今日页面完成呼吸练习并保存，就能在这里看到。")
                                .font(.subheadline).foregroundStyle(HarbourTheme.secondary)
                        }.padding(.vertical,12)
                    }
                } else {
                    HStack(spacing:12) {
                        summary("停靠次数",value:"\(records.count)",unit:"次",icon:"water.waves")
                        summary("留给自己",value:"\(records.reduce(0) { $0+$1.seconds }/60)",unit:"分钟",icon:"wind")
                    }
                    ForEach(records) { record in
                        HarbourCard {
                            VStack(alignment:.leading,spacing:15) {
                                HStack(alignment:.top) {
                                    Label("呼吸空间",systemImage:"wind").font(.headline)
                                    Spacer()
                                    Text(record.date,format:.dateTime.month().day().hour().minute())
                                        .font(.caption).foregroundStyle(HarbourTheme.secondary)
                                }
                                HStack {
                                    pressure("练习前",value:record.checkIn.stress)
                                    Image(systemName:"arrow.right").foregroundStyle(HarbourTheme.secondary)
                                    pressure("记录时",value:record.afterStress)
                                    Spacer()
                                    Text("\(record.seconds)秒").font(.caption.weight(.semibold))
                                        .padding(10).background(HarbourTheme.softBlue,in:Capsule())
                                }
                                Text("当时的心情：\(moodName(record.checkIn.mood)) · 自评压力，不作健康诊断")
                                    .font(.caption).foregroundStyle(HarbourTheme.secondary)
                            }
                        }
                    }
                }
                Text("记录保存在本机。单次前后变化不能证明活动的减压效果。")
                    .font(.caption).foregroundStyle(HarbourTheme.secondary)
            }.padding(20)
        }.background(HarbourTheme.background).foregroundStyle(HarbourTheme.ink)
            .navigationTitle("心情轨迹").navigationBarTitleDisplayMode(.inline).harbourNavigationStyle()
    }
    private func summary(_ title:String,value:String,unit:String,icon:String)->some View {
        HarbourCard {
            VStack(alignment:.leading,spacing:10) {
                Image(systemName:icon).foregroundStyle(HarbourTheme.accent)
                HStack(alignment:.firstTextBaseline,spacing:4) {
                    Text(value).font(.title.bold());Text(unit).font(.caption).foregroundStyle(HarbourTheme.secondary)
                }
                Text(title).font(.caption).foregroundStyle(HarbourTheme.secondary)
            }
        }
    }
    private func pressure(_ title:String,value:Int)->some View {
        VStack(alignment:.leading,spacing:4) {
            Text(title).font(.caption).foregroundStyle(HarbourTheme.secondary)
            Text("\(value)").font(.title2.weight(.semibold))+Text(" /10").font(.caption)
        }
    }
    private func moodName(_ mood:Int)->String {
        let names=["低落","不太好","平静","不错","愉快"]
        return (1...5).contains(mood) ? names[mood-1] : "未记录"
    }
}
