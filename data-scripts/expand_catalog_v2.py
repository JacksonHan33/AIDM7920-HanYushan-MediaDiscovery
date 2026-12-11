"""Acquire a multilingual TMDB catalog without modifying Phase 1 raw data.

TMDB_API_KEY or TMDB_READ_TOKEN must be in the environment. Never printed.
No secrets are bundled in iOS. Run locally after checking TMDB terms.
"""
import argparse
import json
import os
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BASE = 'https://api.themoviedb.org/3'

def unique_movies(rows):
    seen, output = set(), []
    for row in rows:
        movie_id = row.get('id')
        if type(movie_id) is not int or movie_id <= 0 or movie_id in seen or row.get('adult'):
            continue
        seen.add(movie_id)
        output.append(row)
    return output

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--pages', type=int, default=10, choices=range(1, 51), metavar='1..50')
    parser.add_argument('--providers', action='store_true', help='Fetch current provider records, one request per title')
    args = parser.parse_args()
    key, token = os.environ.get('TMDB_API_KEY'), os.environ.get('TMDB_READ_TOKEN')
    if not key and not token:
        raise SystemExit('Missing TMDB credentials. Set TMDB_API_KEY or TMDB_READ_TOKEN locally; do not paste secrets into chat.')
    def get(path, **params):
        params.setdefault('language', 'zh-CN')
        if not token:
            params['api_key'] = key
        headers = {'Accept': 'application/json'}
        if token:
            headers['Authorization'] = 'Bearer ' + token
        request = urllib.request.Request(BASE + path + '?' + urllib.parse.urlencode(params), headers=headers)
        for attempt in range(3):
            try:
                with urllib.request.urlopen(request, timeout=25) as response:
                    data = json.load(response)
                time.sleep(0.25)
                return data
            except urllib.error.HTTPError as exc:
                if exc.code in (429, 500, 502, 503, 504) and attempt < 2:
                    time.sleep(2 ** attempt)
                    continue
                raise RuntimeError(f'TMDB HTTP {exc.code} at {path}; no credential details logged') from None
            except (urllib.error.URLError, TimeoutError):
                if attempt == 2:
                    raise RuntimeError(f'TMDB network failure at {path}; rerun later') from None
                time.sleep(2 ** attempt)
    rows, cohorts = [], []
    # Language cohorts avoid the English-heavy global-popularity-only sample.
    for language in ('zh', 'cn', 'en', 'ja', 'ko', 'fr', 'es'):
        for page in range(1, args.pages + 1):
            data = get('/discover/movie', with_original_language=language, include_adult='false', include_video='false', sort_by='popularity.desc', page=page)
            batch = data.get('results', [])
            rows.extend(batch)
            cohorts.append({'language': language, 'page': page, 'retrieved': len(batch)})
            print(f'{language} page {page}: {len(batch)} records', flush=True)
            if page >= data.get('total_pages', 0):
                break
    movies = unique_movies(rows)
    for index, movie in enumerate(movies):
        movie['region_providers'] = {}
        if args.providers:
            data = get(f"/movie/{movie['id']}/watch/providers")
            movie['region_providers'] = {r: p for r, p in data.get('results', {}).items() if r in ('CN','HK','US','GB','JP')}
            if (index + 1) % 25 == 0:
                print(f'Providers {index + 1}/{len(movies)}', flush=True)
    timestamp = datetime.now(timezone.utc).isoformat()
    output = ROOT / 'data/phase2/tmdb_catalog.json'
    output.parent.mkdir(parents=True, exist_ok=True)
    if output.exists():
        raise SystemExit('Output already exists; preserve it and choose a new acquisition version before rerunning.')
    output.write_text(json.dumps(movies, ensure_ascii=False, indent=2) + '\n')
    manifest = {'retrieved_at_utc': timestamp, 'source': BASE, 'display_language': 'zh-CN', 'cohorts': cohorts, 'retrieved_rows': len(rows), 'unique_movies': len(movies), 'providers_requested': args.providers, 'limitations': ['Popularity-selected language cohorts, not representative market sample', 'Language does not establish country', 'Missing provider record does not establish unavailability', 'No Douban data acquired']}
    output.with_suffix('.manifest.json').write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n')
    print(f'Saved {len(movies)} unique titles to {output.relative_to(ROOT)}')

if __name__ == '__main__':
    main()
