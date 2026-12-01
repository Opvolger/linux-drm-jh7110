# Usage: python3 fwtrace-parse.py <fwtrace.txt> [v]  -> GPU busy per data master (TA/3D/TQ/CDM) from the PowerVR firmware trace; with v: one line per job (start, duration, type, FWCtx, RTD).
import sys,re
ev=[]
for l in open(sys.argv[1]):
    m=re.match(r'\[(\d+)\] : (.*)',l.strip())
    if m: ev.append((int(m[1]),m[2]))
kinds={'Kick TA':'TA','TA finished':'TA','Kick 3D':'3D','3D finished':'3D','Kick TQ':'TQ','3D Transfer finished':'TQ','Kick CDM':'CDM','Compute finished':'CDM'}
open_={};jobs=[]
for t,s in ev:
    for k,v in kinds.items():
        if s.startswith(k):
            if k.startswith('Kick'): open_[v]=(t,s)
            elif v in open_: st,ss=open_.pop(v); jobs.append((st,t,v,ss))
t0,t1=ev[0][0],ev[-1][0]
print(f"window {t1-t0} ticks")
tot={}
for st,e,v,s in jobs: tot[v]=tot.get(v,0)+e-st
print({k:f"{x/(t1-t0)*100:.1f}%" for k,x in tot.items()})
# union busy
iv=sorted((a,b) for a,b,_,_ in jobs);u=0;cs=ce=None
for a,b in iv:
    if ce is None or a>ce:
        if ce is not None: u+=ce-cs
        cs,ce=a,b
    else: ce=max(ce,b)
u+=ce-cs;print(f"any busy {u/(t1-t0)*100:.1f}%")
if len(sys.argv)>2:
    for st,e,v,s in jobs: print(st,e-st,v,re.sub(r'FWCtx (\S+).*?RTD (\S+).*',r'\1 \2',s)[:90])
