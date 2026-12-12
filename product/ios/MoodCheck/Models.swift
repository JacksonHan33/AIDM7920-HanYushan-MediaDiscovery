import Foundation
struct Film: Codable, Identifiable {
    var id: Int
    var title: String
    var overview: String
    var genres: [Int]
    var language: String
    var rating: Double
    var watch: [String: String]
    var providers: [String: [String]]
    var originalTitle: String? = nil
    var releaseDate: String? = nil
    var posterPath: String? = nil
}

/// Presentation of archived provider records, never a live-playback guarantee.
struct FilmProviderSummary {
    static let regions = [("HK", "香港"), ("US", "美国"), ("GB", "英国"), ("JP", "日本"), ("CN", "中国内地")]
    let regionCode: String
    let providerNames: [String]

    static func normalizedRegion(_ code: String) -> String {
        code.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    }

    static func regionName(_ code: String) -> String {
        let normalized = normalizedRegion(code)
        return regions.first { $0.0 == normalized }?.1 ?? normalized
    }

    init(film: Film, region: String) {
        regionCode = Self.normalizedRegion(region)
        var seen = Set<String>()
        providerNames = (film.providers[regionCode] ?? []).compactMap { name in
            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
            return !trimmed.isEmpty && seen.insert(trimmed).inserted ? trimmed : nil
        }
    }

    var regionName: String { Self.regionName(regionCode) }
    var hasRecords: Bool { !providerNames.isEmpty }
    var statusText: String { "\(regionName) · \(hasRecords ? "有片源记录" : "暂无片源记录")" }
    var platformText: String? { hasRecords ? "平台记录：" + providerNames.joined(separator: "、") : nil }
    var caveat: String {
        hasRecords ? "历史平台记录，当前片源和费用请向平台确认。" : "暂无记录不代表无法观看；请向平台确认。"
    }
}

struct FilmFilter {
    var genre: Int?
    var language: String?
    var query = ""
    var region = "HK"
    var excludeIntense = false
    var availableOnly = false
    var favoritesOnly = false

    /// Reset sheet preferences without silently moving the viewing region or clearing the title search.
    mutating func resetPreferences() {
        let savedRegion = region
        let savedQuery = query
        self = FilmFilter()
        region = savedRegion
        query = savedQuery
    }

    func apply(_ films: [Film], favorites: Set<Int> = []) -> [Film] {
        films.filter { film in
            (genre == nil || film.genres.contains(genre!)) &&
            (language == nil || film.language == language) &&
            (query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || [film.title, film.originalTitle ?? ""].contains(where: { $0.localizedCaseInsensitiveContains(query.trimmingCharacters(in: .whitespacesAndNewlines)) })) &&
            (!excludeIntense || !film.genres.contains(where: { [27, 53, 10752].contains($0) })) &&
            (!availableOnly || FilmProviderSummary(film: film, region: region).hasRecords) &&
            (!favoritesOnly || favorites.contains(film.id))
        }.sorted { $0.rating == $1.rating ? $0.id < $1.id : $0.rating > $1.rating }
    }
}

/// Separates matching metadata titles from selected-region archived provider records.
struct FilmResultSummary {
    let matchingCount: Int
    let regionalRecordCount: Int
    let visibleCount: Int
    let regionName: String
    private let recordsOnly: Bool

    init(catalog: [Film], filter: FilmFilter, favorites: Set<Int>) {
        var otherFilters = filter
        otherFilters.availableOnly = false
        let matching = otherFilters.apply(catalog, favorites: favorites)
        matchingCount = matching.count
        regionalRecordCount = matching.filter {
            FilmProviderSummary(film: $0, region: filter.region).hasRecords
        }.count
        recordsOnly = filter.availableOnly
        visibleCount = recordsOnly ? regionalRecordCount : matchingCount
        regionName = FilmProviderSummary.regionName(filter.region)
    }

    var primaryText: String {
        recordsOnly
            ? "\(regionName) · 有片源记录 \(regionalRecordCount.formatted()) 部"
            : "匹配片库 \(matchingCount.formatted()) 部（含暂无记录）"
    }

    var secondaryText: String {
        recordsOnly
            ? "匹配片库 \(matchingCount.formatted()) 部；当前只显示有记录的影片。"
            : "其中 \(regionName) 有片源记录 \(regionalRecordCount.formatted()) 部。"
    }
}

struct CheckIn: Codable {
    var mood: Int
    var stress: Int
    var isValid: Bool { (1...5).contains(mood) && (0...10).contains(stress) }
}
struct SessionRecord: Codable, Identifiable {
    var id = UUID()
    var date = Date()
    var checkIn: CheckIn
    var afterStress: Int
    var seconds: Int
}
struct BreathingClock {
    var duration: Int
    private(set) var elapsed = 0
    private(set) var running = false
    var completed: Bool { elapsed >= duration }
    var inhaling: Bool { elapsed % 10 < 4 }
    mutating func start() { if !completed { running = true } }
    mutating func pause() { running = false }
    mutating func tick() { guard running else { return }; elapsed = min(duration, elapsed + 1); if completed { running = false } }
    mutating func reset() { elapsed = 0; running = false }
}
