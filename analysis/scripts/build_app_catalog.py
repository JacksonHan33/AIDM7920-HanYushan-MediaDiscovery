"""Build offline iOS catalog from Phase 1 archive, preserving source facts."""
import json
from pathlib import Path
root = Path(__file__).resolve().parents[2]
rows = json.loads((root / 'data/pilot/tmdb_market_200.json').read_text())
expanded = root / 'data/phase2/tmdb_catalog.json'
merged = {m['id']: m for m in rows}
if expanded.exists():
    for movie in json.loads(expanded.read_text()):
        previous = merged.get(movie['id'], {})
        movie['region_providers'] = {**previous.get('region_providers', {}), **movie.get('region_providers', {})}
        merged[movie['id']] = movie
rows = list(merged.values())
output = []
for movie in rows:
    regions = movie.get('region_providers', {})
    output.append(dict(id=movie['id'], title=movie['title'], overview=movie.get('overview', ''), genres=movie.get('genre_ids', []), language=movie.get('original_language', ''), rating=movie.get('vote_average', 0), watch={r: p['link'] for r,p in regions.items() if p.get('link', '').startswith('https://')}, providers={r: sorted({v['provider_name'] for mode in ('flatrate','rent','buy','free','ads') for v in p.get(mode, [])}) for r,p in regions.items()}))
    output[-1]['originalTitle'] = movie.get('original_title', movie['title'])
    output[-1]['releaseDate'] = movie.get('release_date', '')
    output[-1]['posterPath'] = movie.get('poster_path')
target = root / 'product/ios/MoodCheck/films.json'
target.write_text(json.dumps(output, ensure_ascii=False, indent=2) + '\n')
print(f'Generated {len(output)} catalog entries')
