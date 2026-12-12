import Foundation

func check(_ value: Bool, _ message: String) {
    if !value { fatalError(message) }
}

let shared = Film(id: 101, title: "Example animation", overview: "", genres: [16],
                  language: "en", rating: 8, watch: [:],
                  providers: ["HK": [" Netflix ", "Netflix", "Disney+", " \n"], "US": ["Hulu"]])
let usOnly = Film(id: 102, title: "Example animation US", overview: "", genres: [16],
                  language: "en", rating: 7, watch: [:], providers: ["US": ["Prime Video"]])
let empty = Film(id: 103, title: "Example empty", overview: "", genres: [16],
                 language: "en", rating: 6, watch: ["HK": "https://example.com/watch"], providers: ["HK": []])
let blank = Film(id: 104, title: "Example blank", overview: "", genres: [16],
                 language: "en", rating: 5, watch: [:], providers: ["HK": ["", " \n"]])

let hk = FilmProviderSummary(film: shared, region: "HK")
check(hk.regionName == "香港", "selected-region name must be explicit")
check(hk.hasRecords && hk.statusText == "香港 · 有片源记录", "positive state is selected-region historical records")
check(hk.providerNames == ["Netflix", "Disney+"], "trim/deduplicate real names without blank platform claims")
check(hk.platformText == "平台记录：Netflix、Disney+", "list exposes recorded platform names before detail")
check(hk.caveat.contains("历史") && hk.caveat.contains("确认"), "positive record must not promise live playback")
let us = FilmProviderSummary(film: shared, region: "US")
check(us.statusText == "美国 · 有片源记录" && us.providerNames == ["Hulu"], "region switching must not leak HK platforms")
for film in [usOnly, empty, blank] {
    let missing = FilmProviderSummary(film: film, region: "HK")
    check(!missing.hasRecords && missing.statusText == "香港 · 暂无片源记录", "missing/empty/blank/link-only selected-region data is unknown")
    check(missing.platformText == nil, "do not list platforms inferred from watch links or other regions")
    check(missing.caveat.contains("不代表无法观看"), "absence of records is not absence of availability")
}
check(FilmProviderSummary(film: shared, region: " hk \n").providerNames == hk.providerNames,
      "region normalization must preserve selected-region interpretation")
let unknown = FilmProviderSummary(film: shared, region: "ZZ")
check(unknown.regionName == "ZZ" && !unknown.hasRecords, "unknown region remains labelled and unknown")
let catalog = [shared, usOnly, empty, blank]
var session = FilmBrowsingSession()
session.filter.query = "Example"
session.filter.genre = 16
session.filter.language = "en"
session.filter.excludeIntense = true
session.filter.availableOnly = true
session.filter.favoritesOnly = true
session.limit = 15
session.selectRegion("HK")
check(session.filter.region == "HK" && session.limit == 5, "region selection resets only pagination")
check(session.filter.query == "Example" && session.filter.genre == 16 && session.filter.language == "en",
      "region selection retains query, genre and language")
check(session.filter.availableOnly && session.filter.excludeIntense && session.filter.favoritesOnly,
      "region selection retains all existing switches")
let favorites: Set<Int> = [101, 102, 103, 104]
check(session.results(in: catalog, favorites: favorites).map(\.id) == [101],
      "available-only filter must agree with the selected-region badge, excluding blank records")
session.selectRegion("US")
check(Set(session.results(in: catalog, favorites: favorites).map(\.id)) == [101, 102],
      "region selection immediately updates filtered results without losing stored favorites")
check(favorites.count == 4, "viewing-region changes do not remove favorites")
check(FilmProviderSummary.regions.map(\.0) == ["HK", "US", "GB", "JP", "CN"],
      "retain the existing supported region choices")

print("PASS: visible region/provider contract, positive/unknown states, neutral caveats, cross-region consistency, blank/link-only data, filter/favorite retention")
