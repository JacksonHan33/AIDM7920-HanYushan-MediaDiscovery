import SwiftUI

struct FilmLibraryView: View {
    @State private var films: [Film] = []
    @State private var session = FilmBrowsingSession()
    @State private var loaded = false
    @State private var error: String?
    @State private var isLoading = true
    @State private var showingFilters = false
    @State private var selectedFilm: Film?
    @AppStorage("moodharbour.favorites") private var savedIDs = "[]"
    @AppStorage("moodharbour.film.region") private var savedRegion = "HK"
    @AppStorage("moodharbour.film.previousBatch") private var previousBatch = "[]"
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var favorites: Set<Int> {
        Set((try? JSONDecoder().decode([Int].self, from: Data(savedIDs.utf8))) ?? [])
    }
    private var results: [Film] { session.results(in: films, favorites: favorites) }
    private var firstBatchIDs: [Int] { Array(results.prefix(5)).map(\.id) }
    private var activeFilterCount: Int {
        [session.filter.genre != nil, session.filter.language != nil, session.filter.region != "HK",
         session.filter.excludeIntense, session.filter.availableOnly, session.filter.favoritesOnly].filter { $0 }.count
    }
    private var quickSelection: Int? {
        guard session.filter.language == nil, !session.filter.availableOnly else { return nil }
        if session.filter.genre == nil && !session.filter.excludeIntense { return session.filter.favoritesOnly ? 2 : 0 }
        if session.filter.genre == 35 && session.filter.excludeIntense && !session.filter.favoritesOnly { return 1 }
        return nil
    }

    var body: some View {
        let matches = results
        let counts = FilmResultSummary(catalog: films, filter: session.filter, favorites: favorites)
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                introduction
                regionSelector
                quickFilters
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(counts.primaryText).font(.headline)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(counts.secondaryText).font(.subheadline)
                            .foregroundStyle(HarbourTheme.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                    Spacer(minLength: 0)
                    if session.filter.query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && matches.count > 5 {
                        Button {
                            session.refresh(films, avoiding: firstBatchIDs, resetFilters: false)
                            HarbourTheme.selection()
                        } label: { Label("换一批", systemImage: "arrow.clockwise") }
                            .font(.subheadline).buttonStyle(HarbourButtonStyle())
                    } else {
                        Text(session.filter.query.isEmpty ? "本次探索顺序" : "TMDB 评分优先")
                            .font(.caption).foregroundStyle(HarbourTheme.secondary)
                    }
                }
                if isLoading {
                    ProgressView("正在打开片库…").frame(maxWidth: .infinity).padding()
                } else if let error {
                    ContentUnavailableView("片库暂时无法打开", systemImage: "film",
                                           description: Text(error))
                } else if matches.isEmpty {
                    ContentUnavailableView("暂时没有匹配影片", systemImage: "magnifyingglass",
                                           description: Text("试试其他片名，或放宽类型、语言和片源筛选。"))
                    Button("清除搜索与筛选") {
                        let region = session.filter.region
                        session.filter = FilmFilter()
                        session.filter.region = region
                        session.limit = 5
                    }
                        .buttonStyle(.bordered).frame(maxWidth: .infinity)
                }
                ForEach(Array(matches.prefix(session.limit))) { film in
                    HarbourFilmRow(film: film, region: session.filter.region, reason: reason(for: film),
                                   isFavorite: favorites.contains(film.id),
                                   open: { selectedFilm = film },
                                   toggleFavorite: { toggleFavorite(film.id) })
                }
                if session.limit < matches.count {
                    Button {
                        HarbourTheme.selection()
                        session.limit += 5
                    } label: {
                        Label("再显示 5 部 · 还有 \(matches.count - min(session.limit, matches.count)) 部", systemImage: "plus")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(HarbourTheme.card, in: Capsule())
                    }.buttonStyle(HarbourButtonStyle())
                }
                DisclosureGroup("数据来源与说明") {
                    HarbourFilmSources()
                        .padding(.top, 8)
                    Text("本地片库共 \(films.count) 部；筛选结果不代表全部上映影片。")
                        .font(.caption).foregroundStyle(HarbourTheme.secondary)
                    Text("版本 \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "开发版")（\(Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "—")）")
                        .font(.caption).foregroundStyle(HarbourTheme.secondary)
                }
                .font(.subheadline).padding(.vertical, 12)
            }
            .padding(20)
        }
        .background {
            LinearGradient(colors: [HarbourTheme.softBlue, HarbourTheme.background, HarbourTheme.card],
                           startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
        }
        .foregroundStyle(HarbourTheme.ink)
        .tint(HarbourTheme.accent)
        .navigationTitle("影视放松")
        .navigationBarTitleDisplayMode(.inline).harbourNavigationStyle()
        .searchable(text: $session.filter.query, prompt: Text("搜索中文或原始片名").foregroundColor(HarbourTheme.secondary))
        .onChange(of: session.filter.query) { _, _ in session.limit = 5 }
        .onChange(of: session.filter.region) { _, region in savedRegion = region }
        .onChange(of: firstBatchIDs) { _, ids in
            guard !isLoading, !ids.isEmpty else { return }
            if let data = try? JSONEncoder().encode(ids), let value = String(data:data,encoding:.utf8) {
                previousBatch = value
            }
        }
        .sheet(isPresented: $showingFilters) {
            HarbourFilmFilters(initial: session.filter, languages: Array(Set(films.map(\.language))).sorted()) { draft in
                session.filter = draft
                session.limit = 5
                HarbourTheme.selection()
            }
        }
        .sheet(item: $selectedFilm) { film in
            HarbourFilmDetail(film: film, region: session.filter.region, reason: reason(for: film),
                              isFavorite: favorites.contains(film.id),
                              toggleFavorite: { toggleFavorite(film.id) })
        }
        .task {
            guard !loaded else { return }
            loaded = true
            session.filter.region = savedRegion
            let prior = (try? JSONDecoder().decode([Int].self, from:Data(previousBatch.utf8))) ?? []
            do {
                guard let url = Bundle.main.url(forResource: "films", withExtension: "json") else {
                    throw CocoaError(.fileNoSuchFile)
                }
                films = try JSONDecoder().decode([Film].self, from: Data(contentsOf: url))
                session.refresh(films, avoiding: prior, resetFilters: true)
            } catch {
                self.error = "目录读取失败：\(error.localizedDescription)"
            }
            isLoading = false
        }
    }

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("留一点时间，给好故事", systemImage: "water.waves")
                .font(.caption.weight(.medium)).foregroundStyle(HarbourTheme.accent)
            Text("今晚，想看点什么？")
                .font(.system(.title2, design: .rounded, weight: .bold))
            Text("从一部电影开始，慢慢挑选你的今晚。")
                .font(.subheadline).foregroundStyle(HarbourTheme.secondary)
        }.padding(.vertical, 4)
    }

    private var quickFilters: some View {
        VStack(alignment: .leading, spacing: 12) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    quickChip("全部", icon: "square.grid.2x2", index: 0)
                    quickChip("轻松喜剧", icon: "face.smiling", index: 1)
                    quickChip("我的收藏", icon: "bookmark", index: 2)
                }.padding(.vertical, 3)
            }
            Button {
                HarbourTheme.selection()
                showingFilters = true
            } label: {
                HStack {
                    Label(activeFilterCount == 0 ? "详细筛选" : "详细筛选 · \(activeFilterCount) 项", systemImage: "slider.horizontal.3")
                    Spacer()
                    Image(systemName: "chevron.down").font(.caption)
                }.font(.subheadline).padding(.vertical, 8)
            }.buttonStyle(HarbourButtonStyle())
        }
    }

    private var regionSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            Menu {
                Picker("观看地区", selection: Binding(
                    get: { session.filter.region },
                    set: { session.selectRegion($0); HarbourTheme.selection() }
                )) {
                    ForEach(HarbourFilmCopy.regions, id: \.0) { item in
                        Text(item.1).tag(item.0)
                    }
                }
            } label: {
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Label("当前观看地区", systemImage: "globe.asia.australia")
                            .font(.subheadline).foregroundStyle(HarbourTheme.secondary)
                        Text(HarbourFilmCopy.regionName(session.filter.region))
                            .font(.title3.weight(.semibold)).foregroundStyle(HarbourTheme.ink)
                    }
                    Spacer(minLength: 8)
                    Label("切换地区", systemImage: "chevron.up.chevron.down")
                        .font(.subheadline.weight(.semibold)).foregroundStyle(HarbourTheme.accent)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .padding(16)
                .background(HarbourTheme.card, in: RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(HarbourTheme.accent.opacity(0.2)))
            }
            .buttonStyle(HarbourButtonStyle())
            .accessibilityLabel("当前观看地区")
            .accessibilityValue(HarbourFilmCopy.regionName(session.filter.region))
            .accessibilityHint("切换地区，更新影片卡片中的平台记录；保留其他筛选")
            .accessibilityIdentifier("film.region-selector")
            Text("片源记录按此地区显示；记录可能缺失或过时，请向平台确认。")
                .font(.footnote).foregroundStyle(HarbourTheme.secondary)
        }
    }

    private func quickChip(_ title: String, icon: String, index: Int) -> some View {
        let selected = quickSelection == index
        return Button {
            var next = FilmFilter()
            next.query = session.filter.query
            next.region = session.filter.region
            if index == 1 { next.genre = 35; next.excludeIntense = true }
            if index == 2 { next.favoritesOnly = true }
            session.filter = next
            session.limit = 5
            HarbourTheme.selection()
        } label: {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(.medium)).padding(.horizontal, 16).padding(.vertical, 11)
                .foregroundStyle(selected ? HarbourTheme.card : HarbourTheme.ink)
                .background(selected ? HarbourTheme.accent : HarbourTheme.card, in: Capsule())
        }
        .buttonStyle(HarbourButtonStyle())
        .accessibilityAddTraits(selected ? [.isSelected] : [])
    }

    private func reason(for film: Film) -> String {
        var parts: [String] = []
        if let genre = session.filter.genre {
            parts.append("匹配\(HarbourFilmCopy.genres.first { $0.0 == genre }?.1 ?? "所选")类型")
        }
        if session.filter.excludeIntense { parts.append("未标注恐怖、惊悚或战争类型") }
        if session.filter.language != nil { parts.append("符合所选原始语言") }
        if session.filter.availableOnly { parts.append("所选地区有平台记录") }
        if session.filter.favoritesOnly { parts.append("来自你的收藏") }
        return parts.isEmpty ? (session.filter.query.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty
            ? "探索本地片库 · 本次探索顺序" : "片名搜索 · 按 TMDB 评分排序") : parts.joined(separator: "；")
    }

    private func toggleFavorite(_ id: Int) {
        var next = favorites
        let adding = !next.contains(id)
        if adding { next.insert(id) } else { next.remove(id) }
        if let data = try? JSONEncoder().encode(next.sorted()),
           let value = String(data: data, encoding: .utf8) {
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.18)) { savedIDs = value }
            if adding { HarbourTheme.success() } else { HarbourTheme.selection() }
        }
    }
}

private enum HarbourFilmCopy {
    static let genres = [(35, "喜剧"), (16, "动画"), (10751, "家庭"), (12, "冒险"), (18, "剧情"), (10749, "爱情")]
    static let regions = FilmProviderSummary.regions
    static func regionName(_ code: String) -> String { FilmProviderSummary.regionName(code) }
    static func languageName(_ code: String) -> String {
        let names = ["zh": "普通话", "cn": "粤语", "en": "英语", "ja": "日语", "ko": "韩语", "fr": "法语", "es": "西班牙语", "hi": "印地语"]
        return names[code] ?? Locale(identifier: "zh_CN").localizedString(forLanguageCode: code) ?? code
    }
}

private struct HarbourFilmFilters: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft: FilmFilter
    let languages: [String]
    let apply: (FilmFilter) -> Void

    init(initial: FilmFilter, languages: [String], apply: @escaping (FilmFilter) -> Void) {
        _draft = State(initialValue: initial)
        self.languages = languages
        self.apply = apply
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("影片类型", selection: $draft.genre) {
                        Text("全部").tag(nil as Int?)
                        ForEach(HarbourFilmCopy.genres, id: \.0) { item in
                            Text(item.1).tag(Optional(item.0))
                        }
                    }
                    Picker("原始语言", selection: $draft.language) {
                        Text("不限").tag(nil as String?)
                        ForEach(languages, id: \.self) { code in
                            Text(HarbourFilmCopy.languageName(code)).tag(Optional(code))
                        }
                    }
                    Toggle("避开恐怖、惊悚与战争类型", isOn: $draft.excludeIntense)
                    Toggle("只看我的收藏", isOn: $draft.favoritesOnly)
                } header: {
                    Text("影片偏好").foregroundStyle(HarbourTheme.ink)
                }
                .listRowBackground(HarbourTheme.card)
                Section {
                    Picker("观看地区", selection: $draft.region) {
                        ForEach(HarbourFilmCopy.regions, id: \.0) { item in Text(item.1).tag(item.0) }
                    }
                    Toggle("仅显示有片源记录的影片", isOn: $draft.availableOnly)
                } header: { Text("观看平台").foregroundStyle(HarbourTheme.ink) } footer: {
                    Text("平台记录可能缺失或过时；有记录不保证当前可播放。类型过滤不能保证避开所有敏感内容。")
                        .foregroundStyle(HarbourTheme.secondary)
                }
                .listRowBackground(HarbourTheme.card)
                Section {
                    Button("重置筛选（保留地区）") {
                        draft.resetPreferences()
                    }
                    .foregroundStyle(HarbourTheme.accent)
                } footer: {
                    Text("重置会保留观看地区和片名搜索。点击“应用”后才会更新结果；取消或下滑关闭会放弃本次修改。")
                        .foregroundStyle(HarbourTheme.secondary)
                }
                .listRowBackground(HarbourTheme.softBlue)
            }
            .scrollContentBackground(.hidden).background(HarbourTheme.background)
            .foregroundStyle(HarbourTheme.ink)
            .navigationTitle("筛选影片").navigationBarTitleDisplayMode(.inline).harbourNavigationStyle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("应用") { apply(draft); dismiss() }.fontWeight(.semibold)
                }
            }
        }.tint(HarbourTheme.accent).presentationDragIndicator(.visible)
    }
}

private struct HarbourFilmPoster: View {
    let path: String?
    private var url: URL? {
        guard let path, path.hasPrefix("/"), !path.hasPrefix("//"), path.count > 1 else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w342" + path)
    }
    var body: some View {
        AsyncImage(url: url) { phase in
            if let image = phase.image {
                image.resizable().scaledToFill()
            } else {
                ZStack {
                    LinearGradient(colors: [HarbourTheme.softBlue, HarbourTheme.background],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                    VStack(spacing: 6) {
                        Image(systemName: "film").font(.title2)
                        Text("暂无海报").font(.caption2)
                    }.foregroundStyle(HarbourTheme.secondary)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

private struct HarbourFilmBookmark: View {
    let title: String
    let isFavorite: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: isFavorite ? "bookmark.fill" : "bookmark").font(.body.weight(.semibold))
                Text(isFavorite ? "已收藏" : "收藏").font(.caption2)
            }
            .foregroundStyle(HarbourTheme.accent)
            .padding(8).frame(minWidth: 48, minHeight: 52)
            .background(isFavorite ? HarbourTheme.softBlue : HarbourTheme.background, in: RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(HarbourButtonStyle())
        .accessibilityLabel(isFavorite ? "取消收藏 \(title)" : "收藏 \(title)")
        .accessibilityValue(isFavorite ? "已收藏" : "未收藏")
    }
}

private struct HarbourFilmRow: View {
    let film: Film
    let region: String
    let reason: String
    let isFavorite: Bool
    let open: () -> Void
    let toggleFavorite: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    private var providerSummary: FilmProviderSummary { FilmProviderSummary(film: film, region: region) }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Button(action: open) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: 12) {
                        poster
                        summary.frame(minWidth: 120, maxWidth: .infinity, alignment: .leading)
                    }
                    VStack(alignment: .leading, spacing: 12) { poster; summary }
                }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
            }
            .buttonStyle(HarbourButtonStyle())
            .accessibilityHint("打开剧情简介、观看平台和来源说明")
            HarbourFilmBookmark(title: film.title, isFavorite: isFavorite, action: toggleFavorite)
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(HarbourTheme.card, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(HarbourTheme.accent.opacity(0.07)))
        .shadow(color: HarbourTheme.ink.opacity(0.04), radius: 10, x: 0, y: 4)
    }
    private var poster: some View {
        HarbourFilmPoster(path: film.posterPath)
            .frame(width: typeSize.isAccessibilitySize ? 70 : 82, height: typeSize.isAccessibilitySize ? 105 : 123)
            .clipped().clipShape(RoundedRectangle(cornerRadius: 12))
    }
    private var summary: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(film.title).font(.headline).foregroundStyle(HarbourTheme.ink).lineLimit(2)
            if let original = film.originalTitle, original != film.title, !original.isEmpty {
                Text(original).font(.caption).foregroundStyle(HarbourTheme.secondary).lineLimit(1)
            }
            Text(film.releaseDate.flatMap { $0.isEmpty ? nil : $0 } ?? "上映日期未收录")
                .font(.caption).foregroundStyle(HarbourTheme.secondary).lineLimit(1)
            Label("\(film.rating, specifier: "%.1f") / 10", systemImage: "star.fill")
                .font(.caption.weight(.semibold)).foregroundStyle(HarbourTheme.accent).lineLimit(1)
                .accessibilityLabel("TMDB 评分 \(film.rating, specifier: "%.1f")，满分十分")
            VStack(alignment: .leading, spacing: 5) {
                Label(providerSummary.statusText,
                      systemImage: providerSummary.hasRecords ? "list.bullet.rectangle" : "questionmark.circle")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(providerSummary.hasRecords ? HarbourTheme.accent : HarbourTheme.ink)
                if let platforms = providerSummary.platformText {
                    Text(platforms).font(.footnote).foregroundStyle(HarbourTheme.ink)
                }
                Text(providerSummary.caveat).font(.footnote).foregroundStyle(HarbourTheme.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            Text(reason).font(.caption).foregroundStyle(HarbourTheme.secondary).lineLimit(2)
        }.multilineTextAlignment(.leading)
    }
}

private struct HarbourFilmDetail: View {
    @Environment(\.dismiss) private var dismiss
    let film: Film
    let region: String
    let reason: String
    let isFavorite: Bool
    let toggleFavorite: () -> Void
    private var providerSummary: FilmProviderSummary { FilmProviderSummary(film: film, region: region) }
    private var watchURL: URL? {
        guard let link = film.watch[providerSummary.regionCode], let url = URL(string: link),
              url.scheme == "https", let host = url.host, !host.isEmpty else { return nil }
        return url
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(alignment: .top, spacing: 16) {
                        HarbourFilmPoster(path: film.posterPath).frame(width: 100, height: 150)
                            .clipped().clipShape(RoundedRectangle(cornerRadius: 16))
                        Spacer(minLength: 0)
                        HarbourFilmBookmark(title: film.title, isFavorite: isFavorite, action: toggleFavorite)
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        Text(film.title).font(.title2.bold())
                        if let original = film.originalTitle, original != film.title, !original.isEmpty {
                            Text(original).font(.subheadline).foregroundStyle(HarbourTheme.secondary)
                        }
                        Text("上映日期：\(film.releaseDate.flatMap { $0.isEmpty ? nil : $0 } ?? "未收录")")
                        Text("原始语言：\(HarbourFilmCopy.languageName(film.language))")
                        Label("TMDB 评分 \(film.rating, specifier: "%.1f") / 10", systemImage: "star.fill")
                            .foregroundStyle(HarbourTheme.accent)
                    }
                    availability
                    HarbourCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("为什么出现在这里").font(.headline)
                            Text(reason)
                            Text("依据片库类型、筛选条件与评分展示，不代表情绪改善或减压效果。")
                                .font(.caption).foregroundStyle(HarbourTheme.secondary)
                        }
                    }
                    HarbourCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("剧情简介").font(.headline)
                            Text(film.overview.isEmpty ? "片库暂未收录剧情简介。" : film.overview)
                                .textSelection(.enabled)
                        }
                    }
                    HarbourCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("数据来源与说明").font(.headline)
                            Link("查看影片资料 · TMDB", destination: URL(string: "https://www.themoviedb.org/movie/\(film.id)")!)
                            HarbourFilmSources()
                        }
                    }
                }.padding(20).frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(HarbourTheme.background).foregroundStyle(HarbourTheme.ink)
            .navigationTitle("影片详情").navigationBarTitleDisplayMode(.inline).harbourNavigationStyle()
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("完成") { dismiss() } } }
        }.tint(HarbourTheme.accent).presentationDragIndicator(.visible)
    }

    private var availability: some View {
        HarbourCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("观看平台 · \(HarbourFilmCopy.regionName(region))").font(.headline)
                Text(providerSummary.statusText).font(.subheadline.weight(.semibold))
                if let names = providerSummary.platformText { Text(names) }
                Text(providerSummary.caveat).font(.footnote).foregroundStyle(HarbourTheme.secondary)
                if let url = watchURL {
                    Link(destination: url) {
                        Label("确认观看平台与价格", systemImage: "arrow.up.right.square")
                            .padding(.vertical, 8)
                    }
                } else {
                    Text("暂无可用的 HTTPS 片源链接，请自行向平台确认。")
                        .font(.caption).foregroundStyle(HarbourTheme.secondary)
                }
                Text("平台信息来自 JustWatch，经 TMDB 提供。当前片库未提供可核验的更新时间；记录可能缺失或过时，地区、订阅与费用也会变化。请以链接页面和平台当前信息为准。")
                    .font(.caption).foregroundStyle(HarbourTheme.secondary)
            }
        }
    }
}

private struct HarbourFilmSources: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("影片元数据与海报来自 TMDB；观看平台数据来自 JustWatch，经 TMDB 提供。本产品未获 TMDB 背书。")
            Text("本地目录与平台记录可能缺失或过时，请确认当前片源、地区与费用。类型匹配不代表减压效果，也不能保证避开所有敏感内容。")
        }.font(.caption).foregroundStyle(HarbourTheme.secondary).fixedSize(horizontal: false, vertical: true)
    }
}
