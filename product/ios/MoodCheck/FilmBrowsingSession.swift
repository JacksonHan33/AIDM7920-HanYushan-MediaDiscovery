import Foundation

/// A fixed discovery order per browsing session. Filtering never reshuffles it.
struct FilmBrowsingSession {
    var filter = FilmFilter()
    var limit = 5
    private var orderedIDs: [Int] = []

    mutating func selectRegion(_ region: String) {
        filter.region = FilmProviderSummary.normalizedRegion(region)
        limit = 5
    }

    mutating func refresh(_ catalog: [Film], avoiding previousIDs: [Int], resetFilters: Bool) {
        var generator = SystemRandomNumberGenerator()
        refresh(catalog, avoiding: previousIDs, resetFilters: resetFilters, using: &generator)
    }

    mutating func refresh<R: RandomNumberGenerator>(_ catalog: [Film], avoiding previousIDs: [Int],
                                                   resetFilters: Bool, using generator: inout R) {
        if resetFilters {
            let region = filter.region
            filter = FilmFilter()
            filter.region = region
        }
        limit = 5
        let previous = Set(previousIDs)
        let shuffled = catalog.shuffled(using: &generator)
        // Prefer unseen first-batch films without discarding any eligible title.
        orderedIDs = shuffled.filter { !previous.contains($0.id) }.map(\.id)
            + shuffled.filter { previous.contains($0.id) }.map(\.id)
    }

    func results(in catalog: [Film], favorites: Set<Int>) -> [Film] {
        let matches = filter.apply(catalog, favorites: favorites)
        // An explicit title search keeps its existing rating order.
        guard filter.query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return matches }
        let rank = Dictionary(uniqueKeysWithValues: orderedIDs.enumerated().map { ($0.element, $0.offset) })
        return matches.sorted {
            let left = rank[$0.id] ?? Int.max
            let right = rank[$1.id] ?? Int.max
            return left == right ? $0.id < $1.id : left < right
        }
    }
}
