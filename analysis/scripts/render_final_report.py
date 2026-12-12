"""Render the canonical final Phase2 report from checked Markdown and real screenshots."""
from pathlib import Path
from io import BytesIO
from PIL import Image as PillowImage
import re,json
from xml.sax.saxutils import escape
from reportlab.platypus import BaseDocTemplate,PageTemplate,Frame,Paragraph,Spacer,Table,TableStyle,PageBreak,Image
from reportlab.lib import colors
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.pagesizes import A4
from reportlab.lib.utils import ImageReader

ROOT=Path(__file__).resolve().parents[2]
SOURCE=ROOT/'docs/Phase2-report.md'
TARGET=ROOT/'docs/AIDM7920-HanYushan-Phase2-Report.pdf'
text=SOURCE.read_text()
sections={}
for m in re.finditer(r'^## ([^\n]+)\n(.*?)(?=^## |\Z)',text,re.M|re.S):sections[m.group(1)]=m.group(2).strip().removesuffix('---').strip()
W,H=A4;LEFT=50;WIDTH=W-100
NAVY=colors.HexColor('#193B57');BLUE=colors.HexColor('#216FA8');SLATE=colors.HexColor('#486178');PALE=colors.HexColor('#EEF6FB')
styles={'body':ParagraphStyle('body',fontName='Helvetica',fontSize=10,leading=14.7,textColor=NAVY,spaceAfter=9),'small':ParagraphStyle('small',fontName='Helvetica',fontSize=8.5,leading=12,textColor=SLATE,spaceAfter=6),'h1':ParagraphStyle('h1',fontName='Helvetica-Bold',fontSize=21,leading=27,textColor=NAVY,spaceAfter=15),'h2':ParagraphStyle('h2',fontName='Helvetica-Bold',fontSize=12.5,leading=17,textColor=BLUE,spaceBefore=10,spaceAfter=7),'cell':ParagraphStyle('cell',fontName='Helvetica',fontSize=8.5,leading=11.5,textColor=NAVY),'white':ParagraphStyle('white',fontName='Helvetica-Bold',fontSize=8.5,leading=11.5,textColor=colors.white)}
def html(s):
 s=escape(s)
 s=re.sub(r'\*\*(.*?)\*\*',r'<b>\1</b>',s)
 s=re.sub(r'`([^`]+)`',r'<font name="Courier" size="8.5">\1</font>',s)
 s=re.sub(r'(?<!\*)\*([^*]+)\*(?!\*)',r'<i>\1</i>',s)
 return s

def para(s,style='body'):return Paragraph(html(s),styles[style])
class Report(BaseDocTemplate):
 def afterFlowable(self,f):
  if hasattr(f,'bookmark'):
   self.canv.bookmarkPage(f.bookmark);self.canv.addOutlineEntry(f.outline,f.bookmark,0,False)
def decorate(c,d):
 c.saveState();c.setTitle('AIDM7920 | Han Yushan | Mood Harbour Phase2 Final Report');c.setAuthor('Han Yushan');c.setSubject('Native prototype implementation, research, evaluation, reproducibility and limitations')
 c.setStrokeColor(colors.HexColor('#C9DCE8'));c.line(LEFT,H-40,W-LEFT,H-40)
 c.setFont('Helvetica',8);c.setFillColor(SLATE);c.drawString(LEFT,H-30,'AIDM7920  |  MOOD HARBOUR  |  PHASE2 FINAL REPORT')
 c.drawRightString(W-LEFT,27,f'{d.page}')
 if d.page>1:c.setFillColor(BLUE);c.drawString(LEFT,27,'Back to contents');c.linkAbsolute('Contents','contents',(LEFT,21,145,38))
 c.restoreState()
doc=Report(str(TARGET),pagesize=A4,leftMargin=LEFT,rightMargin=LEFT,topMargin=62,bottomMargin=50)
doc.addPageTemplates(PageTemplate(id='final',frames=[Frame(LEFT,50,WIDTH,H-112,leftPadding=0,rightPadding=0,topPadding=0,bottomPadding=0)],onPage=decorate))
story=[]
def page_heading(title,key):
 p=Paragraph(title,styles['h1']);p.bookmark=key;p.outline=title;story.append(p)
def body(s,small=False):story.append(para(s,'small' if small else 'body'))
def sub(t):story.append(Paragraph(escape(t),styles['h2']))
def section(prefix):
 key=next(k for k in sections if k.startswith(prefix));sub(key)
 for p in sections[key].split('\n\n'):
  if p.strip() and not p.startswith('|'):body(p.replace('\n',' '))
def table(head,rows,widths):
 content=[[Paragraph(escape(str(x)),styles['white']) for x in head]]+[[para(str(x),'cell') for x in r] for r in rows]
 t=Table(content,colWidths=widths,repeatRows=1,hAlign='LEFT')
 t.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,0),NAVY),('ROWBACKGROUNDS',(0,1),(-1,-1),[colors.white,PALE]),('VALIGN',(0,0),(-1,-1),'TOP'),('LEFTPADDING',(0,0),(-1,-1),8),('RIGHTPADDING',(0,0),(-1,-1),8),('TOPPADDING',(0,0),(-1,-1),7),('BOTTOMPADDING',(0,0),(-1,-1),7)]));return t

def end():story.append(PageBreak())
page_heading('Mood Harbour','contents')
body('From media discovery to an everyday self-care prototype')
body('Han Yushan | AIDM7920 | 12 December 2026 | Student-confirmed deadline: 14:00 Hong Kong',True)
main='\n'.join(v for k,v in sections.items() if re.match(r'^[1-5]\.',k));count=len(re.findall(r"\b[\w'-]+\b",main))
body(f'Main report: approximately {count} words (sections 1-5); evidence, references and reflection are separate appendices.',True)
section('1.');section('2.')
sub('Navigation')
for label,key,page in [('Implemented product and evaluation','product',2),('Actual phone evidence','phone',3),('Research and revision evidence','evidence',4),('AI use and self-evaluation','reflection',5),('References and reviewer access','references',6)]:
 story.append(Paragraph(f'<link href="#{key}" color="#216FA8">{escape(label)}</link>  -  page {page}',styles['small']))
end()
page_heading('Implemented product and evaluation','product')
section('3.');section('4.');section('5.')
body('The report distinguishes implementation/model checks, student phone feedback and research outcomes. No independent native-app trial, clinical benefit or installable App Store distribution is claimed.',True)
end()
page_heading('Appendix A | Actual phone evidence','phone')
body('These are reviewed screenshots supplied by the student, not design mockups. Original private mood/history screens are excluded from public evidence. Completed scene counts show a visible state, not a controlled wellbeing outcome.',True)
media=ROOT/'evaluation/media/screenshots'
items=[('02-film-filter.png','Readable filter sheet'),('03-filtered-films.png','Filtered film results/favorite'),('06-scene-gallery.png','Scene gallery'),('07-seaside-complete.png','Seaside: 22/22 placed'),('08-flower-shop-complete.png','Flower shop: 18/18 placed'),('05-cafe-complete.png','Cafe: 23/23 placed')]
rows=[]
for start in (0,3):
 cells=[]
 for file,label in items[start:start+3]:
  pixel_width,pixel_height=ImageReader(str(media/file)).getSize()
  with PillowImage.open(media/file) as capture:
   reduced=capture.convert('RGB')
   reduced.thumbnail((650,1500),PillowImage.Resampling.LANCZOS)
   jpeg=BytesIO();reduced.save(jpeg,format='JPEG',quality=94,optimize=True);jpeg.seek(0)
  im=Image(jpeg,width=130,height=130*pixel_height/pixel_width)
  cells.append([im,para(label,'small')])
 rows.append(cells)
t=Table(rows,colWidths=[WIDTH/3]*3,hAlign='LEFT');t.setStyle(TableStyle([('VALIGN',(0,0),(-1,-1),'TOP'),('LEFTPADDING',(0,0),(-1,-1),8),('RIGHTPADDING',(0,0),(-1,-1),5),('TOPPADDING',(0,0),(-1,-1),3),('BOTTOMPADDING',(0,0),(-1,-1),8)]));story.append(t)
end()
page_heading('Appendix B | Research and revision evidence','evidence')
sub('Traceable catalog and earlier-study audit')
story.append(table(['Observed evidence','Implication for the delivered prototype'],[['1500 unique IDs; exact bundle reconstruction','Reproducible offline content inventory, not a representative market sample'],['189 positive-provider titles (12.6%)','Source data are sparse/stale. Missing records are unknown, not unavailable'],['64 missing synopses; 14 zero-vote titles','Missing descriptions and low-vote rating uncertainty remain visible limitations'],['Six same-label rows in 31 earlier responses','Five survive original 28-row analysis; original t/p reproduce, attribution remains unresolved'],['23/25 label-consistent sensitivity sets','Exploratory checks, not corrected participant histories or app efficacy evidence']],[188,WIDTH-188]))
sub('Feedback led to observable changes')
story.append(table(['Student-reported issue','Implemented response','Evidence boundary'],[['Floating/overlapping objects','Perspective, depth, support-point and migration corrections','Pixel/model checks + completed-scene screenshots'],['Unreachable tray/drag access','Fixed reachable viewport/tray layout','Geometry checks; no invented UI completion rate'],['Eerie-sounding BGM','Revised sunny acoustic arrangement and explicit switch','Decode/policy tests; student-confirmed audibility'],['Unreadable text/dark-form mix','Consistent light theme and explicit text/chrome colors','Palette calculations +real phone screenshots']],[115,190,WIDTH-305]))
sub('Actual cloud build verification')
body('Source revision af372b7 passed GitHub run 48927655599: 9 Python tests, 9 Swift suites, catalog/assets, unsigned Release compilation and packaged-bundle checks. Artifact 16596826676 contains logs, JSON results, xcresult and an unsigned App ZIP. The earlier ARM-capacity failure and Intel-runner correction remain documented.',True)
body('See analysis/phase2_catalog/Mood-Harbour-Catalog-Evidence.pdf for complete tables, the 45-variable codebook, nominal-p caveats, original source hashes and methods. Original Phase 1 files/tag remain unchanged.',True)
end()
page_heading('Appendix C | AI use and self-evaluation','reflection')

for prefix,title in [('Appendix B.','AI use and human verification'),('Appendix C.','Self-evaluation')]:
 key=next(k for k in sections if k.startswith(prefix));sub(title)
 for paragraph in sections[key].split('\n\n'):
  if paragraph.strip():body(paragraph.replace('\n',' '))
sub('Source and attribution boundaries')
body('TMDB supplies film metadata/poster references; archived provider names/links do not grant streaming rights. The app links to source pages rather than hosting copyrighted films. Generated artwork/logo concepts and synthesized arrangements are attributed in project documentation; system sound-bank files are not bundled. Full source papers and personal Health records are not republished.',True)
body('Detailed audit: docs/final/ai-use-and-self-evaluation.md and docs/final/response-to-feedback.md. The self-evaluation reports evidence and limitations rather than asserting a grade or fabricating additional testers.',True)
end()
page_heading('References and reviewer access','references')
refs_section=sections['References']
for p in refs_section.split('\n\n'):body(p,True)
sub('How to inspect the assessed work')
urls=[('Repository / complete source','https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery'),('Verified current CI run','https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/actions/runs/48927655599'),('Reviewer guide','https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/blob/main/docs/reviewer-guide.md'),('Silent real-phone demonstration','https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/blob/main/evaluation/media/Mood-Harbour-Demo.mp4')]
for label,url in urls:story.append(Paragraph(f'<link href="{url}" color="#216FA8">{label}</link>',styles['small']))
body('To run the native product: open product/ios/MoodCheck.xcodeproj in Xcode 26.3 or compatible newer tooling, select MoodCheck, and choose a suitable iOS 26.2+ simulator or phone. Physical installation requires an authorized development Team/signing configuration. The artifact ZIP is unsigned. No App Store/TestFlight installation route is represented as available.',True)
body('The public demo is a 90-second silent excerpt (source 36–126 s), preserving actual visible operations. It does not contain the private check-in/history segments and cannot demonstrate BGM playback. Original audio was silent; audibility was separately confirmed by the student. Native functionality differs from the historical Phase 1 HTML prototypes, which are retained only for provenance.',True)
doc.build(story)
(ROOT/'evaluation/final/report-build.json').write_text(json.dumps({'source':'docs/Phase2-report.md','canonical_pdf':str(TARGET.relative_to(ROOT)),'main_word_like_tokens':count,'expected_pages':6,'claim':'Final integration report for student review; no Moodle submission receipt claimed'},indent=2)+'\n')
print('Rendered final report:',TARGET,'main tokens:',count)
