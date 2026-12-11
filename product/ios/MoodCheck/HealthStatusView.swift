import SwiftUI
import HealthKit
import Combine

@MainActor final class HealthReader: ObservableObject {
    @Published var message = "由你决定是否连接。健康数据仅在本机读取。"
    @Published var samples: [(name: String, value: Double, unit: String, date: Date)] = []
    @Published var busy = false
    private let store = HKHealthStore()
    // HealthKit capability is now configured on both build configurations.
    // Reading starts only after the user taps the button and grants iOS permission.
    var enabled: Bool { true }
    func refresh() async {
        guard !busy else { return }
        guard enabled else { message = "此构建尚未配置健康数据权限。"; return }
        guard HKHealthStore.isHealthDataAvailable() else { message = "此设备无法使用 Apple 健康。"; return }
        busy = true
        defer { busy = false }
        let hr = HKQuantityType(.heartRate)
        let hrv = HKQuantityType(.heartRateVariabilitySDNN)
        do {
            try await store.requestAuthorization(toShare: [], read: [hr, hrv])
            var next: [(String, Double, String, Date)] = []
            for (type, name, unit, label) in [(hr, "心率", HKUnit.count().unitDivided(by: .minute()), "次/分钟"), (hrv, "HRV · SDNN", HKUnit.secondUnit(with: .milli), "毫秒")] {
                let descriptor = HKSampleQueryDescriptor(predicates: [.quantitySample(type: type)], sortDescriptors: [SortDescriptor(\HKQuantitySample.endDate, order: .reverse)], limit: 1)
                if let sample = try await descriptor.result(for: store).first {
                    next.append((name, sample.quantity.doubleValue(for: unit), label, sample.endDate))
                }
            }
            samples = next
            message = next.isEmpty ? "没有可读取的记录。请检查健康 App 中的记录及分享权限。" : "显示最近的历史测量，不是实时监测，也不据此诊断压力。"
        } catch { message = "无法读取：\(error.localizedDescription)" }
    }
}

struct HealthStatusView: View {
    @StateObject private var reader = HealthReader()
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Apple 健康", systemImage: "heart.text.clipboard").font(.headline).foregroundStyle(HarbourTheme.teal)
            ForEach(reader.samples, id: \.name) { sample in
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(sample.name)：\(sample.value, specifier: "%.1f") \(sample.unit)").font(.headline)
                    Text(sample.date, format: .dateTime.year().month().day().hour().minute()).font(.caption)
                    if Date().timeIntervalSince(sample.date) > 86400 { Text("超过24小时的历史记录").font(.caption).foregroundStyle(HarbourTheme.secondary) }
                }
            }
            Text(reader.message).font(.footnote).foregroundStyle(HarbourTheme.secondary)
            if reader.enabled {
                HarbourPrimaryButton(title:reader.busy ? "正在读取…" : reader.samples.isEmpty ? "连接或刷新Apple健康" : "刷新身体状态",icon:"arrow.clockwise",disabled:reader.busy) {
                    Task { await reader.refresh() }
                }
            } else {
                Text("健康数据连接正在完成签名权限配置；其他功能可正常使用。").font(.caption).foregroundStyle(HarbourTheme.secondary)
            }
        }.padding(.vertical, 6)
    }
}
