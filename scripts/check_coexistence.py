"""Static coexistence contracts; this is not a device-runtime test."""
from pathlib import Path
import json,plistlib,re
R=Path(__file__).resolve().parents[1]
DOMAIN='com.local.trollopenisland.notificationisland'
OLD={'DIMiniElement','DIMiniIdentifier','DIMiniIslandManager','DIMiniLayoutProvider','DIMiniNotificationView','DIMiniViewProvider','DIMiniRuntimeLeadingView','DIMiniRuntimeTrailingView','TOJBClass037','DILyricsDoubleScrollLabel'}
make=(R/'Makefile').read_text()
dirs=re.search(r'^TORE_COMPONENT_DIRS\s*=\s*(.+)$',make,re.M)[1].split()
files=sorted(p for d in dirs+['source/Preferences'] for p in (R/d).glob('*') if p.suffix in ['.h','.m','.mm'])
classes=set()
for p in files:
 t=p.read_text();classes.update(re.findall(r'@implementation\s+(\w+)',t))
 assert not any('"'+s+'"' in t for s in ['com.charlieleung.trollopenjbprefs','com.charlieleung.trollopenjb.lyrics','com.charlieleung.trollopenjb.miniisland','com.xybp888.ApertureInSB']),str(p)
 assert '/var/mobile/TrollOpenJB/' not in t,str(p)
 assert not re.search(r'@(?:interface|implementation)\s+('+'|'.join(sorted(OLD))+r')\b',t),str(p)
classes.discard('TOREIslandManagerState');classes.add('NIIslandManager')
assert classes.isdisjoint(OLD),classes&OLD
assert '-DTOREIslandManagerState=NIIslandManager' in make
header=(R/'continuation-presentation-r3/source/TOREIslandManagerPresentation.h').read_text()
assert '_OBJC_CLASS_$_NIIslandElement' in header and '_OBJC_CLASS_$_NIIdentifier' in header
resolver=(R/'continuation-resolver-r4/source/TOREIslandOriginalResolver.m').read_text()
assert '@"class": @"NILyricsLabel"' in resolver
hooks=(R/'continuation-hooks-r4/source/TOREIslandNotificationHooks.m').read_text()
assert '@"notificationisland"' in hooks and '@"dynamicisland"' not in hooks
assert 'TOREInstalledMask & bit' in hooks and 'TOREInstalledMask |= bit' in hooks
assert 'continue;' in hooks[hooks.index('for (NSUInteger i = 0; i < 7; ++i)'):hooks.index('MSHookMessageEx(hooks[i]')]
for suffix in ['-updated','-testNotification','-stopPersistentNotificationTest']:
 assert DOMAIN+suffix in hooks,suffix
info=plistlib.loads((R/'Prefs/Info.plist').read_bytes())
assert info['CFBundleIdentifier']==DOMAIN+'.prefs'
assert info['CFBundleExecutable']=='NotificationIslandPrefs'
assert info['CFBundleDisplayName']=='通知上岛'
entry=plistlib.loads((R/('layout/Library/PreferenceLoader/Preferences/'+DOMAIN+'.plist')).read_bytes())['entry']
assert entry['bundle']=='NotificationIslandPrefs' and entry['label']=='通知上岛'
resource=plistlib.loads((R/'source/Preferences/Resources/DynamicIslandSettings.plist').read_bytes())
items=resource['items'] if isinstance(resource,dict) else resource
for item in items:
 if 'defaults' in item: assert item['defaults']==DOMAIN,item
 if 'PostNotification' in item: assert item['PostNotification']==DOMAIN+'-updated',item
for key in ['notificationIslandEnabled','LyricsEnabled']:
 assert next(x for x in items if x.get('key')==key)['default'] is False,key
control=dict(x.split(': ',1) for x in (R/'control').read_text().splitlines() if ': ' in x)
assert control['Package']==DOMAIN and control['Name']=='通知上岛'
assert control['Conflicts']=='com.local.trollopenisland.nosplit'
assert control['Replaces']=='com.local.trollopenisland.nosplit'
assert plistlib.loads((R/'NotificationIsland.plist').read_bytes())=={'Filter':{'Bundles':['com.apple.springboard']}}
assert not (R/'TrollOpenIslandNoSplit.plist').exists()
result={'package':DOMAIN,'classes_checked':sorted(classes),'original_class_overlap':[], 'preference_and_test_channels_isolated':True,'defaults_off':True,'independent_hook_preflights':True,'runtime_tested':False}
print(json.dumps(result,ensure_ascii=False,indent=2))
