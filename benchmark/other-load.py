# Shows how much processor time (in % of the whole PC) programs other than the test game use: other-load.py watch <seconds> | wait <limit %> <max seconds>
import os,sys,time
def snap():
    t={}
    for p in os.listdir('/proc'):
        if not p.isdigit(): continue
        try:
            c=open(f'/proc/{p}/cmdline','rb').read(); s=open(f'/proc/{p}/stat').read().rsplit(')',1)[1].split()
            if b'equila' in c or b'ffmpeg' in c or b'wineserver' in c: continue
            t[p]=int(s[11])+int(s[12])
        except OSError: pass
    return t
def load(sec):
    a=snap(); time.sleep(sec); b=snap(); return sum(max(0,v-a.get(k,0)) for k,v in b.items())/sec/os.cpu_count()
if sys.argv[1]=='watch': print(f'other programs: {load(float(sys.argv[2])):.0f}% of the processor')
else:
    lim,mx=float(sys.argv[2]),float(sys.argv[3]); t=time.time(); ok=0
    while time.time()-t<mx:
        l=load(5); ok=ok+1 if l<lim else 0
        if ok>=3: print(f'quiet ({l:.0f}%)'); sys.exit(0)
    print(f'still busy ({l:.0f}%)'); sys.exit(1)
