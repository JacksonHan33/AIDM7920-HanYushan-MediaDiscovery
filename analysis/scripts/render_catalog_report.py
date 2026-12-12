"""Create the navigable eight-page Phase2 supporting analysis report (ReportLab)."""
from pathlib import Path
import json
from xml.sax.saxutils import escape
from reportlab.platypus import BaseDocTemplate,PageTemplate,Frame,Paragraph,Spacer,Table,TableStyle,PageBreak,Image
from reportlab.lib import colors
from reportlab.lib.styles import getSampleStyleSheet,ParagraphStyle
from reportlab.lib.enums import TA_LEFT
from reportlab.lib.pagesizes import A4

ROOT=Path(__file__).resolve().parents[2];OUT=ROOT/'analysis/phase2_catalog'
a=json.loads((OUT/'audit.json').read_text());p1=json.loads((OUT/'phase1-reuse.json').read_text());refs=json.loads((OUT/'sources/references.json').read_text())
W,H=A4;NAVY=colors.HexColor('#193B57');BLUE=colors.HexColor('#216FA8');SLATE=colors.HexColor('#486178');PALE=colors.HexColor('#E8F3FA');WIDTH=W-100
styles=getSampleStyleSheet()
styles.add(ParagraphStyle(name='BodyMH',fontName='Helvetica',fontSize=9.5,leading=14,textColor=NAVY,spaceAfter=8))
styles.add(ParagraphStyle(name='SmallMH',parent=styles['BodyMH'],fontSize=8,leading=11,spaceAfter=5))
styles.add(ParagraphStyle(name='TitleMH',fontName='Helvetica-Bold',fontSize=25,leading=31,textColor=NAVY,spaceAfter=14))
styles.add(ParagraphStyle(name='HeadingMH',fontName='Helvetica-Bold',fontSize=18,leading=23,textColor=NAVY,spaceAfter=14))
styles.add(ParagraphStyle(name='SubMH',fontName='Helvetica-Bold',fontSize=11,leading=15,textColor=BLUE,spaceBefore=9,spaceAfter=7))
styles.add(ParagraphStyle(name='CellMH',parent=styles['SmallMH'],fontSize=8.1,leading=11,spaceAfter=0))
styles.add(ParagraphStyle(name='CellWhiteMH',parent=styles['CellMH'],textColor=colors.white,fontName='Helvetica-Bold'))
P=lambda text,small=False:Paragraph(text,styles['SmallMH' if small else 'BodyMH'])
def table(headers,rows,widths):
 content=[[Paragraph(escape(str(x)),styles['CellWhiteMH']) for x in headers]]
 content += [[Paragraph(escape(str(x)),styles['CellMH']) for x in row] for row in rows]
 t=Table(content,colWidths=widths,repeatRows=1,hAlign='LEFT')
 t.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,0),NAVY),('VALIGN',(0,0),(-1,-1),'TOP'),('LEFTPADDING',(0,0),(-1,-1),8),('RIGHTPADDING',(0,0),(-1,-1),8),('TOPPADDING',(0,0),(-1,-1),7),('BOTTOMPADDING',(0,0),(-1,-1),7),('ROWBACKGROUNDS',(0,1),(-1,-1),[colors.white,colors.HexColor('#F4F8FB')]),('LINEBELOW',(0,0),(-1,0),.4,colors.white)]))
 return t
class Report(BaseDocTemplate):
 def afterFlowable(self,f):
  if hasattr(f,'bookmark'):
   self.canv.bookmarkPage(f.bookmark);self.canv.addOutlineEntry(f.getPlainText(),f.bookmark,level=0,closed=False)

def page(canvas,doc):
 canvas.saveState();canvas.setTitle('AIDM7920 - Mood Harbour: Catalog Audit, Codebook and Feature Evidence');canvas.setAuthor('Han Yushan');canvas.setSubject('Descriptive analysis of1500 archived films; bounded research-to-feature rationale')
 canvas.setStrokeColor(colors.HexColor('#C7DAE7'));canvas.line(50,H-40,W-50,H-40)
 canvas.setFont('Helvetica',8);canvas.setFillColor(SLATE);canvas.drawString(50,H-31,'AIDM7920  |  MOOD HARBOUR  |  SUPPORTING ANALYSIS')
 canvas.drawRightString(W-50,27,str(doc.page))
 if doc.page>1:
  canvas.setFillColor(BLUE);canvas.drawString(50,27,'Back to contents');canvas.linkAbsolute('Back to contents','contents',(50,22,140,36))
 canvas.restoreState()
doc=Report(str(OUT/'Mood-Harbour-Catalog-Evidence.pdf'),pagesize=A4,leftMargin=50,rightMargin=50,topMargin=62,bottomMargin=50)
doc.addPageTemplates(PageTemplate(id='main',frames=[Frame(50,50,WIDTH,H-112,leftPadding=0,rightPadding=0,topPadding=0,bottomPadding=0)],onPage=page))
story=[]
def heading(title,key,cover=False):
 h=Paragraph(title,styles['TitleMH' if cover else 'HeadingMH']);h.bookmark=key;story.append(h)
def sub(title):story.append(Paragraph(title,styles['SubMH']))
def body(text,small=False):story.append(P(text,small))
def figure(name,height):
 im=Image(str(OUT/'figures'/name));ratio=im.imageWidth/im.imageHeight;im.drawHeight=height;im.drawWidth=height*ratio
 if im.drawWidth>WIDTH:im.drawHeight=WIDTH/ratio;im.drawWidth=WIDTH
 im.hAlign='LEFT';story.append(im)
def end():story.append(PageBreak())

heading('Mood Harbour<br/>Catalog audit &amp; feature evidence','contents',True)
body('Han Yushan | AIDM7920 | 12 December 2026')
body('<b>Answer.</b> The app contains 1,500 unique archived movies across eight original-language codes. Only189 titles (12.6%) have historical provider records. Content breadth and source-availability coverage are different product properties.')
body('<b>What the evidence supports.</b> A working, reproducible native prototype with transparent metadata/filtering and theory-informed breathing/decorating activities. It does not yet establish profitability, population demand, recommendation accuracy or stress-reduction efficacy.')
story.append(table(['Verified quantity','Result'],[['Archived movies','1,500 unique IDs; exact source-to-bundle reconciliation'],['Provider information','189 positive /1,500;1,311 lack positive records'],['Metadata gaps','64 missing synopsis;1 missing poster path;2 missing genre lists'],['Unrated titles','14 zero-vote titles excluded from rated-only summaries'],['Research audit','Earlier transparency numbers reproduce, but5 retained rows have contradictory prototype labels']],[WIDTH*.48,WIDTH*.52]))
sub('Contents')
for title,key,num in [('Data and provenance','provenance',2),('Coverage and denominators','coverage',3),('Data quality and rating context','quality',4),('Codebook and statistical method','codebook',5),('Earlier UX evidence: cautious reuse','phase1',6),('Evidence-to-feature reasoning','features',7),('References and reproducibility index','references',8)]:
 body(f'<link href="#{key}" color="#216FA8">{title}</link>  ................................  {num}',True)
body('Supporting analysis bundle for Phase2. This is not the final submission report. No private phone Health or mood records were included.',True)
end()
heading('Data and provenance','provenance')
body('Q1 asks what is actually present in the current offline catalog. The unit is a unique TMDB movie ID. All inputs are read-only; SHA256 hashes and the exact merge rule are retained in provenance.json.')
f=a['sample_flow']
story.append(table(['Source/merge stage','Count','Interpretation'],[['Legacy archive',f['legacy_unique'],'Earlier popular-title sample; provider-region entry in at least2 selected regions'],['Expansion responses',f['expansion_api_rows'],'Seven language cohorts,10 pages per cohort, popularity selected'],['Expansion after deduplication',f['expansion_unique'],'One duplicate API row removed'],['Overlap with legacy',f['overlap_ids'],'Existing IDs, not additional titles'],['Current union',f['bundle_unique'],'189 +1399 -88 =1500;101 legacy-only +1311 newly added']],[110,55,WIDTH-165]))
sub('Exact reconstruction')
body('Expansion metadata overrides legacy metadata when IDs overlap. Region-provider dictionaries are merged from the two archives. Every exported app field was reconstructed and compared with films.json; all1,500 records match exactly. No raw source was overwritten.')
sub('Acquisition window and selection')
body('The expansion manifest records2026-11-20T02:20:55Z,1,400 returned rows,1,399 unique movies and providers_requested=false. The legacy records contain no exact retrieval timestamp. Provider information can therefore be older than title/rating metadata; no claim of current streaming availability is made.')
body('Seven language cohorts were deliberately targeted, so their near-equal sizes reflect the acquisition procedure, not film production or audience shares. The old provider subset was selected for coverage in at least two regions, biasing its coverage upward. No valid population confidence interval or market-share test follows from this sampling process.')
sub('Not collected')
body('Production country, runtime, age classification, a validated mood label, user-level preferences and real-time playability are absent. Original language cannot substitute for country; movie genre cannot substitute for a validated emotional effect.')
end()
heading('Coverage and denominators','coverage')
body('Q2 separates content metadata from provider evidence. Language is a single source code per movie; genre is multi-label. A title can be counted in several genre groups.')
figure('languages.png',205)
figure('provider-coverage.png',205)
body('Figure1: raw cn is the archived TMDB Cantonese code; the analysis-only normalized code is yue. zh remains Chinese, without inferring production country. Figure2: US188/1500 (12.53%), GB188/1500 (12.53%), HK168/1500 (11.20%), JP164/1500 (10.93%), CN0/1500 positive records. A zero is missing evidence, not inability to watch.',True)
body('For the historical189-title subset, the same numerators are99.47%,99.47%,88.89%,86.77%,0%. These selected-subset rates must not be substituted for full-library coverage or generalized to current platform markets.',True)
end()
heading('Data quality and rating context','quality')
story.append(table(['Field','Missing/unrated','Denominator'],[['Synopsis','64 (4.27%)','1,500'],['Poster path','1 (0.07%)','1,500'],['Genre list','2 (0.13%)','1,500'],['TMDB votes','14 zero-vote/unrated titles','1,500']],[190,160,WIDTH-350]))
r=a['rating']['rated_only'];s=a['rating']['sensitivity_votes_ge_50']
body(f'Among rated movies (n={r["n"]}), mean={r["mean"]:.3f}, SD={r["sd_sample"]:.3f}, median={r["median"]:.3f}, Q1={r["q1"]:.3f}, Q3={r["q3"]:.3f}; range={r["min"]:.1f}-{r["max"]:.1f}. Zero votes mark an unrated title, not poor quality.')
body(f'Descriptive sensitivity with at least50 votes: n={s["n"]}, mean={s["mean"]:.3f}, SD={s["sd_sample"]:.3f}, median={s["median"]:.3f}. There are90 titles with fewer than10 votes;5 of the8 titles rated at least9 have fewer than10 votes. Scores alone should not be described as reliable personalized matches.')
figure('genres.png',210)
body('Figure3: top ten genres; each numerator counts distinct titles with that genre and divides by1,500. Percentages need not sum to100%. The presence of comedy, family or animation metadata does not prove that viewing a title will improve an individual user’s mood.',True)
body('No invalid score range, duplicate ID or malformed release date was found. Future release dates, if any, are counted against the audit date in audit.json rather than silently excluded. Poster-path presence is not a live network test.',True)
end()
heading('Codebook and statistical method','codebook')
body('The completed companion codebook contains45 variable definitions. Each entry states dataset, variable, scale, permitted codes/unit, missing-data rule, source/derivation and use. The workbook provides a formula-linked summary plus the codebook and1,500-row analysis input.')
story.append(table(['Construct','Coding rule','Interpretation'],[['Original language','Preserve raw en/zh/cn/ja/ko/fr/es/hi; normalize cn to yue only in analysis','Content attribute, not production country'],['Provider flags','1=positive archived provider list;0=unknown/no positive record','Never code0 as cannot-watch'],['Genre','TMDB multi-label IDs; retain empty list as missing','No manual mood/therapeutic coding'],['Rated status','vote_count>0 and finite score in0-10','Zero votes excluded from rated-only statistics'],['Source flags','in_legacy and in_expansion may both equal1','Avoid double-counting overlapping IDs'],['Local mood/stress/HRV','Definitions only; private records excluded','No participant-level health-effect analysis']],[105,220,WIDTH-325]))
sub('Methods actually used')
body('Exact counts and proportions with explicit denominators; duplicate/missing/invalid checks; multi-label frequencies; mean and sample SD; median and inclusive Q1/Q3/IQR; descriptive vote-count sensitivity; exact source-to-bundle reconciliation. No catalog regression, t test, p value, population interval or causal model was fitted.')
sub('Variable roles differ by research question')
body('The earlier prototype comparison had a within-response exposure (VibePick/MoodFlix) and paired UX outcomes (time, satisfaction, transparency, trust). The current catalog audit is descriptive and has no experimental independent/dependent-variable model. Native check-in and activity records are product fields, not evidence that treatment caused a change.')
body('Deterministic metadata/flag coding does not justify inventing inter-rater agreement or Kappa. A future manually rated mood taxonomy would need its own definitions, coder procedure and reliability assessment.',True)
end()
heading('Earlier UX evidence: cautious reuse','phase1')
body('The raw and cleaned CSVs contain the same31 response rows. Six rows label both sessions as the same prototype; five survive the legacy timing filter. Three exclusions arose from nonnumeric timing strings, not demonstrated zero/negative durations. Observed order and completion are not proof of randomized assignment or actual exposure.')
rows=[]
labels={'legacy_time_valid_assumed_opposite':'Legacy reconstruction (label attribution unresolved)','label_consistent_time_valid':'Distinct labels + valid times','label_consistent_all':'All distinct-label rows'}
for key,item in p1['transparency'].items():
 label=labels.get(key,key.replace('_',' '))
 ci=item['diff_ci95'];rows.append([label,item['n'],f'{item["diff_mean_vp_minus_mf"]:.3f} [{ci[0]:.3f},{ci[1]:.3f}]',f'{item["paired_t"]:.3f}',f'{item["p_two_sided_nominal"]:.5f}'])
story.append(table(['Analysis set','n','VP-MF difference [95% CI]','t','Nominal p'],rows,[150,26,WIDTH-260,38,46]))
body('Outcome: the single1-7 item “The system clearly explained why it recommended this title.” The legacy result reproduces t(27)=2.330,p=.02751,dz=.440. However, the assumed mapping ignores the second label; it is not secure confirmatory evidence. The23/25-row alternatives are exploratory sensitivity analyses, not replacements for the submitted Phase1 result or independent replications.')
body('Intervals and p values are unadjusted and rely on the within-row pairing assumptions; multiple UX outcomes were examined. Recruitment channel, participant uniqueness and preregistration timing cannot be independently verified from these files. Do not present this as a validated transparency scale or a Mood Harbour experiment.')
sub('Usable descriptive design signals')
body('Actual biggest-pain-point responses:9/31 (29.0%) do not know which service has the movie;9/31 report poor recommendations;6/31 (19.4%) must check services one by one. The earlier45% claim for the first category is not supported by the CSV. Comparative preference is9 VibePick,11 MoodFlix and11 undecided: no clear winner, not evidence of equivalence.')
body('All original Phase1 files and the phase1-analytics tag remain unchanged. New audit code and aggregates disclose the discrepancies without manufacturing participant corrections.',True)
end()
heading('Evidence-to-feature reasoning','features')
body('Q3 asks which implemented design decisions are supported, and at what strength. Functionality, design rationale, user outcomes and commercial viability are separate claims.')
story.append(table(['Implemented feature','Evidence that can be used','Boundary'],[
 ['Film filters, explanations, source links','Current catalog audit; response pain points; provisional earlier transparency result; Netflix abstract [R2]','Supports prioritizing source clarity; not recommendation accuracy, market demand or profit'],
 ['Five-at-a-time discovery, favorites','Choice-overload primary abstract [R6] finds near-zero average with substantial heterogeneity','Five is a product heuristic; not an empirically proven optimum'],
 ['One-minute breathing and feedback','Balban full text [R4]:108 adults,28 days,daily5-minute protocols; protocol-specific mood/respiration findings','Our4s/6s one-minute protocol differs; no app efficacy or immediate HRV increase established'],
 ['Optional HealthKit historical data','Official Apple authorization and SDNN definitions [R7,R8]','SDNN differs from RMSSD; missing samples do not diagnose read denial or current stress'],
 ['Decorating freedom and progress','Ryan etal publisher abstract [R5]: autonomy/competence associated with enjoyment and game experience','Theory-informed design, not proof this game reduces stress'],
 ['Readable text and reduced motion','Actual phone feedback, palette checks, WCAG reference [R9]','Engineering/usability rationale; not full native accessibility certification']
 ],[110,210,WIDTH-320]))
sub('The breathing finding must not be overstated')
body('The verified study’s strongest comparison was cyclic sighing versus mindfulness meditation for positive affect and respiratory rate. It did not find significant HRV or resting-heart-rate changes and used WHOOP RMSSD summaries, not Apple Health SDNN. Its exploratory design and intervention duration differ from this app.')
body('Pu2011 [R1] and Adomavicius2005 [R3] are retained only as metadata-verified bibliographic pointers in this run; no unverified instrument or detailed algorithm claim is attributed to them. Full limitations and code locations appear in docs/phase2-evidence-to-features.md.',True)
end()
heading('References and reproducibility index','references')
order=['pu_chen_hu_2011','gomez_uribe_hunt_2015','adomavicius_tuzhilin_2005','balban_2023','ryan_rigby_przybylski_2006','scheibehenne_greifeneder_todd_2010','apple_healthkit_authorization','apple_healthkit_sdnn','wcag_2_2']
byid={r['id']:r for r in refs}
for i,key in enumerate(order,1):
 r=byid[key];authors=', '.join(r['authors']);year=r['year'] or 'n.d.'
 url=r['url'];short=r.get('doi') or ('Apple HealthKit documentation' if key.startswith('apple') else 'W3C Recommendation')
 body(f'<b>[R{i}] {escape(authors)} ({year}).</b> {escape(r["title"])}. <link href="{escape(url)}" color="#216FA8">{escape(short)}</link>.',True)
sub('Evidence index and reproduction')
body('Q1/Q2: audit.json; tables/catalog.csv, title_region.csv, languages.csv, genres.csv, regions.csv, missingness.csv; codebook.csv; provenance.json. Q3: phase1-reuse.json; sources/references.json; docs/phase2-evidence-to-features.md. Companion workbook: Mood-Harbour-Catalog-Codebook.xlsx.',True)
body('Executable code: analysis/scripts/audit_current_catalog.py, build_phase2_codebook.py, audit_phase1_reuse.py, plot_current_catalog.py, build_catalog_workbook.mjs and render_catalog_report.py. Software versions, independent reconciliation and all input hashes are in the run manifest/evidence files. No fitting diagnostics apply to the finite-catalog descriptive audit.',True)
body('From repository root: run the audit, codebook and Phase1-reuse scripts; render charts; generate the workbook with the configured artifact-tool Node runtime; build this PDF with ReportLab. analysis/phase2_catalog/README.md records the exact commands and output roles.',True)
body('Excluded: the unverified old Bauer/Schedl cross-platform title and unextracted Netflix subscriber figures. Full source papers are not republished. This supporting bundle establishes transparent provenance and design rationale; the final Phase2 report must still state implementation scope, actual evaluation, limitations and reviewer access.',True)
doc.build(story)
print('Created',OUT/'Mood-Harbour-Catalog-Evidence.pdf')
