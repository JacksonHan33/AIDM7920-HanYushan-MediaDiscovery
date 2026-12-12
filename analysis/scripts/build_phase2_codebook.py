"""Author rule-based data dictionaries and an inspectable workbook input bundle."""
import csv
import json
from pathlib import Path

ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'analysis/phase2_catalog'
FIELDS=['dataset','variable','scale_type','coding_or_unit','missing_rule','source_and_derivation','app_or_analysis_use']
rows=[]
def add(dataset,var,scale,coding,missing,source,use):
 rows.append(dict(zip(FIELDS,[dataset,var,scale,coding,missing,source,use])))

add('catalog.csv','tmdb_id','nominal identifier','Positive TMDB movie integer; unique unit','Reject missing/duplicate/nonpositive ID','films.json id; reconciled to raw archive ID','Join/archive reproducibility; not a numeric predictor')
for variable,source in [('title','title'),('original_title','originalTitle')]:
 add('catalog.csv',variable,'text', 'Source display/original title; preserve Unicode','Blank counted, not silently replaced',f'films.json {source}','Display and title search; text language does not establish production country')
add('catalog.csv','language_raw','nominal','en English; zh Chinese; cn legacy Cantonese; ja Japanese; ko Korean; fr French; es Spanish; hi Hindi','Blank counted as missing','films.json language / raw original_language','Original-language filter; not user nationality or production country')
add('catalog.csv','language_normalized','nominal','cn -> yue for Cantonese; other values unchanged','No inference for blank/unknown code','Deterministic normalization of language_raw; source and app untouched','Analysis-only labels and grouping')
add('catalog.csv','genre_ids','multi-label nominal','Pipe-separated TMDB IDs; see genre lookup','Empty list counted missing; do not assign an emotion','films.json genres; count each distinct genre once per title','Genre filter; percentages use all titles and may sum above100%')
add('catalog.csv','rating','numeric snapshot,0-10','TMDB vote_average; not a participant response','Zero with zero votes is unrated; use rating_observed','films.json rating, expansion metadata overrides legacy on overlap','Descriptive distribution; not wellbeing effect or validated quality')
add('catalog.csv','vote_count','nonnegative count','Number of TMDB votes at metadata snapshot','Missing/invalid count flagged; zero is a valid count','Raw merged vote_count; not included in app Film model','Rating reliability context and >=50-vote descriptive sensitivity')
add('catalog.csv','rating_observed','binary indicator','1 vote_count>0 and finite0<=rating<=10;0 otherwise','0 is unrated/invalid, not evidence of a disliked film','Deterministic rated() rule','Denominator for rated-only distribution')
for var,source in [('overview_present','nonblank overview'),('poster_present','nonempty posterPath')]:
 add('catalog.csv',var,'binary information flag','1 present;0 missing','0 counts as missing source information',f'films.json {source}','Coverage audit; poster flag is a path, not live download success')
add('catalog.csv','release_date','ISO calendar date','YYYY-MM-DD; compare to2026-12-12 audit date','Blank/invalid counted separately; do not invent date','films.json releaseDate','Display and future-date audit; not availability date')
for var,source in [('in_legacy','ID in data/pilot/tmdb_market_200.json'),('in_expansion','ID in data/phase2/tmdb_catalog.json')]:
 add('catalog.csv',var,'binary source flag','1 ID belongs to archive;0 not','No missing after ID reconciliation',source,'Sample flow, source provenance and overlap; flags may both equal1')
add('catalog.csv','provider_record_any','binary information flag','1 at least one nonempty provider list in any supported region;0 no positive record','0 is unknown/not enriched, never unavailable','films.json providers; union over regions','Historical provider-information coverage, not playable-title market share')
for region in ['US','GB','HK','JP','CN']:
 add('catalog.csv','provider_'+region,'binary region information flag','1 nonempty provider-name list for region;0 no positive record','0 unknown; never code it as cannot-watch','films.json providers.'+region,'Region-specific full-library coverage; retain exact title denominator')
for var,scale,coding,source,use in [
 ('region','nominal','US/GB/HK/JP/CN','Five app-supported region choices','Viewing region, not movie language or country of production'),
 ('historical_provider_subset','binary','1 ID belongs to legacy provider-enriched subset;0 not','Legacy ID membership','Alternative denominator189, explicitly selected by >=2-region rule'),
 ('region_entry_present','binary','1 dictionary key exists;0 absent','films.json providers keys','Information-presence check; not proof of actual playback'),
 ('provider_record_positive','binary','1 one or more source provider names;0 unknown','Nonempty provider list','Count records for each region'),
 ('unique_provider_names','count','Distinct provider names per title-region across five acquisition modes','Flattened names from flatrate/rent/buy/free/ads','Catalog metadata count; not subscription count or unique companies'),
 ('watch_link_present','binary','1 source HTTPS watch link present;0 no link','films.json watch','Link coverage, not proof link works or title streams today'),
 ('record_state','nominal','positive_record / unknown_no_positive_record','Derived from provider_record_positive','Expose unknown versus positive explicitly')]:
 add('title_region.csv',var,scale,coding,'Unknown retained; no statistical imputation',source,use)
add('title_region.csv','tmdb_id','nominal identifier','Foreign key to catalog.csv','No missing','Catalog ID repeated across five regions','Dependent title-region rows, not7500 independent films')
for var,coding,use in [('overview','UTF-8 text, possibly blank','Film synopsis'),('posterPath','TMDB image path or null','Network poster display'),('providers','Dictionary region -> provider-name array','Archived source-name display'),('watch','Dictionary region -> HTTPS URL','External source link')]:
 add('films.json',var,'source field',coding,'Blank/null/absent key preserved and counted','Existing app bundle field','App '+use+'; catalog.csv exports presence/coverage derivatives')
add('Phase1 survey','prototype_version','within-person nominal exposure','VibePick / MoodFlix; require two distinct valid labels for clean comparison','Same labels in both sections are unresolved, not silently reassigned','Two prototype-label columns in supplied CSV','Independent variable in earlier prototype comparison only')
for var,coding,source in [('transparency','1-7 ordinal single item','The system clearly explained why it recommended this title.'),('satisfaction','1-7 ordinal single item','How satisfied are you with the recommendation you picked?'),('trust','1-7 ordinal single item',"I trust this system’s recommendations.")]:
 add('Phase1 survey',var,'paired ordinal outcome',coding,'Complete valid numeric rating per actual prototype label',source,'Earlier UX dependent variable; not a validated Mood Harbour health scale')
add('Phase1 survey','time_to_first_pick','paired self-reported numeric outcome','Seconds as supplied; numeric parse rule documented; copied text may include units','Legacy rule numeric>0 in both sections; preserve unparsed strings for audit','Two time columns; not an instrumented native-app timer','Earlier behavioral proxy; not validated proof of prototype exposure or speed')
add('Phase1 survey','prototype_order','nominal covariate','VibePick-first / MoodFlix-first; observed counts, not proof of randomization','Unknown/same-label exposure flagged','First prototype-label column','Order/design caveat; no independently verified assignment log')
add('Phase1 survey','pain_point','single-choice nominal','Preserve actual response categories; numerator/31 responses','No manual theme recoding or inferred recruitment channel','Biggest-pain-point question','Design rationale for source information/filtering; convenience sample only')
add('Phase1 survey','preference','three-category nominal','VibePick / MoodFlix / Hard to say','Undecided is a real category, not missing','Comparative preference question','Counts9/11/11; no clear winner is not equivalence')
add('local app model (not analyzed)','mood','ordinal self-report','1 low;2 not good;3 calm;4 good;5 happy','User selected; no clinical classification','CheckIn.mood; ContentView labels','Personal reflection; actual device values excluded from this analysis')
for var in ['checkIn.stress','afterStress']:
 add('local app model (not analyzed)',var,'ordinal self-report','Integer0-10;0 none,10 very intense','User selected; no imputation','CheckIn/SessionRecord','Before/after reflection; uncontrolled single sessions cannot establish effectiveness')
add('local app model (not analyzed)','seconds','duration in seconds','Breathing activity saves60 seconds when complete','Incomplete activity not saved as completed','SessionRecord.seconds / BreathingTimeline','Function verification, not the5-minute published protocol')
add('local app model (not analyzed)','HR / HRV-SDNN','physiological historical measurement','Heart rate beats/min; SDNN milliseconds','Read authorization does not guarantee samples; timestamps retained locally','Apple HealthKit heartRate / heartRateVariabilitySDNN','Display historical measurement; not real-time stress diagnosis; SDNN differs from RMSSD')
OUT.mkdir(exist_ok=True)
with (OUT/'codebook.csv').open('w',encoding='utf-8-sig',newline='') as f:
 w=csv.DictWriter(f,fieldnames=FIELDS);w.writeheader();w.writerows(rows)
# Native JSON for a compact, formula-linked reader workbook.
with (OUT/'tables/catalog.csv').open(encoding='utf-8-sig') as f:
 r=list(csv.DictReader(f))
headers=list(r[0]);numeric=[h for h in headers if h not in ['title','original_title','language_raw','language_normalized','genre_ids','release_date']]
for row in r:
 for h in numeric:row[h]=float(row[h]) if h=='rating' else int(row[h])
audit=json.loads((OUT/'audit.json').read_text())
(OUT/'workbook-input.json').write_text(json.dumps({'catalog_headers':headers,'catalog_rows':[[v.get(h) for h in headers] for v in r],'codebook_headers':FIELDS,'codebook_rows':[[v[h] for h in FIELDS] for v in rows],'audit':audit},ensure_ascii=False)+'\n')
print('Codebook variables:',len(rows),'catalog rows:',len(r))
