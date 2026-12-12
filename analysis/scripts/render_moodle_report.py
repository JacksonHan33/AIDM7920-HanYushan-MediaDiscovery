"""Render the course-formatted short Moodle report, with no evidence appendices."""
from pathlib import Path
import hashlib
import json
import re
from xml.sax.saxutils import escape

from reportlab.lib import colors
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import (
    BaseDocTemplate, Frame, PageBreak, PageTemplate, Paragraph, Spacer,
)
from pypdf import PdfReader

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'docs/moodle/Phase2-Moodle-Report.md'
TARGET = ROOT / 'docs/moodle/AIDM7920-HanYushan-Phase2-Moodle-Report.pdf'
FONT_DIR = Path('/System/Library/Fonts/Supplemental')
for family, filename in [
    ('TNR', 'Times New Roman.ttf'),
    ('TNR-Bold', 'Times New Roman Bold.ttf'),
    ('TNR-Italic', 'Times New Roman Italic.ttf'),
    ('TNR-BoldItalic', 'Times New Roman Bold Italic.ttf'),
]:
    pdfmetrics.registerFont(TTFont(family, str(FONT_DIR / filename)))
pdfmetrics.registerFontFamily('TNR', normal='TNR', bold='TNR-Bold',
                            italic='TNR-Italic', boldItalic='TNR-BoldItalic')

W, H = A4
MARGIN = 72
styles = {
    'body': ParagraphStyle('body', fontName='TNR', fontSize=12, leading=24,
                           firstLineIndent=36, spaceBefore=0, spaceAfter=0,
                           textColor=colors.black, allowWidows=0, allowOrphans=0),
    'heading': ParagraphStyle('heading', fontName='TNR-Bold', fontSize=12,
                              leading=24, alignment=1, spaceBefore=12,
                              spaceAfter=0, keepWithNext=True, textColor=colors.black),
    'access': ParagraphStyle('access', fontName='TNR', fontSize=12,
                             leading=15, spaceAfter=5, textColor=colors.black),
    'reference': ParagraphStyle('reference', fontName='TNR', fontSize=12,
                                leading=24, leftIndent=36, firstLineIndent=-36,
                                spaceAfter=0, textColor=colors.black),
}

def markup(text):
    text = escape(text)
    text = re.sub(r'\*([^*]+)\*', r'<i>\1</i>', text)
    text = text.replace('t(27)', '<i>t</i>(27)').replace('p = .028', '<i>p</i> = .028')
    # URLs remain black and clickable, with actual addresses visible.
    text = re.sub(r'(https://[^\s<>]+)',
                  lambda m: f'<link href="{m.group(1)}" color="black">{m.group(1)}</link>', text)
    return text

class MoodleReport(BaseDocTemplate):
    def afterFlowable(self, flowable):
        if hasattr(flowable, 'bookmark'):
            self.canv.bookmarkPage(flowable.bookmark)
            self.canv.addOutlineEntry(flowable.outline, flowable.bookmark, 0, False)

def page_header(canvas, doc):
    canvas.saveState()
    canvas.setFont('TNR', 12)
    canvas.setFillColor(colors.black)
    canvas.drawRightString(W - MARGIN, H - 42, str(doc.page))
    canvas.setTitle('AIDM7920 | Han Yushan | Mood Harbour Phase2 Moodle short report')
    canvas.setAuthor('Han Yushan')
    canvas.setSubject('Final course report: bounded user evidence, source-specific verification and numbered source releases')
    canvas.restoreState()

text = SOURCE.read_text()
sections = {}
for match in re.finditer(r'^## ([^\n]+)\n(.*?)(?=^## |\Z)', text, re.M | re.S):
    sections[match.group(1)] = match.group(2).strip()
main = '\n\n'.join(sections[k] for k in ['Product and delivery', 'User evidence, revision, and final decision'])
word_count = len(main.split())
assert 500 <= word_count <= 700, word_count

story = []
def heading(label, key):
    p = Paragraph(escape(label), styles['heading'])
    p.bookmark, p.outline = key, label
    story.append(p)

heading('Mood Harbour: Prototype Delivery and Evaluation', 'access')
story.append(Paragraph('AIDM7920 | Phase 2 | Final report', styles['heading']))
story.append(Spacer(1, 12))
for line in sections['Access block'].splitlines():
    story.append(Paragraph(markup(line), styles['access']))
story.append(Spacer(1, 8))
story.append(Paragraph(f'Main prose: {word_count} words (excluding headings, access block and references). '
                       'Detailed outputs and appendices remain in GitHub. '
                       'Release source identifiers appear above; publication receipts and attachment hashes are retained in GitHub. Moodle submission is a separate student action.',
                       styles['access']))
story.append(PageBreak())
for number, key in enumerate(['Product and delivery', 'User evidence, revision, and final decision']):
    heading(key, f'main-{number}')
    for paragraph in sections[key].split('\n\n'):
        story.append(Paragraph(markup(paragraph.replace('\n', ' ')), styles['body']))
story.append(PageBreak())
heading('References', 'references')
for paragraph in sections['References'].split('\n\n'):
    story.append(Paragraph(markup(paragraph.replace('\n', ' ')), styles['reference']))

doc = MoodleReport(str(TARGET), pagesize=A4, leftMargin=MARGIN,
                   rightMargin=MARGIN, topMargin=MARGIN, bottomMargin=MARGIN)
frame = Frame(MARGIN, MARGIN, W - 2*MARGIN, H - 2*MARGIN,
              leftPadding=0, rightPadding=0, topPadding=0, bottomPadding=0)
doc.addPageTemplates(PageTemplate(id='moodle', frames=[frame], onPage=page_header))
doc.build(story)
reader = PdfReader(TARGET)
assert all(page.extract_text().strip() for page in reader.pages)
metadata = {
    'source': str(SOURCE.relative_to(ROOT)), 'pdf': str(TARGET.relative_to(ROOT)),
    'main_words_whitespace': word_count,
    'main_words_regex': len(re.findall(r"\b[\w'-]+\b", main)),
    'pages': len(reader.pages), 'font': 'Embedded Times New Roman',
    'font_size_pt': 12, 'prose_leading_pt': 24,
    'margins_pt': 72, 'first_line_indent_pt': 36,
    'text_color': 'black', 'main_figures_tables': 0,
    'sha256': hashlib.sha256(TARGET.read_bytes()).hexdigest(),
    'status': 'Final course report; five adult hands-on records, one returning qualitative retest; exact release source and links included',
    'student_id': '26414783', 'invitation_exact_date': 'unverified',
    'collaborator_permission': 'write; verified 2026-12-12',
}
(ROOT / 'evaluation/final/moodle-report-verification.json').write_text(json.dumps(metadata, indent=2)+'\n')
print(json.dumps(metadata, indent=2))
