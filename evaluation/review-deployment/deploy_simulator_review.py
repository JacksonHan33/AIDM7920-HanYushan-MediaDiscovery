"""Deploy the real native App to an ephemeral Actions iOS simulator.
No physical-phone distribution or participant task validation is implied.
"""
import datetime,json,os,subprocess,time,zipfile
from pathlib import Path
out=Path('build/simulator-review');out.mkdir(parents=True,exist_ok=True)
evidence={'commit':os.getenv('GITHUB_SHA'),'started_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'status':'started','environment':'ephemeral hosted iOS simulator','physical_phone_distribution':False,'participant_test':False,'commands':[]}
def run(args):
 p=subprocess.run(args,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
 evidence['commands'].append({'args':args,'exit_code':p.returncode,'output':p.stdout})
 (out/'deployment.json').write_text(json.dumps(evidence,indent=2))
 print(p.stdout,flush=True)
 p.check_returncode();return p.stdout
try:
 runtimes=json.loads(run(['xcrun','simctl','list','runtimes','--json']))['runtimes']
 candidates=[r for r in runtimes if r.get('isAvailable') and 'iOS' in r.get('name','') and tuple(map(int,r['version'].split('.'))) >= (26,2)]
 if not candidates:raise RuntimeError('No installed compatible iOS 26.2+ simulator runtime; deployment not performed')
 runtime=sorted(candidates,key=lambda r:tuple(map(int,r['version'].split('.'))))[-1]
 types=json.loads(run(['xcrun','simctl','list','devicetypes','--json']))['devicetypes']
 kind=next(t for t in reversed(types) if t['name'].startswith('iPhone') and 'Pro' in t['name'])
 udid=run(['xcrun','simctl','create','Mood Harbour Review',kind['identifier'],runtime['identifier']]).strip()
 run(['xcrun','simctl','boot',udid]);run(['xcrun','simctl','bootstatus',udid,'-b'])
 run(['xcodebuild','-project','product/ios/MoodCheck.xcodeproj','-scheme','MoodCheck','-configuration','Debug','-sdk','iphonesimulator','-destination','id='+udid,'-derivedDataPath',str(out/'DerivedData'),'CODE_SIGNING_ALLOWED=NO','build'])
 app=out/'DerivedData/Build/Products/Debug-iphonesimulator/MoodCheck.app'
 run(['xcrun','simctl','install',udid,str(app)])
 launch=run(['xcrun','simctl','launch',udid,'com.hanyushan.MoodCheck'])
 time.sleep(8)
 pid=launch.strip().rsplit(':',1)[-1].strip()
 process=run(['xcrun','simctl','spawn',udid,'launchctl','list'])
 if not any('com.hanyushan.MoodCheck' in line and pid in line.split() for line in process.splitlines()):
  raise RuntimeError('App launch returned but process is not confirmed alive after eight seconds')
 run(['xcrun','simctl','io',udid,'screenshot',str(out/'review-launch.png')])
 with zipfile.ZipFile(out/'MoodHarbour-simulator-app.zip','w',zipfile.ZIP_DEFLATED) as z:
  for p in app.rglob('*'):
   if p.is_file():z.write(p,str(p.relative_to(app.parent)))
 evidence.update(status='deployed-and-launched',runtime=runtime['name'],device_type=kind['name'],process_alive_after_seconds=8,completed_utc=datetime.datetime.now(datetime.timezone.utc).isoformat())
except Exception as exc:
 evidence.update(status='failed',error=str(exc));raise
finally:
 (out/'deployment.json').write_text(json.dumps(evidence,indent=2))
