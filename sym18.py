# sym18.py LOG "NAME[" SAMPLE [SKIP]: a stackof sample with names: image: function
import re,subprocess,sys,os
log,who,n=sys.argv[1:4]
D='dsc/dyld_shared_cache_arm64e'; cache={}
def sym(a):
    if a in cache: return cache[a]
    o=subprocess.run(['ipsw/ipsw','dyld','a2s','-i',D,a,'--no-color'],capture_output=True,text=True); o=o.stdout+o.stderr
    im=re.findall(r'/([^/\s"]+)["\s]*$',"\n".join(l for l in o.splitlines() if '/System' in l or '/usr' in l),re.M)
    f=[l for l in o.splitlines() if re.match(r'\s*0x[0-9a-f]+: ',l)]
    cache[a]=(im[0] if im else '?')+': '+(f[-1].split(': ',1)[1][:110] if f else '?'); return cache[a]
on=False; skip={'_mach_msg','_dispatch'}
for l in open(log,errors='replace'):
    if 'stackof: ' in l and ' sample ' in l: on=(who in l and 'sample %s,'%n in l); 
    elif on and 'stackof: thread' in l:
        fr=re.findall(r'(cache:)?(0x[0-9a-f]+)',l.split(':',2)[2] if 'thread' in l else l)
        if len(fr)<5: continue
        print(re.search(r'thread \d+',l).group())
        for c,a in fr[:26]: print('   ',a,sym(a) if c else '(the program)')
