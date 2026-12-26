"""Append human-reviewed evidence to the Game Studio production log."""
import json, pathlib, sys, datetime
p=pathlib.Path('review/log.json')
d=json.loads(p.read_text('utf-8-sig'))
r=json.loads(sys.stdin.buffer.read().decode('utf-8-sig'))
date=datetime.datetime.now(datetime.timezone.utc).isoformat(timespec='seconds')
if 'cycle' in r:
 c=r.pop('cycle')
 c['verified']=True
 assert (p.parent/c['before']).exists() and (p.parent/c['after']).exists()
 d['cycles'].append(c)
if 'note' in r:d['milestones']+='\n'+date+' '+r.pop('note')
if 'close' in r:
 v=d['production']['work'][-1]
 v['end']=date
 v['result']=r.pop('close')
if r.pop('open',False):d['production']['work'].append(dict(start=date,result="",end=""))
def update(data,r):
 for k,v in r.items():
  if isinstance(v,dict):update(data[k],v)
  else:data[k]=v
update(d,r)
p.write_text(json.dumps(d,indent=2,ensure_ascii=False),'utf-8')
print(date,len(d['cycles']))
