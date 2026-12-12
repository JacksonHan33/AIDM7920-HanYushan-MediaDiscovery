"""Reproducible descriptive audit of the exact bundled Phase2 catalog (offline)."""
import argparse
import csv
import hashlib
import json
import math
import statistics
from collections import Counter
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REGIONS = {'US':'United States', 'GB':'United Kingdom', 'HK':'Hong Kong', 'JP':'Japan', 'CN':'Mainland China'}
LANGUAGES = {'en':'English','zh':'Chinese (zh)','cn':'Cantonese (legacy cn)','ja':'Japanese','ko':'Korean','fr':'French','es':'Spanish','hi':'Hindi'}
GENRES = {28:'Action',12:'Adventure',16:'Animation',35:'Comedy',80:'Crime',99:'Documentary',18:'Drama',10751:'Family',14:'Fantasy',36:'History',27:'Horror',10402:'Music',9648:'Mystery',10749:'Romance',878:'Science fiction',10770:'TV movie',53:'Thriller',10752:'War',37:'Western'}
MODES = ('flatrate','rent','buy','free','ads')

def has_provider(providers, region):
    return bool(providers.get(region) or [])

def rated(score, votes):
    return isinstance(score, (int,float)) and math.isfinite(score) and 0 <= score <= 10 and type(votes) is int and votes > 0

def summarize(values):
    values=sorted(values)
    if not values:return {'n':0}
    q1,q2,q3=statistics.quantiles(values,n=4,method='inclusive') if len(values)>1 else (values[0],)*3
    return {'n':len(values),'mean':statistics.mean(values),'sd_sample':statistics.stdev(values) if len(values)>1 else None,'median':statistics.median(values),'q1':q1,'q3':q3,'iqr':q3-q1,'min':min(values),'max':max(values)}

def write_csv(path, rows, fields=None):
    rows=list(rows)
    fields=fields or (list(rows[0]) if rows else [])
    with path.open('w',encoding='utf-8-sig',newline='') as f:
        writer=csv.DictWriter(f,fieldnames=fields);writer.writeheader();writer.writerows(rows)

def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()

def reconstruct(legacy, expansion):
    merged={m['id']:dict(m) for m in legacy}
    for movie in expansion:
        new=dict(movie)
        new['region_providers']={**merged.get(movie['id'],{}).get('region_providers',{}),**movie.get('region_providers',{})}
        merged[movie['id']]=new
    result={}
    for key,m in merged.items():
        regions=m.get('region_providers',{})
        result[key]={'id':key,'title':m['title'],'overview':m.get('overview',''),'genres':m.get('genre_ids',[]),'language':m.get('original_language',''),'rating':m.get('vote_average',0),'watch':{r:p['link'] for r,p in regions.items() if p.get('link','').startswith('https://')},'providers':{r:sorted({v['provider_name'] for mode in MODES for v in p.get(mode,[])}) for r,p in regions.items()},'originalTitle':m.get('original_title',m['title']),'releaseDate':m.get('release_date',''),'posterPath':m.get('poster_path')}
    return merged,result

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output',type=Path,default=ROOT/'analysis/phase2_catalog')
    parser.add_argument('--as-of',default='2026-12-12')
    args=parser.parse_args();as_of=date.fromisoformat(args.as_of)
    out=args.output;tables=out/'tables';tables.mkdir(parents=True,exist_ok=True)
    paths={'legacy':'data/pilot/tmdb_market_200.json','expansion':'data/phase2/tmdb_catalog.json','acquisition_manifest':'data/phase2/tmdb_catalog.manifest.json','bundle':'product/ios/MoodCheck/films.json'}
    data={k:json.loads((ROOT/v).read_text()) for k,v in paths.items()}
    legacy,expanded,bundle=data['legacy'],data['expansion'],data['bundle']
    for label,rows in [('legacy',legacy),('expansion',expanded),('bundle',bundle)]:
        assert len(rows)==len({r['id'] for r in rows}),f'Duplicates in {label}'
        assert all(type(r['id']) is int and r['id']>0 for r in rows),f'Invalid IDs in {label}'
    merged,expected=reconstruct(legacy,expanded)
    assert set(expected)=={r['id'] for r in bundle},'Merge/bundle IDs differ'
    assert all(expected[r['id']]==r for r in bundle),'Bundle differs from documented source merge'
    old_ids={r['id'] for r in legacy};new_ids={r['id'] for r in expanded};n=len(bundle)
    provider_subset={r['id'] for r in bundle if any(r['providers'].values())}
    assert provider_subset <= old_ids,'Unexpected provider provenance'
    normalized=[];long=[]
    missing=Counter();invalid=Counter();future=0
    for film in bundle:
        source=merged[film['id']];votes=source.get('vote_count');score=film['rating']
        for field in ['title','overview','originalTitle','releaseDate','posterPath','language','genres']:
            if not film.get(field) or (isinstance(film.get(field),str) and not film[field].strip()):missing[field]+=1
        try:
            release=date.fromisoformat(film['releaseDate']);future+=release>as_of
        except (ValueError,TypeError):invalid['release_date']+=1
        if not isinstance(score,(int,float)) or not math.isfinite(score) or not 0<=score<=10:invalid['rating']+=1
        if type(votes) is not int or votes<0:invalid['vote_count']+=1
        language=film['language']
        row={'tmdb_id':film['id'],'title':film['title'],'original_title':film['originalTitle'],'language_raw':language,'language_normalized':'yue' if language=='cn' else language,'genre_ids':'|'.join(map(str,film['genres'])),'rating':score,'vote_count':votes,'rating_observed':int(rated(score,votes)),'overview_present':int(bool((film['overview'] or '').strip())),'poster_present':int(bool(film['posterPath'])),'release_date':film['releaseDate'],'in_legacy':int(film['id'] in old_ids),'in_expansion':int(film['id'] in new_ids),'provider_record_any':int(film['id'] in provider_subset)}
        for region in REGIONS:
            providers=film['providers'].get(region) or []
            row['provider_'+region]=int(bool(providers))
            long.append({'tmdb_id':film['id'],'region':region,'historical_provider_subset':int(film['id'] in old_ids),'region_entry_present':int(region in film['providers']),'provider_record_positive':int(bool(providers)),'unique_provider_names':len(set(providers)),'watch_link_present':int(bool(film['watch'].get(region))),'record_state':'positive_record' if providers else 'unknown_no_positive_record'})
        normalized.append(row)
    lang=[]
    for language,count in Counter(f['language'] for f in bundle).most_common():
        lang.append({'language_raw':language,'language_normalized':'yue' if language=='cn' else language,'label':LANGUAGES.get(language,language),'titles':count,'catalog_denominator':n,'catalog_percent':100*count/n,'with_provider_record':sum(r['provider_record_any'] for r in normalized if r['language_raw']==language)})
    genres=[]
    for genre,count in Counter(g for f in bundle for g in set(f['genres'])).most_common():
        genres.append({'genre_id':genre,'genre_label':GENRES.get(genre,str(genre)),'titles':count,'catalog_denominator':n,'catalog_percent':100*count/n,'multi_label':True})
    regions=[]
    for region,label in REGIONS.items():
        positives=sum(has_provider(f['providers'],region) for f in bundle)
        regions.append({'region':region,'region_label':label,'positive_titles':positives,'full_catalog_denominator':n,'full_catalog_percent':100*positives/n,'historical_subset_denominator':len(old_ids),'historical_subset_percent':100*positives/len(old_ids),'missing_is_unavailable':False})
    missing_rows=[{'field':field,'missing_titles':missing[field],'catalog_denominator':n,'missing_percent':100*missing[field]/n} for field in ['title','originalTitle','overview','releaseDate','posterPath','language','genres']]
    observed=[r['rating'] for r in normalized if r['rating_observed']]
    higher_vote=[r['rating'] for r in normalized if r['rating_observed'] and r['vote_count']>=50]
    stats={'as_of':args.as_of,'unit':'unique TMDB movie ID in archived bundle','analysis_mode':'descriptive/exploratory retrospective audit','sample_flow':{'legacy_unique':len(legacy),'expansion_api_rows':data['acquisition_manifest']['retrieved_rows'],'expansion_unique':len(expanded),'expansion_duplicate_rows_removed':data['acquisition_manifest']['retrieved_rows']-len(expanded),'overlap_ids':len(old_ids&new_ids),'legacy_only':len(old_ids-new_ids),'new_to_legacy':len(new_ids-old_ids),'bundle_unique':n,'bundle_reconstruction_exact':True},'provider_scope':{'with_positive_record':len(provider_subset),'no_positive_record':n-len(provider_subset),'positive_percent':100*len(provider_subset)/n,'new_titles_provider_enrichment_requested':data['acquisition_manifest']['providers_requested']},'language':lang,'genre_multi_label':genres,'region':regions,'missing':missing_rows,'invalid':dict(invalid),'release_after_as_of':int(future),'rating':{'all_recorded_numeric_including_unrated':summarize([r['rating'] for r in normalized]),'rated_only':summarize(observed),'sensitivity_votes_ge_50':summarize(higher_vote),'unrated_zero_vote_titles':sum(r['vote_count']==0 for r in normalized),'fewer_than_10_votes':sum(r['vote_count']<10 for r in normalized),'fewer_than_50_votes':sum(r['vote_count']<50 for r in normalized),'high_score_ge_9':sum(r['rating']>=9 for r in normalized),'high_score_ge_9_and_votes_lt_10':sum(r['rating']>=9 and r['vote_count']<10 for r in normalized)},'not_collected':['production_country','runtime_minutes','age_classification','validated_mood_label','personal_preference','current_playability'],'limitations':['Convenience/popularity and quota selected cohorts, not a probability sample','Legacy subset retained only titles with entries in at least two selected regions; provider coverage is selected upward','Provider archive and metadata snapshots have different dates; no real-time availability check','No positive provider record means unknown, not unavailable','Original language is not production country; legacy cn is analyzed as Cantonese/yue without altering source','Genres are not validated emotion or therapeutic labels','No catalog inferential p values, confidence intervals or profitability/efficacy conclusions are justified']}
    write_csv(tables/'catalog.csv',normalized);write_csv(tables/'title_region.csv',long);write_csv(tables/'languages.csv',lang);write_csv(tables/'genres.csv',genres);write_csv(tables/'regions.csv',regions);write_csv(tables/'missingness.csv',missing_rows)
    (out/'audit.json').write_text(json.dumps(stats,ensure_ascii=False,indent=2)+'\n')
    provenance={'input_files':[{'path':v,'sha256':sha(ROOT/v),'bytes':(ROOT/v).stat().st_size} for v in paths.values()],'script':{'path':str(Path(__file__).relative_to(ROOT)),'sha256':sha(Path(__file__))},'acquisition_retrieved_at_utc':data['acquisition_manifest']['retrieved_at_utc'],'acquisition':data['acquisition_manifest'],'merge_rule':'Expanded metadata wins by TMDB ID; provider dictionaries merge legacy then expansion; exact equality to bundle asserted','legacy_sampling_rule':'data-scripts/expand_pilot.py kept titles with provider-region entries in >=2 of US,GB,HK,CN,JP','legacy_exact_retrieval_time':'not present in input records; no date imputed','immutability':'All input JSON files read only; original Phase1 results and tags preserved'}
    (out/'provenance.json').write_text(json.dumps(provenance,ensure_ascii=False,indent=2)+'\n')
    print(json.dumps({'flow':stats['sample_flow'],'provider_scope':stats['provider_scope'],'missing':missing_rows,'rating':stats['rating']},ensure_ascii=False,indent=2))

if __name__=='__main__':main()
