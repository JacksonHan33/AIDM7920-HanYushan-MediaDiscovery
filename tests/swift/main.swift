import Foundation

func check(_ condition: Bool, _ message: String) {
    if !condition { fatalError(message) }
}
check(CheckIn(mood: 3, stress: 6).isValid, "valid check-in")
check(!CheckIn(mood: 0, stress: 6).isValid, "invalid mood")
check(!CheckIn(mood: 3, stress: 11).isValid, "invalid stress")
var timer = BreathingClock(duration: 60)
timer.start()
timer.tick()
check(timer.elapsed == 1, "running tick")
timer.pause()
timer.tick()
check(timer.elapsed == 1, "paused tick")
timer.start()
for _ in 0..<59 { timer.tick() }
check(timer.completed && !timer.running, "completion")
timer.reset()
check(!timer.completed && timer.elapsed == 0, "reset")
let entry = SessionRecord(checkIn: CheckIn(mood: 3, stress: 6), afterStress: 4, seconds: 60)
let decoded = try JSONDecoder().decode([SessionRecord].self, from: JSONEncoder().encode([entry]))
check(decoded[0].afterStress == 4, "history round trip")
print("PASS: validation, pause/resume, completion, reset, history encoding")
let films = [
    Film(id: 1, title: "Quiet comedy", overview: "A story", genres: [35], language: "en", rating: 7, watch: ["HK": "https://www.themoviedb.org/movie/1/watch"], providers: ["HK": ["Example"]]),
    Film(id: 2, title: "Horror comedy", overview: "A story", genres: [35, 27], language: "ja", rating: 8, watch: [:], providers: [:]),
    Film(id: 3, title: "Adventure", overview: "A story", genres: [12], language: "en", rating: 9, watch: [:], providers: [:])
]
var filter = FilmFilter()
filter.genre = 35
filter.excludeIntense = true
check(filter.apply(films).map(\.id) == [1], "exclude horror from comedy results")
filter.genre = nil; filter.excludeIntense = false; filter.language = "ja"
check(filter.apply(films).map(\.id) == [2], "language filter")
filter.language = nil; filter.query = "ADVENTURE"
check(filter.apply(films).map(\.id) == [3], "case insensitive search")
filter.query = ""; filter.availableOnly = true; filter.region = "CN"
check(filter.apply(films).isEmpty, "missing region is not available")
filter.region = "HK"
check(filter.apply(films).map(\.id) == [1], "provider coverage filter")
filter.availableOnly = false; filter.favoritesOnly = true
check(filter.apply(films, favorites: [3]).map(\.id) == [3], "favorites filter")
check(FilmFilter().apply(films).map(\.id) == [3,2,1], "deterministic rating order")
let bundled = try JSONDecoder().decode([Film].self, from: Data(contentsOf: URL(fileURLWithPath: "product/ios/MoodCheck/films.json")))
check(bundled.count >= 189 && Set(bundled.map(\.id)).count == bundled.count, "catalog integrity")
check(bundled.flatMap { $0.watch.values }.allSatisfy { URL(string: $0)?.scheme == "https" }, "watch links use HTTPS")
print("PASS: catalog filters, search, missing regions, favorites, ordering, bundled data")
