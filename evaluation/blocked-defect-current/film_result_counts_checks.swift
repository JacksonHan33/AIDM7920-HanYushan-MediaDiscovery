import Foundation

func check(_ value: Bool, _ message: String) {
    if !value { fatalError(message) }
}

let a = Film(id: 1, title: "Alpha", overview: "", genres: [16], language: "en", rating: 8,
             watch: [:], providers: ["US": ["Netflix"], "HK": ["Netflix"]])
let b = Film(id: 2, title: "Beta", overview: "", genres: [16], language: "en", rating: 7,
             watch: [:], providers: ["US": ["Apple TV"]])
let c = Film(id: 3, title: "Gamma", overview: "", genres: [18], language: "ja", rating: 6,
             watch: [:], providers: ["HK": ["Prime Video"]])
let d = Film(id: 4, title: "Delta", overview: "", genres: [16], language: "es", rating: 5,
             watch: ["US": "https://example.com/watch"], providers: ["US": [" \n"]])
let catalog = [a, b, c, d]
var filter = FilmFilter()
filter.region = "US"
let all = FilmResultSummary(catalog: catalog, filter: filter, favorites: [])
check(all.matchingCount == 4 && all.regionalRecordCount == 2 && all.visibleCount == 4,
      "catalog matches include unknown records; regional count includes only selected-region names")
check(all.primaryText.contains("匹配片库") && all.primaryText.contains("含暂无记录"),
      "unfiltered count is explicitly catalog matches, not guaranteed availability")
check(all.secondaryText.contains("美国") && all.secondaryText.contains("2"), "regional record count names its region")
filter.availableOnly = true
let positive = FilmResultSummary(catalog: catalog, filter: filter, favorites: [])
check(positive.matchingCount == 4 && positive.regionalRecordCount == 2 && positive.visibleCount == 2,
      "provider-only changes the displayed count, not the denominator for other filters")
check(positive.primaryText.contains("美国") && positive.primaryText.contains("有片源记录"),
      "provider-only count is explicitly selected-region recorded titles")
check(positive.secondaryText.contains("匹配片库") && positive.secondaryText.contains("4"),
      "provider-only summary retains the full matching denominator")
filter.region = "CN"
let unknown = FilmResultSummary(catalog: catalog, filter: filter, favorites: [])
check(unknown.matchingCount == 4 && unknown.regionalRecordCount == 0 && unknown.visibleCount == 0,
      "zero selected-region records do not erase matching metadata titles")
filter.region = "HK"
filter.availableOnly = false
filter.genre = 16
filter.language = "en"
let narrowed = FilmResultSummary(catalog: catalog, filter: filter, favorites: [])
check(narrowed.matchingCount == 2 && narrowed.regionalRecordCount == 1, "counts respect genre and language")
filter.favoritesOnly = true
let favorites: Set<Int> = [2, 3]
let favoriteSummary = FilmResultSummary(catalog: catalog, filter: filter, favorites: favorites)
check(favoriteSummary.matchingCount == 1 && favoriteSummary.regionalRecordCount == 0,
      "regional records outside current matching favorites must not inflate the numerator")
filter.query = " Alpha "
check(FilmResultSummary(catalog: catalog, filter: filter, favorites: favorites).matchingCount == 0,
      "counts respect the title query and empty intersection")
check(FilmResultSummary(catalog: [], filter: filter, favorites: []).visibleCount == 0, "empty catalog is valid")

var active = FilmFilter()
active.region = "US"; active.query = " Alpha "
active.genre = 16; active.language = "en"
active.availableOnly = true; active.excludeIntense = true; active.favoritesOnly = true
var draft = active
draft.resetPreferences()
check(draft.region == "US" && draft.query == " Alpha ", "reset preserves viewing region and title query")
check(draft.genre == nil && draft.language == nil && !draft.availableOnly && !draft.excludeIntense && !draft.favoritesOnly,
      "reset clears only the other preference filters")
check(active.genre == 16 && active.language == "en" && active.availableOnly,
      "resetting a sheet draft does not apply changes before Apply or after Cancel")
check(favorites == [2, 3], "resetting preference switches does not delete stored favorites")
active = draft
check(active.region == "US" && !active.availableOnly, "applying the reset draft keeps the selected region")
draft.region = "CN"; draft.resetPreferences()
check(draft.region == "CN", "reset must preserve a zero-record region too")

print("PASS: catalog/regional/visible counts, current-filter denominators, unknown and empty cases, region/query-preserving draft reset, cancel/apply isolation and stored favorites")
