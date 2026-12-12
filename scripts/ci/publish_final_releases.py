"""Publish the two user-approved course releases; never move tags or replace assets.
Uses this job's temporary repository token, with contents:write only.
"""
import hashlib,json,mimetypes,os,time,urllib.error,urllib.parse,urllib.request
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
REPO='JacksonHan33/AIDM7920-HanYushan-MediaDiscovery'
TOKEN=os.environ['GITHUB_TOKEN']
API='https://api.github.com/repos/'+REPO
OUT=ROOT/'build/release-publication';OUT.mkdir(parents=True,exist_ok=True)
plan=json.loads((ROOT/'delivery/release-plan.json').read_text())
manifest=json.loads((ROOT/'delivery/submission-manifest.json').read_text())
for f in manifest['files']:
 if hashlib.sha256((ROOT/'delivery'/f['name']).read_bytes()).hexdigest()!=f['sha256']:
  raise RuntimeError('Prepared attachment hash mismatch before publication')
receipt={'repository':REPO,'material_commit':os.getenv('GITHUB_SHA'),'releases':[],'status':'started'}
def save(): (OUT/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
def api(method,path,payload=None,data=None,content_type='application/json'):
 body=json.dumps(payload).encode() if payload is not None else data
 url=path if path.startswith('https://') else API+path
 request=urllib.request.Request(url,data=body,method=method,headers={'Authorization':'Bearer '+TOKEN,'Accept':'application/vnd.github+json','X-GitHub-Api-Version':'2022-11-28','User-Agent':'MoodHarbour-Approved-Release','Content-Type':content_type})
 with urllib.request.urlopen(request,timeout=240) as response:
  raw=response.read();return json.loads(raw) if raw else None
def maybe(path):
 try:return api('GET',path)
 except urllib.error.HTTPError as e:
  if e.code==404:return None
  raise

def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()

def downloaded_sha(url):
 for attempt in range(4):
  try:
   # Public release URLs do not receive any authentication token.
   req=urllib.request.Request(url,headers={'User-Agent':'MoodHarbour-Download-Verification'})
   with urllib.request.urlopen(req,timeout=240) as response:
    h=hashlib.sha256()
    while True:
     block=response.read(1024*1024)
     if not block:break
     h.update(block)
    return h.hexdigest()
  except urllib.error.HTTPError as e:
   if e.code in (404,429,502,503) and attempt<3:time.sleep(3*(attempt+1));continue
   raise
try:
 for item in plan['releases']:
  tag=item['tag'];source=item['source_commit']
  ref=maybe('/git/ref/tags/'+urllib.parse.quote(tag,safe=''))
  if ref is not None and ref['object']['sha']!=source:
   raise RuntimeError('Existing tag target differs; refusing to move '+tag)
  release=maybe('/releases/tags/'+urllib.parse.quote(tag,safe=''))
  notes=(ROOT/item['notes_file']).read_text()+'\n\nEvidence-integration commit: '+os.environ['GITHUB_SHA']+'\n'
  if release is None:
   release=api('POST','/releases',{'tag_name':tag,'target_commitish':source,'name':item['title'],'body':notes,'draft':False,'prerelease':item['prerelease'],'make_latest':'false' if item['prerelease'] else 'true'})
  elif release['draft'] or release['body']!=notes:
   raise RuntimeError('Existing release differs; refusing to overwrite '+tag)
  record={'tag':tag,'source_commit':source,'id':release['id'],'url':release['html_url'],'published_at':release['published_at'],'assets':[]}
  receipt['releases'].append(record);save()
  existing={a['name']:a for a in api('GET','/releases/'+str(release['id'])+'/assets?per_page=100')}
  for relpath in item['assets']:
   p=ROOT/relpath
   expected=sha(p)
   asset=existing.get(p.name)
   if asset is None:
    url=release['upload_url'].split('{',1)[0]+'?name='+urllib.parse.quote(p.name)
    asset=api('POST',url,data=p.read_bytes(),content_type=mimetypes.guess_type(p.name)[0] or 'application/octet-stream')
   actual=downloaded_sha(asset['browser_download_url'])
   if actual!=expected:raise RuntimeError('Downloaded asset hash mismatch for '+tag+'/'+p.name)
   record['assets'].append({'name':p.name,'bytes':p.stat().st_size,'sha256':expected,'downloaded_sha256':actual,'download_url':asset['browser_download_url'],'verified':True})
   save()
  ref=api('GET','/git/ref/tags/'+urllib.parse.quote(tag,safe=''))
  if ref['object']['sha']!=source:raise RuntimeError('Published tag verification mismatch')
  record['tag_target_verified']=True;save()
 receipt['status']='published-and-download-verified';save()
 print(json.dumps(receipt,indent=2))
except Exception as e:
 receipt['status']='failed';receipt['error']=str(e);save();raise
