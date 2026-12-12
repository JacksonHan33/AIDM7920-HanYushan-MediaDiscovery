import fs from 'node:fs/promises';
import path from 'node:path';
import {Workbook, SpreadsheetFile} from '@oai/artifact-tool';

const root = path.resolve(process.argv[2] || process.cwd());
const output = path.join(root, 'analysis/phase2_catalog');
const data = JSON.parse(await fs.readFile(path.join(output,'workbook-input.json'),'utf8'));
const wb = Workbook.create();
const summary = wb.worksheets.add('Summary');
const codebook = wb.worksheets.add('Codebook');
const catalog = wb.worksheets.add('Catalog');
const navy='#193B57', slate='#486178', blue='#216FA8', pale='#E8F3FA';
function base(sheet,range) {
  sheet.showGridLines=false;
  sheet.getRange(range).format.font={name:'Arial',size:10,color:navy};
  sheet.getRange(range).format.verticalAlignment='center';
}
function heading(sheet,range){sheet.getRange(range).format={fill:navy,font:{name:'Arial',size:10,bold:true,color:'#FFFFFF'},rowHeight:28};}
base(catalog,'A1:T1504');
catalog.getRange('A1').values=[['Mood Harbour | archived catalog inputs']];
catalog.getRange('A2').values=[['Source: product/ios/MoodCheck/films.json + raw vote_count; exact source hashes in provenance.json.']];
catalog.getRange('A4:T4').values=[data.catalog_headers];
catalog.getRange('A5:T1504').values=data.catalog_rows;
heading(catalog,'A4:T4');
catalog.getRange('A:T').format.columnWidth=16;
catalog.getRange('B:C').format.columnWidth=35;
catalog.getRange('F:F').format.columnWidth=25;
catalog.getRange('G5:G1504').setNumberFormat('0.000');
catalog.getRange('A5:A1504').setNumberFormat('0');
catalog.getRange('H5:K1504').setNumberFormat('0');
catalog.getRange('M5:T1504').setNumberFormat('0');
catalog.getRange('A5:T1504').format.rowHeight=21;
catalog.freezePanes.freezeRows(4);
catalog.freezePanes.freezeColumns(1);

const n=data.codebook_rows.length;
base(codebook,`A1:G${n+4}`);
codebook.getRange('A1').values=[['Mood Harbour | completed variable codebook']];
codebook.getRange('A2').values=[['Sources/derivations are recorded per field. Local app measurements are definitions only, not analyzed records.']];
codebook.getRange('A4:G4').values=[data.codebook_headers];
codebook.getRange(`A5:G${n+4}`).values=data.codebook_rows;
heading(codebook,'A4:G4');
for(const [c,w] of [['A',25],['B',28],['C',25],['D',60],['E',60],['F',65],['G',65]])codebook.getRange(`${c}:${c}`).format.columnWidth=w;
codebook.getRange(`A5:G${n+4}`).format.wrapText=true;
codebook.getRange(`A5:G${n+4}`).format.rowHeight=72;
codebook.freezePanes.freezeRows(4);
codebook.freezePanes.freezeColumns(2);

base(summary,'A1:F35');
summary.getRange('A1').values=[['Mood Harbour | catalog statistics']];
summary.getRange('A1').format.font={name:'Arial',size:16,bold:true,color:navy};
summary.getRange('A2').values=[['Archived convenience sample; no market-share, efficacy or profitability inference.']];
summary.getRange('A2').format.font={name:'Arial',size:10,italic:true,color:slate};
summary.getRange('A3:C3').values=[['Metric','Value','Interpretation']];heading(summary,'A3:C3');
const metrics=[
 ['Unique titles','=COUNTA(Catalog!A5:A1504)','One row per TMDB movie ID'],
 ['Legacy archive','=SUM(Catalog!M5:M1504)','Historical provider-enriched subset'],
 ['Expansion archive','=SUM(Catalog!N5:N1504)','Overlaps legacy; do not add these counts'],
 ['Any provider record','=SUM(Catalog!O5:O1504)','Positive archived evidence, not live availability'],
 ['Provider coverage','=B7/B4','Denominator: complete catalog'],
 ['Unrated titles','=COUNTIF(Catalog!I5:I1504,0)','Zero votes; not a zero-quality score'],
 ['Missing overview','=COUNTIF(Catalog!J5:J1504,0)','Keep title; count missing text'],
 ['Missing poster path','=COUNTIF(Catalog!K5:K1504,0)','Path presence does not test network image access'],
 ['Missing genre labels','=COUNTBLANK(Catalog!F5:F1504)','Genre is not a measured mood label'],
];
for(let i=0;i<metrics.length;i++){
 const row=i+4;
 summary.getRange(`A${row}`).values=[[metrics[i][0]]];
 summary.getRange(`B${row}`).formulas=[[metrics[i][1]]];
 summary.getRange(`C${row}`).values=[[metrics[i][2]]];
}
summary.getRange('B8').setNumberFormat('0.0%');
summary.getRange('A14:D14').values=[['Region','Positive titles','% of all titles','% of legacy subset']];heading(summary,'A14:D14');
const regions=[['US','P'],['GB','Q'],['HK','R'],['JP','S'],['CN','T']];
for(let i=0;i<regions.length;i++){
 const row=i+15,[region,column]=regions[i];
 summary.getRange(`A${row}`).values=[[region]];
 summary.getRange(`B${row}:D${row}`).formulas=[[`=SUM(Catalog!${column}5:${column}1504)`,`=B${row}/$B$4`,`=B${row}/$B$5`]];
}
summary.getRange('C15:D19').setNumberFormat('0.0%');
summary.getRange('A20').values=[['No positive record means unknown, not unavailable; legacy selection favors covered films.']];
summary.getRange('A20').format.font={name:'Arial',size:10,italic:true,color:slate};
summary.getRange('A22:D22').values=[['Language code','Titles','% of catalog','Source language label']];heading(summary,'A22:D22');
for(let i=0;i<data.audit.language.length;i++){
 const row=i+23,r=data.audit.language[i];
 summary.getRange(`A${row}`).values=[[r.language_raw]];
 summary.getRange(`B${row}:C${row}`).formulas=[[`=COUNTIF(Catalog!D5:D1504,A${row})`,`=B${row}/$B$4`]];
 summary.getRange(`D${row}`).values=[[r.label]];
}
summary.getRange('C23:C30').setNumberFormat('0.0%');
summary.getRange('A32').values=[['cn is the archived Cantonese code; normalized to yue for analysis. Language does not imply country.']];
summary.getRange('A33').values=[['Methods, sources and limitations: plan.md, provenance.json, audit.json and the accompanying PDF.']];
summary.getRange('A4:D30').format.rowHeight=25;
summary.getRange('A:A').format.columnWidth=27;
summary.getRange('B:B').format.columnWidth=18;
summary.getRange('C:C').format.columnWidth=53;
summary.getRange('D:D').format.columnWidth=29;
summary.getRange('B4:B7').setNumberFormat('#,##0');
summary.getRange('B9:B12').setNumberFormat('#,##0');
summary.getRange('B15:B19').setNumberFormat('#,##0');
summary.getRange('B23:B30').setNumberFormat('#,##0');
wb.recalculate();
const inspected=await wb.inspect({kind:'table',range:'Summary!A3:D19',include:'values,formulas',tableMaxRows:18,tableMaxCols:4,maxChars:3500});
console.log(inspected.ndjson);
const errors=await wb.inspect({kind:'match',searchTerm:'#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A|#NUM!|#NULL!',options:{useRegex:true,maxResults:10},maxChars:1200});
console.log(errors.ndjson);
const observed=summary.getRange('B4:B12').values.flat();
if(observed[0]!==1500 || observed[3]!==189 || Math.abs(observed[4]-.126)>1e-9 || observed[6]!==64 || observed[7]!==1)throw new Error('Summary does not reconcile to verified audit');
for(const [name,range,file] of [['Summary','A1:D20','workbook-summary.png'],['Codebook','A4:D8','workbook-codebook.png'],['Catalog','A4:F10','workbook-catalog.png']]){
 const preview=await wb.render({sheetName:name,range,scale:1,format:'png'});
 await fs.writeFile(path.join(output,'figures',file),new Uint8Array(await preview.arrayBuffer()));
}
const book=await SpreadsheetFile.exportXlsx(wb);
await book.save(path.join(output,'Mood-Harbour-Catalog-Codebook.xlsx'));
await fs.writeFile(path.join(output,'workbook-verification.json'),JSON.stringify({summary_values:observed,expected_counts_reconciled:true,engine:'artifact-tool',note:'Formula-engine checks and rendered previews; no live Microsoft Excel session used.'},null,2));
console.log('Workbook exported and summary reconciled.');
