import hashlib,json,pathlib,plistlib,struct,subprocess,tempfile,sys
R=pathlib.Path(__file__).resolve().parents[1];files=list((R/'packages').glob('*.deb'))
assert len(files)==1,files
p=files[0]
metadata=subprocess.check_output(['dpkg-deb','-f',str(p)],text=True)
assert 'Package: com.local.trollopenisland.notificationisland' in metadata,metadata
assert 'Name: 通知上岛' in metadata,metadata
assert 'Conflicts: com.charlieleung.trollopenjb' not in metadata,metadata
assert 'Conflicts: com.local.trollopenisland.nosplit' in metadata,metadata
with tempfile.TemporaryDirectory()as t:
 out=pathlib.Path(t);subprocess.run(['dpkg-deb','-x',str(p),str(out)],check=True)
 data=[x for x in out.rglob('*')if x.is_file()];dylibs=[x for x in data if x.name=='NotificationIsland.dylib'];prefs=[x for x in data if x.name=='NotificationIslandPrefs'and x.parent.suffix=='.bundle']
 assert len(dylibs)==1 and len(prefs)==1,(dylibs,prefs)
 info=plistlib.loads(next(x for x in data if x.name=='Info.plist' and x.parent.suffix=='.bundle').read_bytes())
 assert info.get('CFBundleIdentifier')=='com.local.trollopenisland.notificationisland.prefs',info
 assert info.get('CFBundleDisplayName')=='通知上岛',info
 registrations=[x for x in data if x.name=='com.local.trollopenisland.notificationisland.plist']
 assert len(registrations)==1,registrations
 registration=plistlib.loads(registrations[0].read_bytes())['entry']
 assert registration.get('label')=='通知上岛' and registration.get('bundle')=='NotificationIslandPrefs',registration
 assert not any(x.name=='com.local.trollopenisland.nosplit.plist' for x in data)
 def class_names(b):
  count=struct.unpack_from('<I',b,16)[0];offset=32;names=set()
  for _ in range(count):
   command,length=struct.unpack_from('<II',b,offset)
   if command==0x19:
    nsections=struct.unpack_from('<I',b,offset+64)[0]
    for j in range(nsections):
     at=offset+72+j*80
     if b[at:at+16].rstrip(b'\0')==b'__objc_classname':
      size=struct.unpack_from('<Q',b,at+40)[0];start=struct.unpack_from('<I',b,at+48)[0]
      names.update(x.decode() for x in b[start:start+size].split(b'\0') if x)
   offset+=length
  return names
 forbidden_classes={'DIMiniElement','DIMiniIdentifier','DIMiniIslandManager','DIMiniLayoutProvider','DIMiniNotificationView','DIMiniViewProvider','DIMiniRuntimeLeadingView','DIMiniRuntimeTrailingView','TOJBClass037','DILyricsDoubleScrollLabel'}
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
  names=class_names(b)
  assert names and not names.intersection(forbidden_classes),(f,names.intersection(forbidden_classes))
  if f==dylibs[0]:
   assert {'NIIslandElement','NIIdentifier','NIIslandManager','NILayoutProvider','NIOrientationService','NILyricsLabel'}.issubset(names),names
   assert b'com.charlieleung.trollopenjbprefs' not in b and b'/var/mobile/TrollOpenJB/' not in b
  binaries.append({'path':str(f.relative_to(out)),'bytes':len(b),'sha256':hashlib.sha256(b).hexdigest(),'cpusubtype':hex(sub),'load_commands':commands,'signature_present':signature,'objc_class_names':sorted(names)})
 b=dylibs[0].read_bytes()
 for symbol in [b'TOREElementDirectSplit',b'TOREOriginal_00431c',b'TOREOriginal_00dbf8']:
  assert symbol not in b,(symbol,'unexpected split implementation')
 resources=[x for x in data if x.name=='DynamicIslandSettings.plist'];assert len(resources)==1
 doc=plistlib.loads(resources[0].read_bytes());items=doc['items']if isinstance(doc,dict)else doc
 for x in items:
  if x.get('key')in ['MiniIslandTapAction','MiniIslandLongPressAction','MiniIslandSwipeDownAction']:
   assert 'notificationSplit'not in x['validValues']and '分屏打开'not in x['validTitles']
 filterp=[x for x in data if x.name=='NotificationIsland.plist'];assert len(filterp)==1
 assert plistlib.loads(filterp[0].read_bytes())=={'Filter':{'Bundles':['com.apple.springboard']}}
 result={'file':p.name,'bytes':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'metadata':metadata,'binaries':binaries,'split_implementation_absent':True,'three_action_menus_without_split':True,'springboard_only':True,'installed_on_device':False,'device_tested':False}
(R/'PACKAGE-VERIFICATION.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
print(json.dumps(result,ensure_ascii=False,indent=2))
