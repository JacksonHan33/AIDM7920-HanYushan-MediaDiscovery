import json
from pathlib import Path
import os
import tempfile
os.environ.setdefault('MPLCONFIGDIR', str(Path(tempfile.gettempdir())/'moodharbour-mpl'))
from pathlib import Path
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
root=Path(__file__).resolve().parents[2]/'analysis/phase2_catalog'
a=json.loads((root/'audit.json').read_text())
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'axes.spines.top':False,'axes.spines.right':False,'axes.labelcolor':'#193B57','text.color':'#193B57','axes.edgecolor':'#B9CDD9','savefig.facecolor':'white'})
fig,ax=plt.subplots(figsize=(8,3.8));values=a['language'];ax.barh([x['label'] for x in values][::-1],[x['titles'] for x in values][::-1],color='#216FA8')
for i,x in enumerate(values[::-1]):ax.text(x['titles']+3,i,f"{x['titles']} ({x['catalog_percent']:.1f}%)",va='center',fontsize=9)
ax.set_xlim(0,385);ax.set_xlabel('Titles in the current catalog (N=1,500)');ax.set_title('Language coverage follows selected acquisition cohorts',loc='left',fontweight='bold');fig.tight_layout();fig.savefig(root/'figures/languages.png',dpi=180);plt.close(fig)
fig,ax=plt.subplots(figsize=(8,3.5));v=a['region'];x=range(len(v));ax.bar(x,[r['positive_titles'] for r in v],color='#216FA8');ax.set_xticks(list(x),[r['region'] for r in v]);ax.set_ylim(0,230)
for i,r in enumerate(v):ax.text(i,r['positive_titles']+5,f"{r['positive_titles']}/1500\n{r['full_catalog_percent']:.1f}%",ha='center',fontsize=9)
ax.set_ylabel('Titles with historical provider records');ax.set_title('Provider information covers only a small catalog subset',loc='left',fontweight='bold');fig.text(.13,.01,'A zero is missing source evidence, not proof of unavailability.',fontsize=9,color='#486178');fig.tight_layout(rect=[0,.05,1,1]);fig.savefig(root/'figures/provider-coverage.png',dpi=180);plt.close(fig)
fig,ax=plt.subplots(figsize=(8,3.6));v=a['genre_multi_label'][:10][::-1];ax.barh([r['genre_label'] for r in v],[r['titles'] for r in v],color='#4B8CA6')
for i,r in enumerate(v):ax.text(r['titles']+4,i,f"{r['titles']} ({r['catalog_percent']:.1f}%)",va='center',fontsize=8)
ax.set_xlim(0,max(r['titles'] for r in v)*1.23);ax.set_xlabel('Titles; multiple genres per movie (denominator=1,500)');ax.set_title('Genre mix describes content, not validated mood effects',loc='left',fontweight='bold');fig.tight_layout();fig.savefig(root/'figures/genres.png',dpi=180);plt.close(fig)
print('Saved3 labeled figures with explicit denominators.')
