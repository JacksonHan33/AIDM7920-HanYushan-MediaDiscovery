import Foundation

func check(_ value: Bool, _ message: String) { if !value { fatalError(message) } }
struct FixedRNG: RandomNumberGenerator {
    var state: UInt64 = 777
    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}
let catalog = (1...14).map { id in
    Film(id:id,title:"Film \(id)",overview:"",genres:[id <= 7 ? 35 : 18],language:id <= 7 ? "en" : "ja",rating:Double(id),watch:[:],providers:["JP":["Example"]])
}
var session = FilmBrowsingSession()
var rng = FixedRNG()
session.filter.region = "JP"
session.filter.query = "Film"
session.filter.genre = 35
session.filter.language = "en"
session.filter.availableOnly = true
session.filter.excludeIntense = true
session.filter.favoritesOnly = true
session.limit = 15
session.refresh(catalog, avoiding:[1,2,3,4,5], resetFilters:true, using:&rng)
check(session.filter.query.isEmpty && session.filter.genre == nil && session.filter.language == nil, "background clears transient inputs")
check(!session.filter.availableOnly && !session.filter.excludeIntense && !session.filter.favoritesOnly, "background clears switches")
check(session.filter.region == "JP" && session.limit == 5, "region retained; pagination resets")
let first = session.results(in:catalog,favorites:[2,3]).map(\.id)
check(Set(first).count == catalog.count && first.count == catalog.count, "no duplicates or lost films")
check(Set(first.prefix(5)).isDisjoint(with:[1,2,3,4,5]), "new first batch avoids prior batch where possible")
check(session.results(in:catalog,favorites:[2,3]).map(\.id) == first, "view recomputation does not reshuffle")
session.filter.genre = 35
session.filter.favoritesOnly = true
check(Set(session.results(in:catalog,favorites:[2,3]).map(\.id)) == [2,3], "filters and stored favorites respected")
session.refresh(catalog,avoiding:first,resetFilters:false,using:&rng)
check(session.filter.genre == 35 && session.filter.favoritesOnly, "change batch keeps current filters")
session.filter = FilmFilter(); session.filter.query = "Film"
check(session.results(in:catalog,favorites:[]).map(\.id) == Array((1...14).reversed()), "explicit search keeps rating order")
for count in 0...5 {
    let small = Array(catalog.prefix(count))
    session.filter = FilmFilter()
    session.refresh(small,avoiding:small.map(\.id),resetFilters:true,using:&rng)
    check(session.results(in:small,favorites:[]).count == count, "small catalog remains valid")
}
print("PASS: film session reset, retained region/favorites, stable exploration, new batch, search and small catalogs")
