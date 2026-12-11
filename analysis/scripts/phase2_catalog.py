"""Describe archived TMDB coverage; never infer therapeutic effects."""
import json
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
source = ROOT / 'data/pilot/tmdb_market_200.json'
rows = json.loads(source.read_text())
unique = {r['id']: r for r in rows}
genres = Counter(g for r in unique.values() for g in r.get('genre_ids', []))
regions = sorted({region for r in unique.values() for region in r.get('region_providers', {})})
coverage = {}
for region in regions:
    available = sum(any(r.get('region_providers', {}).get(region, {}).get(mode) for mode in ('flatrate', 'rent', 'buy', 'free', 'ads')) for r in unique.values())
    coverage[region] = {'titles_with_provider': available, 'titles_total': len(unique), 'proportion': available / len(unique)}
result = {'source': str(source.relative_to(ROOT)), 'retrieved_records': len(rows), 'unique_titles': len(unique), 'duplicate_records': len(rows)-len(unique), 'genre_counts_multi_label': dict(genres), 'regional_coverage': coverage, 'limitations': ['Archived convenience sample, not global market share', 'Missing providers do not establish unavailability', 'Genre is not a validated mood/therapeutic label', 'No population inference or significance test is warranted for this descriptive catalog audit']}
out = ROOT / 'analysis/results/phase2_catalog_audit.json'
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(json.dumps(result, indent=2) + '\n')
print(json.dumps(result, indent=2))
