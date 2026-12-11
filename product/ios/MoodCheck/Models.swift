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
struct FilmFilter {
    var genre: Int?
    var language: String?
    var query = ""
    var region = "HK"
    var excludeIntense = false
    var availableOnly = false
    var favoritesOnly = false
    func apply(_ films: [Film], favorites: Set<Int> = []) -> [Film] {
        films.filter { film in
            (genre == nil || film.genres.contains(genre!)) &&
            (language == nil || film.language == language) &&
            (query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || [film.title, film.originalTitle ?? ""].contains(where: { $0.localizedCaseInsensitiveContains(query.trimmingCharacters(in: .whitespacesAndNewlines)) })) &&
            (!excludeIntense || !film.genres.contains(where: { [27, 53, 10752].contains($0) })) &&
            (!availableOnly || !(film.providers[region] ?? []).isEmpty) &&
            (!favoritesOnly || favorites.contains(film.id))
        }.sorted { $0.rating == $1.rating ? $0.id < $1.id : $0.rating > $1.rating }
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
