import sys,os,shutil
sys.path.insert(0,os.path.expanduser('~/hakios/darwin/tools/apfs')); import apfs
c=apfs.Container(sys.argv[1]); v=apfs.pick_volume(c,None); out=sys.argv[2]; n=0
for p,name,fid,dt in apfs.walk(v,2):
    q=out+p
    if dt==4: os.makedirs(q,exist_ok=True); continue
    i=v.inode(fid)
    if i.is_link: os.symlink(i.symlink_target_bytes().decode(),q)
    elif i.is_reg: open(q,'wb').write(i.contents()); os.chmod(q,0o755 if (getattr(i,'mode',0)&0o111) else 0o644); n+=1
print(n,'dosya')
