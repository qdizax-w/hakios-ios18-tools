#!/usr/bin/env python3
# where.py PC LR FILE...: the places of each Mach-O file where a crash with this PC and LR (hex, as the kernel says them) can have been:
# the same offset in a 16 KB page, a call just before LR, a load or store at PC. With the nearest symbol of the file.
import struct,sys,bisect
pc,lr=int(sys.argv[1],16),int(sys.argv[2],16)
for f in sys.argv[3:]:
    d=open(f,'rb').read(); 
    if d[:4]==b'\xca\xfe\xba\xbe':
        n=struct.unpack_from('>I',d,4)[0]; o=[struct.unpack_from('>5I',d,8+20*i) for i in range(n)]; o=[x for x in o if x[0]==0x100000c][-1]; d=d[o[2]:o[2]+o[3]]
    if d[:4]!=b'\xcf\xfa\xed\xfe': continue
    nc=struct.unpack_from('<I',d,16)[0]; p=32; text=None; syms=[]
    for _ in range(nc):
        c,s=struct.unpack_from('<II',d,p)
        if c==0x19:
            name=d[p+8:p+24].rstrip(b'\0').decode(); va,vs,fo,fs=struct.unpack_from('<4Q',d,p+24)
            if name=='__TEXT': base=va
            ns=struct.unpack_from('<I',d,p+64)[0]
            for k in range(ns):
                q=p+72+80*k; sn=d[q:q+16].rstrip(b'\0').decode(); a,z=struct.unpack_from('<2Q',d,q+32); off=struct.unpack_from('<I',d,q+48)[0]
                if sn=='__text': text=(a,z,off)
        if c==2:
            so,n,sto,sz=struct.unpack_from('<4I',d,p+8)
            for k in range(n):
                x,t,_s,_d,v=struct.unpack_from('<IBBHQ',d,so+16*k)
                if t&0xe==0xe and not t&0xe0: e=d.index(b'\0',sto+x); syms.append((v,d[sto+x:e].decode()))
        p+=s
    syms.sort(); a,z,off=text
    rd=lambda va: struct.unpack_from('<I',d,off+va-a)[0]
    near=lambda va: (lambda i: '%s+%#x'%(syms[i][1],va-syms[i][0]) if i>=0 else '?')(bisect.bisect([s[0] for s in syms],va)-1)
    va=(a&~0x3fff)+(lr&0x3fff)
    while va<a+z:
        q=va+pc-lr
        if va-4>=a and a<=q<a+z:
            i,j=rd(va-4),rd(q)
            call=(i&0xfc000000)==0x94000000 or (i&0xfffffc1f)==0xd63f0000 or (i&0xfffffc00)==0xd73f0800
            if call and (j&0x0a000000)==0x08000000: print(f.split('/')[-1],'pc %#x %s'%(q,near(q)),'| lr %#x %s'%(va,near(va)),'| instruction %08x'%j)
        va+=0x4000
