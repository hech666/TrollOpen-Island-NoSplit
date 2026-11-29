import hashlib,json,pathlib,plistlib,struct,subprocess,tempfile,sys
R=pathlib.Path(__file__).resolve().parents[1];files=list((R/'packages').glob('*.deb'))
assert len(files)==1,files
p=files[0]
with tempfile.TemporaryDirectory()as t:
 out=pathlib.Path(t);subprocess.run(['dpkg-deb','-x',str(p),str(out)],check=True)
 data=[x for x in out.rglob('*')if x.is_file()];dylibs=[x for x in data if x.name=='TrollOpenIslandNoSplit.dylib'];prefs=[x for x in data if x.name=='TrollOpenIslandNoSplitPrefs'and x.parent.suffix=='.bundle']
 assert len(dylibs)==1 and len(prefs)==1,(dylibs,prefs)
 binaries=[]
 for f in dylibs+prefs:
  b=f.read_bytes();magic,cpu,sub,typ,n=struct.unpack_from('<5I',b);assert(magic,cpu,sub)==(0xfeedfacf,0x100000c,0x80000002),(f,magic,cpu,sub)
  off=32;commands=[];signature=False
  for i in range(n):
   cmd,size=struct.unpack_from('<II',b,off);assert size>=8
   if cmd==0x1d:
    so,sl=struct.unpack_from('<II',b,off+8);signature=so>0 and sl>0 and so+sl<=len(b)
   if cmd in [0xc,0x80000018,0x8000001c,0xd]:
    st=struct.unpack_from('<I',b,off+8)[0];commands.append(b[off+st:off+size].split(b'\0')[0].decode())
   off+=size
  assert signature,(f,'missing code signature')
  assert any('libroothide' in s for s in commands),commands
  assert not any(s.startswith('/var/jb/')for s in commands),commands
  binaries.append({'path':str(f.relative_to(out)),'bytes':len(b),'sha256':hashlib.sha256(b).hexdigest(),'cpusubtype':hex(sub),'load_commands':commands,'signature_present':signature})
 b=dylibs[0].read_bytes()
 for symbol in [b'TOREElementDirectSplit',b'TOREOriginal_00431c',b'TOREOriginal_00dbf8']:
  assert symbol not in b,(symbol,'unexpected split implementation')
 resources=[x for x in data if x.name=='DynamicIslandSettings.plist'];assert len(resources)==1
 doc=plistlib.loads(resources[0].read_bytes());items=doc['items']if isinstance(doc,dict)else doc
 for x in items:
  if x.get('key')in ['MiniIslandTapAction','MiniIslandLongPressAction','MiniIslandSwipeDownAction']:
   assert 'notificationSplit'not in x['validValues']and '分屏打开'not in x['validTitles']
 filterp=[x for x in data if x.name=='TrollOpenIslandNoSplit.plist'];assert len(filterp)==1
 assert plistlib.loads(filterp[0].read_bytes())=={'Filter':{'Bundles':['com.apple.springboard']}}
 metadata=subprocess.check_output(['dpkg-deb','-f',str(p)],text=True)
 result={'file':p.name,'bytes':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'metadata':metadata,'binaries':binaries,'split_implementation_absent':True,'three_action_menus_without_split':True,'springboard_only':True,'installed_on_device':False,'device_tested':False}
(R/'PACKAGE-VERIFICATION.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
print(json.dumps(result,ensure_ascii=False,indent=2))
